// App 入口
import SwiftUI

@main
struct GainUpApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Color(red: 0.72, green: 0.16, blue: 0.15))
        }
    }
}
