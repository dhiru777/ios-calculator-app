import SwiftUI

struct ContentView: View {
    @StateObject private var vm = CalculatorViewModel()
    @Environment(\.horizontalSizeClass) private var hSizeClass
    @Environment(\.verticalSizeClass)   private var vSizeClass

    /// True when in landscape (compact vertical = landscape on iPhone)
    private var isLandscape: Bool {
        vSizeClass == .compact
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background adapts to Dark/Light via system color
                Color(uiColor: .systemBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Display
                    DisplayView(
                        expressionText: vm.expressionText,
                        displayText: vm.displayText
                    )
                    .frame(height: isLandscape ? geo.size.height * 0.22 : geo.size.height * 0.28)

                    Divider()
                        .background(Color.secondary.opacity(0.3))

                    // Keypad
                    Group {
                        if isLandscape {
                            ScientificKeypadView(vm: vm)
                        } else {
                            BasicKeypadView(vm: vm)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxHeight: .infinity)
                }
            }
        }
        .onChange(of: isLandscape) { _, landscape in
            vm.setScientificMode(landscape)
        }
        .onAppear {
            vm.setScientificMode(isLandscape)
        }
    }
}

#Preview {
    ContentView()
}
