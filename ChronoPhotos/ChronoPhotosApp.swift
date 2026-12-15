import SwiftUI

@main
struct ChronoPhotosApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .appInfo) {
                AboutMenuButton()
            }
        }

        Window("À propos de ChronoPhotos", id: "about") {
            AboutView()
        }
        .windowResizability(.contentSize)
    }
}

struct AboutMenuButton: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("À propos de ChronoPhotos") {
            openWindow(id: "about")
        }
    }
}

struct AboutView: View {
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "clock.arrow.2.circlepath")
                .font(.system(size: 52, weight: .semibold))
                .foregroundStyle(.blue)
                .padding(.top, 8)

            VStack(spacing: 4) {
                Text("ChronoPhotos")
                    .font(.title2)
                    .fontWeight(.bold)

                Text(appVersion)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text("Utilitaire de décalage chronologique séquentiel pour vos albums et sélections dans Apple Photos.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            Divider()
                .padding(.horizontal, 24)

            Text("© 2026 — Conçu pour macOS")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(24)
        .frame(width: 320)
    }
}
