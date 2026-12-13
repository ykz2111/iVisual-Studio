import SwiftUI

@main
struct iDEApp: App {
    @AppStorage("ide.onboarding.complete") private var onboardingComplete = false
    @AppStorage("ide.appearance") private var appearance: IDEAppearance = .defaultValue
    @AppStorage("ide.theme") private var theme: IDEThemeName = .defaultValue

    init() {
        IDETheme.configureAppearance(for: IDESettings.theme)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                IDETheme.canvas.ignoresSafeArea()
                if onboardingComplete {
                    ContentView()
                } else {
                    OnboardingView {
                        onboardingComplete = true
                    }
                }
            }
            .tint(IDETheme.azure)
            .environment(\.ideTheme, theme)
            .preferredColorScheme(appearance.colorScheme)
            .onChange(of: theme) { _, selected in
                IDETheme.configureAppearance(for: selected)
            }
        }
    }
}
