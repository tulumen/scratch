import SwiftUI

// MARK: - App Entry Point

@main
struct FreeInfoApp: App {
    @StateObject private var container = DependencyContainer()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(container.contentService)
                .environmentObject(container.authService)
                .environmentObject(container.offlineSyncService)
                .environmentObject(container.networkMonitor)
                .task {
                    await container.bootstrap()
                }
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @EnvironmentObject private var networkMonitor: NetworkMonitor

    var body: some View {
        VStack(spacing: 0) {
            // Offline banner
            if !networkMonitor.isConnected {
                offlineBanner
            }

            TabView {
                HomeView()
                    .tabItem {
                        Label("Home", systemImage: "house")
                    }

                ExploreView()
                    .tabItem {
                        Label("Explore", systemImage: "magnifyingglass")
                    }

                ContributeView()
                    .tabItem {
                        Label("Contribute", systemImage: "plus.circle")
                    }

                CommunityView()
                    .tabItem {
                        Label("Community", systemImage: "person.3")
                    }

                ProfileView()
                    .tabItem {
                        Label("Profile", systemImage: "person.circle")
                    }
            }
        }
    }

    private var offlineBanner: some View {
        HStack {
            Image(systemName: "wifi.slash")
            Text("You're offline. Some content may be unavailable.")
                .font(.caption)
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(Color.orange)
    }
}
