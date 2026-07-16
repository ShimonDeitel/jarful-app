import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: JarfulStore
    @EnvironmentObject private var purchases: PurchaseManager
    @AppStorage("jarful_haptics_enabled") private var hapticsEnabled: Bool = true
    @AppStorage("jarful_daily_reminder") private var dailyReminder: Bool = false

    @State private var showingDeleteConfirm = false
    @State private var sheetMode: JarfulSheetMode?

    var body: some View {
        NavigationStack {
            ZStack {
                JFTheme.backdrop.ignoresSafeArea()

                Form {
                    Section {
                        if purchases.isPro {
                            HStack {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(JFTheme.honey)
                                Text("Jarful Pro unlocked")
                                    .foregroundStyle(JFTheme.ink)
                            }
                        } else {
                            Button {
                                sheetMode = .paywall
                            } label: {
                                HStack {
                                    Image(systemName: "star.fill").foregroundStyle(JFTheme.honey)
                                    Text("Unlock Jarful Pro")
                                        .foregroundStyle(JFTheme.ink)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(JFTheme.inkFaded)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Section("Reminders") {
                        Toggle(isOn: $dailyReminder) {
                            Label("Daily nudge to draw one", systemImage: "bell.fill")
                                .foregroundStyle(JFTheme.ink)
                        }
                        .tint(JFTheme.honey)
                        .onChange(of: dailyReminder) { _, newValue in
                            ReminderScheduler.setEnabled(newValue)
                        }
                    }

                    Section("Compliments") {
                        ForEach(store.compliments) { compliment in
                            HStack {
                                Text(compliment.text).foregroundStyle(JFTheme.ink).lineLimit(1)
                                Spacer()
                                Button {
                                    sheetMode = .edit(compliment)
                                } label: {
                                    Image(systemName: "pencil.circle").foregroundStyle(JFTheme.inkFaded)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("editCompliment_\(compliment.text.prefix(20))")
                            }
                            .accessibilityIdentifier("settingsComplimentRow_\(compliment.text.prefix(20))")
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deleteCompliment(compliment.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("deleteComplimentSwipe_\(compliment.text.prefix(20))")
                            }
                        }
                        .onMove { source, destination in
                            store.moveCompliments(from: source, to: destination)
                        }

                        Button {
                            if store.canAddCompliment(isPro: purchases.isPro) {
                                sheetMode = .add
                            } else {
                                sheetMode = .paywall
                            }
                        } label: {
                            Label("Add Compliment", systemImage: "plus.circle")
                                .foregroundStyle(JFTheme.honey)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("settingsAddComplimentButton")

                        if !purchases.isPro {
                            Text("\(store.compliments.count)/\(JarfulStore.freeComplimentLimit) free compliments used")
                                .font(.caption)
                                .foregroundStyle(JFTheme.inkFaded)
                        }
                    }

                    Section("Preferences") {
                        Toggle(isOn: $hapticsEnabled) {
                            Label("Haptics", systemImage: "hand.tap.fill")
                                .foregroundStyle(JFTheme.ink)
                        }
                        .tint(JFTheme.honey)
                        .onChange(of: hapticsEnabled) { _, newValue in
                            Haptics.enabled = newValue
                        }

                        Button {
                            Task { await purchases.restore() }
                        } label: {
                            Label("Restore Purchases", systemImage: "arrow.clockwise")
                                .foregroundStyle(JFTheme.ink)
                        }
                        .buttonStyle(.plain)
                    }

                    Section("About") {
                        Link(destination: URL(string: "https://shimondeitel.github.io/jarful-site/privacy.html")!) {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(JFTheme.ink)
                        }
                        Link(destination: URL(string: "https://shimondeitel.github.io/jarful-site/support.html")!) {
                            Label("Support", systemImage: "questionmark.circle")
                                .foregroundStyle(JFTheme.ink)
                        }
                        Link(destination: URL(string: "mailto:s0533495227@gmail.com")!) {
                            Label("Contact Support", systemImage: "envelope.fill")
                                .foregroundStyle(JFTheme.ink)
                        }
                        HStack {
                            Text("Version").foregroundStyle(JFTheme.ink)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .foregroundStyle(JFTheme.inkFaded)
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash.fill")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar { EditButton() }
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
            .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    store.deleteAllData()
                }
            } message: {
                Text("This permanently removes every compliment. This cannot be undone.")
            }
        }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    SettingsView()
        .environmentObject(JarfulStore())
        .environmentObject(PurchaseManager())
}
