import SwiftUI

struct MainWorkspaceView: View {
    @Bindable var state: AppState

    private var theme: TesseraTheme { state.theme }

    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                TopBarView(state: state)

                Group {
                    switch state.activeSection {
                    case .learn:
                        learnWorkspace
                    case .cheatsheets:
                        CheatsheetsView(state: state)
                    case .progress:
                        ProgressDashboardView(state: state)
                    case .practice:
                        PracticeQuizView(state: state, isChallengesMode: false)
                    case .challenges:
                        PracticeQuizView(state: state, isChallengesMode: true)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(theme.windowBackground)

            // Slide-over Course Drawer Overlay
            if state.isDrawerOpen {
                Color.black.opacity(theme.isDark ? 0.50 : 0.24)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            state.isDrawerOpen = false
                        }
                    }
                    .transition(.opacity)

                CourseDrawerView(state: state)
                    .transition(.move(edge: .leading))
                    .zIndex(2)
            }

            // Command-K Search Modal Overlay
            if state.isSearchOpen {
                ZStack {
                    Color.black.opacity(theme.isDark ? 0.58 : 0.30)
                        .ignoresSafeArea()
                        .onTapGesture {
                            state.isSearchOpen = false
                        }
                    SearchModalView(state: state)
                }
                .transition(.opacity)
                .zIndex(3)
            }

            // Transient Toast Notification
            if let message = state.toastMessage {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 12.5))
                            .foregroundStyle(theme.accent)
                        Text(message)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(theme.textPrimary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(theme.cardBackground)
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(theme.border, lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.3), radius: 14, y: 6)
                    .padding(.bottom, 22)
                }
                .frame(maxWidth: .infinity)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(4)
            }
        }
        .preferredColorScheme(state.appearance.isDark ? .dark : .light)
        .focusable(false)
        .onKeyPress(.leftArrow) {
            guard !state.isSearchOpen, state.activeSection == .learn else { return .ignored }
            state.previousStep()
            return .handled
        }
        .onKeyPress(.rightArrow) {
            guard !state.isSearchOpen, state.activeSection == .learn else { return .ignored }
            state.nextStepOrLesson()
            return .handled
        }
        .onKeyPress(.escape) {
            if state.isSearchOpen {
                state.isSearchOpen = false
                return .handled
            }
            if state.isDrawerOpen {
                withAnimation(.easeInOut(duration: 0.2)) {
                    state.isDrawerOpen = false
                }
                return .handled
            }
            return .ignored
        }
    }

    // Main 2-Column Learn Workspace (~59% Left Diagram Stage + ~41% Right Inspector)
    private var learnWorkspace: some View {
        GeometryReader { geo in
            let horizontalPad: CGFloat = 16
            let gap: CGFloat = 14
            let usableW = max(600, geo.size.width - horizontalPad * 2 - gap)
            let rightW = max(350, min(465, usableW * 0.405))
            let leftW = max(320, usableW - rightW)

            HStack(alignment: .top, spacing: gap) {
                LessonStageView(state: state)
                    .frame(width: leftW, height: max(420, geo.size.height - 28))

                InspectorColumnView(state: state)
                    .frame(width: rightW, height: max(420, geo.size.height - 28))
            }
            .padding(.horizontal, horizontalPad)
            .padding(.vertical, 14)
        }
    }
}
