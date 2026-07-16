import Foundation
import Combine

@MainActor
final class JarfulStore: ObservableObject {
    @Published private(set) var compliments: [Compliment] = []

    static let freeComplimentLimit = 5

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("jarful_data.json")
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") {
            try? FileManager.default.removeItem(at: fileURL)
        }
        load()
        if compliments.isEmpty {
            seedDefaults()
        }
    }

    private func seedDefaults() {
        compliments = [
            Compliment(text: "You always make people feel heard.", fromWhom: "Mom"),
            Compliment(text: "Your presentation today was genuinely inspiring.", fromWhom: "Alex"),
            Compliment(text: "You have the best laugh in the room.", fromWhom: "Jordan")
        ]
        save()
    }

    /// Compliments still sitting in the jar (not yet drawn out and read).
    var inJar: [Compliment] { compliments.filter { !$0.isDrawn } }
    /// Compliments already drawn out and read.
    var drawn: [Compliment] { compliments.filter { $0.isDrawn } }

    /// 0 = empty jar, 1 = completely full relative to the free limit (used
    /// purely as a visual fill ratio for the jar illustration).
    var jarFillRatio: Double {
        guard !compliments.isEmpty else { return 0 }
        let capacity = max(Self.freeComplimentLimit, compliments.count)
        return min(1, Double(inJar.count) / Double(capacity))
    }

    func canAddCompliment(isPro: Bool) -> Bool {
        isPro || compliments.count < Self.freeComplimentLimit
    }

    @discardableResult
    func addCompliment(text: String, fromWhom: String, isPro: Bool) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, canAddCompliment(isPro: isPro) else { return false }
        compliments.append(Compliment(text: trimmed, fromWhom: fromWhom.trimmingCharacters(in: .whitespacesAndNewlines)))
        save()
        return true
    }

    func updateCompliment(_ id: UUID, text: String, fromWhom: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = compliments.firstIndex(where: { $0.id == id }) else { return }
        compliments[idx].text = trimmed
        compliments[idx].fromWhom = fromWhom.trimmingCharacters(in: .whitespacesAndNewlines)
        save()
    }

    /// The quirky signature feature: drawing a compliment out of the jar
    /// marks it read, visually emptying the jar illustration by that much.
    func drawCompliment(_ id: UUID) {
        guard let idx = compliments.firstIndex(where: { $0.id == id }) else { return }
        compliments[idx].isDrawn = true
        save()
    }

    /// Returns a random not-yet-drawn compliment, for a "draw a random one" action.
    func drawRandom() -> Compliment? {
        guard let random = inJar.randomElement() else { return nil }
        drawCompliment(random.id)
        return random
    }

    func returnToJar(_ id: UUID) {
        guard let idx = compliments.firstIndex(where: { $0.id == id }) else { return }
        compliments[idx].isDrawn = false
        save()
    }

    func deleteCompliment(_ id: UUID) {
        compliments.removeAll { $0.id == id }
        save()
    }

    func moveCompliments(from source: IndexSet, to destination: Int) {
        compliments.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func compliment(_ id: UUID) -> Compliment? {
        compliments.first { $0.id == id }
    }

    func deleteAllData() {
        compliments = []
        seedDefaults()
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var compliments: [Compliment]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            compliments = decoded.compliments
        }
    }

    private func save() {
        let snapshot = Snapshot(compliments: compliments)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
