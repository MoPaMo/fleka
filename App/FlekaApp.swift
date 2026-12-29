import SwiftUI

@main
struct FlekaApp: App {
    @StateObject private var content = ContentStore()
    @StateObject private var speaker = Speaker()
    @StateObject private var store = ProgressStore()
    @StateObject private var router = AppRouter()

    init() {
        // Scroll views hold back a touch for a moment in case it's a scroll, so buttons in them react late.
        UIScrollView.appearance().delaysContentTouches = false
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(content)
                .environmentObject(speaker)
                .environmentObject(speaker.supertonic)
                .environmentObject(store)
                .environmentObject(router)
                .tint(Theme.blue)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
    }
}
