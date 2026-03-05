import SwiftUI

@main
struct CalculatorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                // Lock status bar style — optional, looks clean
                .preferredColorScheme(nil)   // nil = follow system Dark/Light
        }
    }
}
