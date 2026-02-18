import SwiftUI
import SwiftData

@main
struct BrainWalletApp: App {
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([
            WordProgressEntity.self,
            QuizResultEntity.self,
        ])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Migration failed — delete old store and retry with fresh database
            let directory = config.url.deletingLastPathComponent()
            let fm = FileManager.default
            if let files = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) {
                for file in files where file.lastPathComponent.contains("default.store") {
                    try? fm.removeItem(at: file)
                }
            }
            do {
                modelContainer = try ModelContainer(for: schema, configurations: [config])
            } catch {
                fatalError("Failed to create ModelContainer: \(error)")
            }
        }

        // Exclude SwiftData files from backup and apply file protection
        if let storeURL = modelContainer.configurations.first?.url {
            let directory = storeURL.deletingLastPathComponent()
            var resourceValues = URLResourceValues()
            resourceValues.isExcludedFromBackup = true
            var mutableURL = directory
            try? mutableURL.setResourceValues(resourceValues)
            let fileManager = FileManager.default
            if let files = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) {
                for file in files where file.lastPathComponent.contains("default.store") {
                    try? (file as NSURL).setResourceValue(
                        URLFileProtection.complete,
                        forKey: .fileProtectionKey
                    )
                }
            }
        }

        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(modelContainer)
                .preferredColorScheme(.dark)
        }
    }

    private func configureAppearance() {
        let bgColor = UIColor(red: 0.043, green: 0.043, blue: 0.055, alpha: 1) // BW.bg
        let textColor = UIColor(red: 0.980, green: 0.980, blue: 0.976, alpha: 1) // BW.textPrimary

        // Navigation bar
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = bgColor
        navAppearance.titleTextAttributes = [.foregroundColor: textColor]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: textColor]
        navAppearance.shadowColor = .clear

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
        UINavigationBar.appearance().tintColor = UIColor(red: 0.388, green: 0.400, blue: 0.945, alpha: 1) // BW.accent

        // Tab bar
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = bgColor
        tabAppearance.shadowColor = .clear

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
    }
}
