import SwiftUI

@main
struct NightAppApp: App {
    var body: some Scene {
        WindowGroup {
            ClockView()
                .preferredColorScheme(.dark)
        }
    }
}
