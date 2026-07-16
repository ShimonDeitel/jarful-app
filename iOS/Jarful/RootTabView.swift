import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            JarfulHomeView()
                .tabItem {
                    Label("Jar", systemImage: "heart.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(JFTheme.honey)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(JFTheme.surface)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(JarfulStore())
        .environmentObject(PurchaseManager())
}
