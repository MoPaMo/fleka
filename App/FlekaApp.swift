import SwiftUI

@main
struct FlekaApp: App {
    @StateObject private var content = ContentStore()
    @StateObject private var speaker = Speaker()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(content)
                .environmentObject(speaker)
                .tint(Theme.sea)
        }
    }
}
