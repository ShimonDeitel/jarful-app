import XCTest
@testable import Jarful

final class JarfulTests: XCTestCase {

    @MainActor
    private func freshStore() -> JarfulStore {
        let store = JarfulStore()
        for c in store.compliments { store.deleteCompliment(c.id) }
        return store
    }

    @MainActor
    func testAddComplimentRespectsFreeLimit() {
        let store = freshStore()
        for letter in ["A", "B", "C", "D", "E"] {
            XCTAssertTrue(store.addCompliment(text: letter, fromWhom: "", isPro: false))
        }
        XCTAssertFalse(store.addCompliment(text: "F", fromWhom: "", isPro: false))
        XCTAssertTrue(store.addCompliment(text: "F", fromWhom: "", isPro: true))
    }

    @MainActor
    func testDrawComplimentMarksItDrawn() {
        let store = freshStore()
        store.addCompliment(text: "Nice job", fromWhom: "", isPro: false)
        let c = store.compliments[0]
        XCTAssertFalse(c.isDrawn)
        store.drawCompliment(c.id)
        XCTAssertTrue(store.compliment(c.id)!.isDrawn)
    }

    @MainActor
    func testDrawRandomOnlyPicksFromJar() {
        let store = freshStore()
        store.addCompliment(text: "Only one", fromWhom: "", isPro: false)
        let picked = store.drawRandom()
        XCTAssertEqual(picked?.text, "Only one")
        XCTAssertTrue(store.compliment(picked!.id)!.isDrawn)
        XCTAssertNil(store.drawRandom())
    }

    @MainActor
    func testJarFillRatioDropsAsComplimentsAreDrawn() {
        let store = freshStore()
        for letter in ["A", "B", "C", "D", "E"] {
            store.addCompliment(text: letter, fromWhom: "", isPro: false)
        }
        let fullRatio = store.jarFillRatio
        XCTAssertEqual(fullRatio, 1.0, accuracy: 0.01)
        store.drawCompliment(store.compliments[0].id)
        XCTAssertLessThan(store.jarFillRatio, fullRatio)
    }

    @MainActor
    func testReturnToJarUndrawsCompliment() {
        let store = freshStore()
        store.addCompliment(text: "Test", fromWhom: "", isPro: false)
        let c = store.compliments[0]
        store.drawCompliment(c.id)
        store.returnToJar(c.id)
        XCTAssertFalse(store.compliment(c.id)!.isDrawn)
    }

    @MainActor
    func testDeleteComplimentRemovesIt() {
        let store = freshStore()
        store.addCompliment(text: "Removable", fromWhom: "", isPro: false)
        let c = store.compliments[0]
        store.deleteCompliment(c.id)
        XCTAssertTrue(store.compliments.isEmpty)
    }

    @MainActor
    func testUpdateComplimentChangesFields() {
        let store = freshStore()
        store.addCompliment(text: "Old", fromWhom: "", isPro: false)
        let c = store.compliments[0]
        store.updateCompliment(c.id, text: "New", fromWhom: "Sam")
        let updated = store.compliment(c.id)!
        XCTAssertEqual(updated.text, "New")
        XCTAssertEqual(updated.fromWhom, "Sam")
    }
}
