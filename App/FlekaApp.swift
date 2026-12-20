import SwiftUI

@main
struct FlekaApp: App {
    @StateObject private var content = ContentStore()
    @StateObject private var speaker = Speaker()
    @StateObject private var store = ProgressStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(content)
                .environmentObject(speaker)
                .environmentObject(store)
                .tint(Theme.sea)
        }
    }
}
