import SwiftUI

/// Koleksiyon albümü (belge 9.3): 220 karakter, keşfedilmeyenler gölge silüet.
struct AlbumView: View {
    let app: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Selection?

    private struct Selection: Identifiable {
        let world: WorldDefinition
        let level: Int
        var id: String { "\(world.id).\(level)" }
    }

    private var total: Int { app.worlds.reduce(0) { $0 + $1.characters.count } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("album.count \(app.store.collection.count) \(total)")
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .frame(maxWidth: .infinity)
                    ForEach(app.worlds) { world in
                        worldSection(world)
                    }
                }
                .padding(16)
            }
            .navigationTitle(Text("map.album"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("common.close") { dismiss() }
                }
            }
            .sheet(item: $selected) { selection in
                CharacterDetailView(world: selection.world, level: selection.level)
                    .presentationDetents([.medium])
            }
        }
    }

    private func worldSection(_ world: WorldDefinition) -> some View {
        let found = world.characters.indices.filter { app.store.collection.isDiscovered(world: world.id, level: $0 + 1) }.count
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(LocalizedStringKey(world.nameKey))
                    .font(.system(.headline, design: .rounded, weight: .bold))
                Spacer()
                Text(verbatim: "\(found)/\(world.characters.count)")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            // Hücreler üste hizalı: adı iki satıra inen karakter, satırdaki diğerlerinden yukarıda durmasın.
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 78), spacing: 10, alignment: .top)], spacing: 10) {
                ForEach(Array(world.characters.enumerated()), id: \.element.id) { index, character in
                    let level = index + 1
                    let known = app.store.collection.isDiscovered(world: world.id, level: level)
                    Button {
                        if known { selected = Selection(world: world, level: level) }
                    } label: {
                        VStack(spacing: 4) {
                            CharacterPortrait(character: character)
                                .colorMultiply(known ? .white : .black)
                                .opacity(known ? 1 : 0.18)
                                .padding(6)
                                .frame(width: 70, height: 70)
                                .background(Color(hex: world.board.palette.bg), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            Group {
                                if known {
                                    Text(LocalizedStringKey(character.nameKey))
                                } else {
                                    Text(verbatim: "?")
                                }
                            }
                            .font(.system(.caption2, design: .rounded, weight: .semibold))
                            // Uzun adlar (ör. "Geburtstagstorte") iki satıra iner, gerekirse küçülür.
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.7)
                            .frame(width: 76)
                            .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!known)
                    .accessibilityLabel(known ? Text(LocalizedStringKey(character.nameKey)) : Text("album.unknown.a11y"))
                }
            }
        }
    }
}

/// Albümde dokunulan karakter: büyük gösterilir, ifadeleri sırayla oynar, hafifçe zıplar.
private struct CharacterDetailView: View {
    let world: WorldDefinition
    let level: Int
    @State private var expression: Expression = .happy
    @State private var bounce = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let cycle: [Expression] = [.happy, .joy, .wow, .worried]

    var body: some View {
        VStack(spacing: 14) {
            if let character = world.character(forLevel: level) {
                CharacterPortrait(character: character, expression: expression)
                    .frame(width: 180, height: 180)
                    .padding(16)
                    .background(Color(hex: world.board.palette.bg), in: RoundedRectangle(cornerRadius: 36, style: .continuous))
                    .scaleEffect(bounce ? 1.06 : 1)
                Text(LocalizedStringKey(character.nameKey))
                    .font(.system(.title2, design: .rounded, weight: .bold))
                Text("album.detail \(Text(LocalizedStringKey(world.nameKey))) \(level)")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .task {
            var index = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.1))
                index = (index + 1) % Self.cycle.count
                expression = Self.cycle[index]
                guard !reduceMotion else { continue }
                withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) { bounce = true }
                try? await Task.sleep(for: .seconds(0.2))
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { bounce = false }
            }
        }
    }
}
