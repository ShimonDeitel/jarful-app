import SwiftUI

@main
struct JarfulApp: App {
    @StateObject private var store = JarfulStore()
    @StateObject private var purchases = PurchaseManager()
    @AppStorage("jarful_haptics_enabled") private var hapticsEnabled: Bool = true

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(purchases)
                .preferredColorScheme(.light)
                .onAppear {
                    Haptics.enabled = hapticsEnabled
                }
        }
    }
}
