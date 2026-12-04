// 主框架：5 个 Tab
import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        if store.onboardingDone {
            TabView {
                HomeView()
                    .tabItem { Label("首页", systemImage: "house.fill") }
                DietView()
                    .tabItem { Label("饮食", systemImage: "fork.knife") }
                WorkoutView()
                    .tabItem { Label("训练", systemImage: "dumbbell.fill") }
                WeightView()
                    .tabItem { Label("体重", systemImage: "scalemass.fill") }
                SettingsView()
                    .tabItem { Label("我的", systemImage: "person.fill") }
            }
        } else {
            OnboardingView()
        }
    }
}
