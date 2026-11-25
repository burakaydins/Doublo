import SwiftUI

/// Ebeveyn kilidi (belge 8.3): satın almadan önce basit bir çarpma sorusu. Doğru cevapta `onPass`.
struct ParentalGateView: View {
    let config: AppConfig.ParentalGate
    let onPass: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var question: (a: Int, b: Int) = (0, 0)
    @State private var answer = ""
    @State private var isWrong = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "lock.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("gate.subtitle")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Text(verbatim: "\(question.a) × \(question.b) = ?")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .monospacedDigit()
                TextField(String(localized: "gate.placeholder"), text: $answer)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.system(.title, design: .rounded, weight: .semibold))
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 160)
                    .focused($focused)
                    .accessibilityLabel(Text("gate.placeholder"))
                if isWrong {
                    Text("gate.wrong").foregroundStyle(.red)
                }
                Button {
                    check()
                } label: {
                    Text("gate.continue").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(answer.isEmpty)
            }
            .font(.system(.body, design: .rounded))
            .padding(24)
            .navigationTitle(Text("gate.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.cancel") { dismiss() }
                }
            }
        }
        .onAppear {
            newQuestion()
            focused = true
        }
    }

    private func newQuestion() {
        let first = config.factorA, second = config.factorB
        question = (Int.random(in: (first.min() ?? 2)...(first.max() ?? 9)),
                    Int.random(in: (second.min() ?? 2)...(second.max() ?? 9)))
        answer = ""
    }

    private func check() {
        if Int(answer) == question.a * question.b {
            dismiss()
            onPass()
        } else {
            isWrong = true
            newQuestion()
        }
    }
}
