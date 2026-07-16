import SwiftUI

struct JarfulHomeView: View {
    @EnvironmentObject private var store: JarfulStore
    @EnvironmentObject private var purchases: PurchaseManager

    @State private var sheetMode: JarfulSheetMode?
    @State private var deletingCompliment: Compliment?

    var body: some View {
        NavigationStack {
            ZStack {
                JFTheme.backdrop.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack {
                            Text("Jarful")
                                .font(JFTheme.titleFont)
                                .foregroundStyle(JFTheme.ink)
                            Spacer()
                            Button {
                                if store.canAddCompliment(isPro: purchases.isPro) {
                                    sheetMode = .add
                                } else {
                                    sheetMode = .paywall
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundStyle(JFTheme.honey)
                            }
                            .accessibilityIdentifier("addComplimentButton")
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                        jarCard
                            .padding(.horizontal, 18)

                        HStack {
                            Text("In the Jar")
                                .font(JFTheme.headlineFont)
                                .foregroundStyle(JFTheme.ink)
                            Spacer()
                            Text("\(store.inJar.count)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(JFTheme.honey)
                        }
                        .padding(.horizontal, 18)

                        if store.inJar.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 12) {
                                ForEach(store.inJar) { compliment in
                                    ComplimentRow(
                                        compliment: compliment,
                                        onEdit: { sheetMode = .edit(compliment) },
                                        onDelete: {
                                            Haptics.warning()
                                            deletingCompliment = compliment
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 18)

                            if !purchases.isPro {
                                Text("Free plan: \(store.compliments.count)/\(JarfulStore.freeComplimentLimit) compliments kept")
                                    .font(.caption)
                                    .foregroundStyle(JFTheme.inkFaded)
                                    .padding(.horizontal, 18)
                            }
                        }

                        if !store.drawn.isEmpty {
                            HStack {
                                Text("Already Read")
                                    .font(JFTheme.headlineFont)
                                    .foregroundStyle(JFTheme.ink)
                                Spacer()
                            }
                            .padding(.horizontal, 18)
                            .padding(.top, 8)

                            VStack(spacing: 12) {
                                ForEach(store.drawn) { compliment in
                                    ComplimentRow(
                                        compliment: compliment,
                                        onEdit: { sheetMode = .edit(compliment) },
                                        onDelete: {
                                            Haptics.warning()
                                            deletingCompliment = compliment
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $sheetMode) { mode in
                switch mode {
                case .paywall:
                    PaywallView().environmentObject(purchases)
                case .add, .edit:
                    ComplimentEditSheet(mode: mode) { text, from in
                        switch mode {
                        case .add:
                            store.addCompliment(text: text, fromWhom: from, isPro: purchases.isPro)
                        case .edit(let c):
                            store.updateCompliment(c.id, text: text, fromWhom: from)
                        default: break
                        }
                    }
                case .reveal(let compliment):
                    ComplimentRevealSheet(compliment: compliment)
                }
            }
            .confirmationDialog(
                "Remove this compliment?",
                isPresented: Binding(
                    get: { deletingCompliment != nil },
                    set: { if !$0 { deletingCompliment = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) {
                    if let deletingCompliment {
                        store.deleteCompliment(deletingCompliment.id)
                    }
                    deletingCompliment = nil
                }
                Button("Cancel", role: .cancel) { deletingCompliment = nil }
            }
        }
    }

    /// The quirky signature feature: a visual jar that starts full of
    /// compliments and visibly empties (fill level drops) as compliments are
    /// drawn out and read. Tapping "Draw One" pulls a random one from the
    /// jar and reveals it in a sheet.
    private var jarCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Your Jar")
                    .font(JFTheme.headlineFont)
                    .foregroundStyle(JFTheme.ink)
                Spacer()
                Text("\(Int(store.jarFillRatio * 100))% full")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(JFTheme.honey)
                    .accessibilityIdentifier("jarFillLabel")
            }

            JarView(fillRatio: store.jarFillRatio)
                .frame(height: 140)

            Button {
                if let drawn = store.drawRandom() {
                    Haptics.success()
                    sheetMode = .reveal(drawn)
                }
            } label: {
                Text("Draw One")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(store.inJar.isEmpty ? JFTheme.honey.opacity(0.4) : JFTheme.honey)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .disabled(store.inJar.isEmpty)
            .accessibilityIdentifier("drawOneButton")
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(JFTheme.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(JFTheme.rule, lineWidth: 1)
        )
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "heart")
                .font(.system(size: 34))
                .foregroundStyle(JFTheme.inkFaded)
            Text("Your jar is empty. Tap + to save a compliment.")
                .font(.subheadline)
                .foregroundStyle(JFTheme.inkFaded)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}

/// A simple flat jar illustration whose liquid-style fill rises and falls
/// with the fill ratio, with a spring animation on change.
private struct JarView: View {
    let fillRatio: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(JFTheme.honey.opacity(0.6), lineWidth: 4)
                    .background(RoundedRectangle(cornerRadius: 20).fill(JFTheme.surfaceRaised))

                RoundedRectangle(cornerRadius: 16)
                    .fill(JFTheme.roseBright.opacity(0.8))
                    .frame(height: max(6, geo.size.height * fillRatio))
                    .padding(6)
                    .animation(.spring(response: 0.6, dampingFraction: 0.75), value: fillRatio)

                // Jar lid.
                RoundedRectangle(cornerRadius: 8)
                    .fill(JFTheme.honey)
                    .frame(width: geo.size.width * 0.5, height: 16)
                    .offset(y: -geo.size.height / 2 - 8)
            }
        }
    }
}

private struct ComplimentRow: View {
    let compliment: Compliment
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(JFTheme.surfaceRaised)
                Image(systemName: compliment.isDrawn ? "checkmark.circle.fill" : "heart.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(compliment.isDrawn ? JFTheme.honey : JFTheme.roseBright)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(compliment.text)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(JFTheme.ink)
                    .lineLimit(2)
                if !compliment.fromWhom.isEmpty {
                    Text(compliment.fromWhom)
                        .font(.caption)
                        .foregroundStyle(JFTheme.inkFaded)
                }
            }

            Spacer()

            Menu {
                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                }
                Button(role: .destructive, action: onDelete) {
                    Label("Remove", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(JFTheme.inkFaded)
                    .padding(8)
            }
            .accessibilityIdentifier("complimentMenu_\(compliment.text.prefix(20))")
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(JFTheme.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(JFTheme.rule, lineWidth: 1)
        )
        .accessibilityIdentifier(compliment.isDrawn ? "drawnCompliment_\(compliment.text.prefix(20))" : "jarCompliment_\(compliment.text.prefix(20))")
    }
}

#Preview {
    JarfulHomeView()
        .environmentObject(JarfulStore())
        .environmentObject(PurchaseManager())
}
