import SwiftUI
import AppKit

@main
struct TesseraApp: App {
    @State private var appState = AppState()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
    }

    var body: some Scene {
        WindowGroup("Tessera") {
            MainWorkspaceView(state: appState)
                .frame(minWidth: 1060, minHeight: 700)
                .onAppear {
                    NSApplication.shared.activate(ignoringOtherApps: true)
                }
        }
        .defaultSize(width: 1340, height: 860)
        .windowStyle(.titleBar)
        .commands {
            CommandMenu("Navigate") {
                Button("Next Step") {
                    appState.nextStepOrLesson()
                }
                .keyboardShortcut(.rightArrow, modifiers: [])

                Button("Previous Step") {
                    appState.previousStep()
                }
                .keyboardShortcut(.leftArrow, modifiers: [])

                Button(appState.isPlaying ? "Pause Auto-Play" : "Play Lesson Steps") {
                    appState.togglePlayback()
                }
                .keyboardShortcut("p", modifiers: .command)

                Divider()

                Button("Quick Search…") {
                    appState.toggleSearch()
                }
                .keyboardShortcut("k", modifiers: .command)

                Button("Toggle Curriculum Sidebar") {
                    appState.toggleDrawer()
                }
                .keyboardShortcut("\\", modifiers: .command)

                Button("Switch Light / Dark Theme") {
                    appState.toggleTheme()
                }
                .keyboardShortcut("l", modifiers: [.command, .shift])
            }
        }
    }
}
