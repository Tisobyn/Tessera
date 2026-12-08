import SwiftUI

struct LessonStageView: View {
    @Bindable var state: AppState

    private var theme: TesseraTheme { state.theme }
    private var lesson: Lesson { state.currentLesson }
    private var chapter: Chapter { state.currentChapter }
    private var step: LessonStep { state.currentStep }

    var body: some View {
        VStack(spacing: 14) {
            // Lesson Header Row
            HStack(alignment: .center, spacing: 12) {
                Text(lesson.title)
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer()

                VStack(alignment: .trailing, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(chapter.number)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2.5)
                            .background(
                                Capsule()
                                    .fill(theme.accentButtonGradient)
                            )
                        Text(chapter.title)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(theme.textPrimary)
                    }

                    Text("LESSON \(lesson.indexInChapter) OF \(lesson.totalInChapter)")
                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                        .foregroundStyle(theme.textMuted)
                }

                ChapterEmblemView(kind: chapter.emblem, theme: theme)
            }
            .padding(.horizontal, 4)

            // 2.5D Isometric Diagram Canvas (persistent across steps for smooth 60fps spring transitions)
            IsometricSceneView(scene: step.scene, theme: theme)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Bottom Timeline Stepper Card
            LessonStepperBar(state: state)
        }
        .tesseraCard(theme, cornerRadius: 16, padding: 18)
    }
}

private struct LessonStepperBar: View {
    @Bindable var state: AppState

    private var theme: TesseraTheme { state.theme }
    private var steps: [LessonStep] { state.currentLesson.steps }
    private var currentIdx: Int { state.currentStepIndex }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Text("STEP TIMELINE")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .tracking(0.9)
                        .foregroundStyle(theme.accentBright)

                    // Auto-play / Pause pill
                    Button {
                        state.togglePlayback()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: state.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 9.5, weight: .bold))
                            Text(state.isPlaying ? "Pause" : "Play")
                                .font(.system(size: 10.5, weight: .semibold))
                        }
                        .foregroundStyle(state.isPlaying ? Color.white : theme.textPrimary)
                        .padding(.horizontal, 8.5)
                        .padding(.vertical, 3.5)
                        .background(
                            Capsule()
                                .fill(state.isPlaying ? AnyShapeStyle(theme.accentButtonGradient) : AnyShapeStyle(theme.cardElevated))
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(state.isPlaying ? theme.accentBright.opacity(0.6) : theme.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .help(state.isPlaying ? "Pause animation (⌘P)" : "Auto-play lesson steps (⌘P)")

                    // Speed selector pill
                    Button {
                        state.cyclePlaybackSpeed()
                    } label: {
                        Text(state.playbackSpeedLabel)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(theme.textSecondary)
                            .padding(.horizontal, 6.5)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule()
                                    .fill(theme.cardElevated)
                            )
                            .overlay(
                                Capsule()
                                    .strokeBorder(theme.border, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .help("Change playback speed")
                }

                Spacer()

                HStack(spacing: 8) {
                    Text("← →")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(theme.textMuted)
                        .padding(.horizontal, 5.5)
                        .padding(.vertical, 2)
                        .background(RoundedRectangle(cornerRadius: 4).fill(theme.cardElevated))
                    Text("Step \(currentIdx + 1) of \(steps.count)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(theme.textSecondary)
                }
            }

            HStack(spacing: 10) {
                // Previous step button
                Button {
                    state.previousStep()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(state.canGoBack ? theme.textPrimary : theme.textMuted.opacity(0.5))
                        .frame(width: 28, height: 28)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(theme.cardElevated)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(theme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(!state.canGoBack)
                .help("Previous step (←)")

                // Horizontal scrollable timeline nodes
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 0) {
                            ForEach(Array(steps.enumerated()), id: \.offset) { idx, item in
                                StepNodeView(
                                    index: idx,
                                    total: steps.count,
                                    title: item.title,
                                    isCurrent: idx == currentIdx,
                                    isCompleted: idx < currentIdx,
                                    theme: theme
                                ) {
                                    state.goToStep(idx)
                                }
                                .id(idx)
                            }
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                    }
                    .onChange(of: currentIdx) { _, newVal in
                        withAnimation(.easeInOut(duration: 0.25)) {
                            proxy.scrollTo(newVal, anchor: .center)
                        }
                    }
                    .onChange(of: state.currentLessonId) { _, _ in
                        proxy.scrollTo(0, anchor: .leading)
                    }
                }

                // Next step button
                Button {
                    if !state.isLastStep {
                        state.goToStep(currentIdx + 1)
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(!state.isLastStep ? theme.textPrimary : theme.textMuted.opacity(0.5))
                        .frame(width: 28, height: 28)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(theme.cardElevated)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(theme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(state.isLastStep)
                .help("Next step (→)")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(theme.canvasBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(theme.subtleBorder, lineWidth: 1)
        )
    }
}

private struct StepNodeView: View {
    let index: Int
    let total: Int
    let title: String
    let isCurrent: Bool
    let isCompleted: Bool
    let theme: TesseraTheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                HStack(spacing: 0) {
                    // Left connector line
                    Rectangle()
                        .fill(index == 0 ? Color.clear : (isCompleted || isCurrent ? theme.accent.opacity(0.85) : theme.border))
                        .frame(height: 1.5)
                        .frame(maxWidth: .infinity)

                    // Numbered circle node with active coral halo
                    ZStack {
                        if isCurrent {
                            Circle()
                                .fill(theme.accent.opacity(0.24))
                                .frame(width: 34, height: 34)
                        }
                        Circle()
                            .fill(isCurrent ? theme.accent : (isCompleted ? theme.accentRowHighlight : theme.cardElevated))
                            .frame(width: 26, height: 26)
                            .overlay(
                                Circle()
                                    .strokeBorder(
                                        isCurrent ? theme.accentBright : (isCompleted ? theme.accent : theme.border),
                                        lineWidth: 1.2
                                    )
                            )

                        Text("\(index + 1)")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(isCurrent ? Color.white : (isCompleted ? theme.accent : theme.textSecondary))
                    }

                    // Right connector line
                    Rectangle()
                        .fill(index == total - 1 ? Color.clear : (isCompleted ? theme.accent.opacity(0.85) : theme.border))
                        .frame(height: 1.5)
                        .frame(maxWidth: .infinity)
                }
                .frame(height: 34)

                Text(title)
                    .font(.system(size: 11.5, weight: isCurrent ? .semibold : .regular))
                    .foregroundStyle(isCurrent ? theme.textPrimary : theme.textSecondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(width: 122)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
