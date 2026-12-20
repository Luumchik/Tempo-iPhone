import SwiftUI

@main
struct TempoPhoneApp: App {
    @StateObject private var store = PhoneStore()
    @AppStorage("theme") private var theme = "system"
    private var scheme: ColorScheme? { theme == "light" ? .light : theme == "dark" ? .dark : nil }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(scheme)
        }
    }
}
