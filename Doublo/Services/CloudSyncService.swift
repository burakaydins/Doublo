import CloudKit
import Foundation
import GameCore
import Observation
import UIKit

/// İlerlemeyi oyuncunun iCloud özel veritabanında eşitler (belge Bölüm 15). Giriş ekranı yok:
/// telefondaki Apple hesabı kullanılır; iCloud yoksa ya da kapalıysa sessizce hiçbir şey yapmaz.
@MainActor
@Observable
final class CloudSyncService {
    enum Status: Equatable {
        /// Oyuncu Ayarlar'dan kapattı.
        case off
        /// Cihazda iCloud hesabı yok ya da bu uygulama için kapalı.
        case noAccount
        case active
    }

    private(set) var status: Status = .active
    /// Buluttan daha çok ilerleme geldi (bu cihazda bir kez duyurulur).
    @ObservationIgnored var onRestore: (() -> Void)?

    @ObservationIgnored private let config: AppConfig.CloudSync
    @ObservationIgnored private let store: ProgressStore
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private lazy var container = CKContainer(identifier: config.containerID)
    @ObservationIgnored private var isSyncing = false
    @ObservationIgnored private var pendingSync = false
    @ObservationIgnored private var pushTask: Task<Void, Never>?
    /// Bulutla en son eşit olan kayıt; değişmediyse buluta gidilmez.
    @ObservationIgnored private var lastSynced: SyncSnapshot?
    @ObservationIgnored private var accountObserver: NSObjectProtocol?

    init(config: AppConfig.CloudSync, store: ProgressStore, settings: SettingsStore) {
        self.config = config
        self.store = store
        self.settings = settings
        status = settings.iCloudSyncEnabled ? .active : .off
    }

    /// Açılışta: kayıt değişince buluta yazmayı planlar, hesap değişince yeniden eşitler.
    func start() {
        store.onWrite = { [weak self] in self?.schedulePush() }
        accountObserver = NotificationCenter.default.addObserver(
            forName: .CKAccountChanged, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in await self?.sync() }
        }
        Task { await sync() }
    }

    /// Ayarlar'daki düğme.
    func setEnabled(_ enabled: Bool) {
        settings.iCloudSyncEnabled = enabled
        if enabled {
            status = .active
            Task { await sync() }
        } else {
            pushTask?.cancel()
            status = .off
        }
    }

    /// İlerleme sıfırlanınca buluttaki kayıt da silinir; yoksa birleştirme eski ilerlemeyi geri getirirdi.
    func deleteCloudProgress() async {
        pushTask?.cancel()
        lastSynced = nil
        guard settings.iCloudSyncEnabled, (try? await container.accountStatus()) == .available else { return }
        _ = try? await container.privateCloudDatabase.deleteRecord(withID: CKRecord.ID(recordName: config.recordName))
    }

    /// Uygulama arka plana geçerken bekleyen değişikliği hemen yazar.
    func flush() {
        guard settings.iCloudSyncEnabled, store.syncSnapshot != lastSynced else { return }
        pushTask?.cancel()
        let taskID = UIApplication.shared.beginBackgroundTask(withName: "doublo.cloudSync")
        Task {
            await sync()
            UIApplication.shared.endBackgroundTask(taskID)
        }
    }

    private func schedulePush() {
        guard settings.iCloudSyncEnabled, status == .active else { return }
        pushTask?.cancel()
        let delay = config.pushDelaySec
        pushTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled, let self, self.store.syncSnapshot != self.lastSynced else { return }
            await self.sync()
        }
    }

    /// Buluttaki kaydı okur, cihazdakiyle birleştirir, gerekirse iki tarafa da yazar.
    func sync() async {
        guard settings.iCloudSyncEnabled else {
            status = .off
            return
        }
        if isSyncing {
            pendingSync = true
            return
        }
        isSyncing = true
        defer { isSyncing = false }
        repeat {
            pendingSync = false
            await syncOnce()
        } while pendingSync && settings.iCloudSyncEnabled
    }

    private func syncOnce() async {
        guard (try? await container.accountStatus()) == .available else {
            status = .noAccount
            return
        }
        status = .active
        // Başka bir cihaz arada yazdıysa bir kez daha okunup birleştirilir.
        for _ in 0..<2 {
            do {
                try await exchange()
                return
            } catch let error as CKError where error.code == .serverRecordChanged {
                continue
            } catch {
                // Ağ yok ya da iCloud meşgul: kayıt cihazda güvende, bir sonraki eşitlemede yeniden denenir.
                return
            }
        }
    }

    private func exchange() async throws {
        let database = container.privateCloudDatabase
        let recordID = CKRecord.ID(recordName: config.recordName)
        let record: CKRecord
        var remote: SyncSnapshot?
        do {
            record = try await database.record(for: recordID)
            if let data = record[Field.data] as? Data {
                remote = try? JSONDecoder().decode(SyncSnapshot.self, from: data)
            }
        } catch let error as CKError where error.code == .unknownItem {
            record = CKRecord(recordType: config.recordType, recordID: recordID)
        }

        let local = store.syncSnapshot
        let merged = remote.map { local.merged(with: $0) } ?? local
        if merged != local, store.apply(merged), !settings.restoreNoticeShown {
            settings.restoreNoticeShown = true
            onRestore?()
        }
        if merged != remote {
            record[Field.data] = try JSONEncoder().encode(merged) as CKRecordValue
            let result = try await database.modifyRecords(saving: [record], deleting: [], savePolicy: .ifServerRecordUnchanged)
            if case .failure(let error) = result.saveResults[recordID] { throw error }
        }
        lastSynced = merged
    }

    private enum Field {
        static let data = "data"
    }
}
