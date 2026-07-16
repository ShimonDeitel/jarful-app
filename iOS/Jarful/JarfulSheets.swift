import SwiftUI

/// One unified sheet enum per screen — stacking multiple `.sheet(item:)` or
/// `.alert(...)` modifiers on the same view is a known SwiftUI bug (only the
/// last-declared one reliably fires). Route every sheet through this enum.
enum JarfulSheetMode: Identifiable {
    case add
    case edit(Compliment)
    case reveal(Compliment)
    case paywall

    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let c): return "edit-\(c.id.uuidString)"
        case .reveal(let c): return "reveal-\(c.id.uuidString)"
        case .paywall: return "paywall"
        }
    }
}

struct ComplimentEditSheet: View {
    let mode: JarfulSheetMode
    let onSave: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var fromWhom: String

    init(mode: JarfulSheetMode, onSave: @escaping (String, String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        if case .edit(let c) = mode {
            _text = State(initialValue: c.text)
            _fromWhom = State(initialValue: c.fromWhom)
        } else {
            _text = State(initialValue: "")
            _fromWhom = State(initialValue: "")
        }
    }

    private var title: String {
        if case .edit = mode { return "Edit Compliment" }
        return "New Compliment"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Compliment") {
                    TextField("e.g. You always make people feel heard", text: $text, axis: .vertical)
                        .lineLimit(1...4)
                        .accessibilityIdentifier("complimentTextField")
                }
                Section("From") {
                    TextField("Who said it (optional)", text: $fromWhom)
                        .accessibilityIdentifier("complimentFromField")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text, fromWhom)
                        dismiss()
                    }
                    .accessibilityIdentifier("complimentSaveButton")
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}

/// The signature "floats up and out" moment: the drawn compliment renders as
/// a slip of paper that visibly rises out of the jar, drifting upward with a
/// gentle rotation and fade-in, before settling into place. Not a plain
/// static reveal — the motion IS the quirky feature.
struct ComplimentRevealSheet: View {
    let compliment: Compliment
    @Environment(\.dismiss) private var dismiss

    @State private var hasRisen = false

    var body: some View {
        NavigationStack {
            ZStack {
                JFTheme.backdrop.ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()

                    // The floating compliment card itself.
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 34))
                            .foregroundStyle(JFTheme.honeyBright)

                        Text(compliment.text)
                            .font(.title3.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(JFTheme.ink)
                            .accessibilityIdentifier("revealedComplimentText")

                        if !compliment.fromWhom.isEmpty {
                            Text("— \(compliment.fromWhom)")
                                .font(.subheadline)
                                .foregroundStyle(JFTheme.inkFaded)
                        }
                    }
                    .padding(28)
                    .background(RoundedRectangle(cornerRadius: 22).fill(JFTheme.surface))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .strokeBorder(JFTheme.honey.opacity(0.5), lineWidth: 1.5)
                    )
                    .shadow(color: JFTheme.ink.opacity(0.12), radius: 16, y: 8)
                    .padding(.horizontal, 30)
                    .scaleEffect(hasRisen ? 1 : 0.7)
                    .rotationEffect(.degrees(hasRisen ? 0 : 8))
                    .offset(y: hasRisen ? 0 : 40)
                    .accessibilityIdentifier("risingComplimentCard")

                    Spacer()
                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                        .accessibilityIdentifier("closeRevealButton")
                }
            }
            .onAppear {
                withAnimation(.interpolatingSpring(stiffness: 120, damping: 14)) {
                    hasRisen = true
                }
            }
        }
    }
}
