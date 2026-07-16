import Foundation

struct Compliment: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var fromWhom: String
    var isDrawn: Bool   // false = still in the jar; true = drawn out and read
    var createdDate: Date

    init(
        id: UUID = UUID(),
        text: String,
        fromWhom: String = "",
        isDrawn: Bool = false,
        createdDate: Date = Date()
    ) {
        self.id = id
        self.text = text
        self.fromWhom = fromWhom
        self.isDrawn = isDrawn
        self.createdDate = createdDate
    }
}
