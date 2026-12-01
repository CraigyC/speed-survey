import SwiftUI

@main
struct SpeedSurveyApp: App {
    @StateObject private var store = SurveyStore()

    var body: some Scene {
        WindowGroup {
            SetupView()
                .environmentObject(store)
        }
    }
}
