import SwiftUI

struct CourseDrawerView: View {
    @Bindable var state: AppState

    private var theme: TesseraTheme { state.theme }

    var body: some View {
        VStack(spacing: 0) {
            // Drawer Header
            HStack(spacing: 10) {
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(theme.accentBright)
                Text("Curriculum")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
                Spacer()
                Text("\(state.allLessons.count) lessons")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(theme.textSecondary)
            }
            .padding(.horizontal, 18)
            .frame(height: 54)
            .overlay(alignment: .bottom) {
                Rectangle().fill(theme.subtleBorder).frame(height: 1)
            }

            // Accordion Chapters & Lessons
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(state.chapters) { chapter in
                        let isExpanded = state.expandedChapterIds.contains(chapter.id)
                        let doneInChapter = state.completedCount(in: chapter)

                        VStack(alignment: .leading, spacing: 2) {
                            // Chapter row
                            Button {
                                state.toggleChapter(chapter.id)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(theme.textMuted)
                                        .frame(width: 12)

                                    Image(systemName: isExpanded ? "folder.fill" : "folder")
                                        .font(.system(size: 13))
                                        .foregroundStyle(isExpanded ? theme.accent : theme.textSecondary)

                                    Text("\(chapter.number). \(chapter.title)")
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundStyle(theme.textPrimary)
                                        .lineLimit(1)

                                    Spacer()

                                    Text("\(doneInChapter)/\(chapter.lessons.count)")
                                        .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                                        .foregroundStyle(doneInChapter == chapter.lessons.count ? theme.accent : theme.textMuted)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            // Nested lesson links
                            if isExpanded {
                                VStack(alignment: .leading, spacing: 2) {
                                    ForEach(chapter.lessons) { lesson in
                                        let isCurrent = state.currentLessonId == lesson.id && state.activeSection == .learn
                                        let isDone = state.completedLessonIds.contains(lesson.id)

                                        Button {
                                            state.selectLesson(lesson.id, step: 0)
                                        } label: {
                                            HStack(spacing: 9) {
                                                Image(systemName: isDone ? "checkmark.circle.fill" : "doc.text")
                                                    .font(.system(size: 12.5))
                                                    .foregroundStyle(isCurrent || isDone ? theme.accent : theme.textMuted)

                                                Text(lesson.title)
                                                    .font(.system(size: 13, weight: isCurrent ? .semibold : .regular))
                                                    .foregroundStyle(isCurrent ? theme.textPrimary : theme.textPrimary.opacity(0.85))
                                                    .lineLimit(1)

                                                Spacer()
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(
                                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                    .fill(isCurrent ? theme.accentRowHighlight : Color.clear)
                                            )
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.leading, 22)
                                .padding(.trailing, 8)
                                .overlay(alignment: .leading) {
                                    Rectangle()
                                        .fill(theme.border)
                                        .frame(width: 1)
                                        .padding(.leading, 18)
                                        .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 6)
            }

            // Progress Footer
            HStack(spacing: 12) {
                Text("Progress")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(theme.textPrimary)

                GeometryReader { geo in
                    let pct = state.allLessons.isEmpty ? 0 : Double(state.completedLessonIds.count) / Double(state.allLessons.count)
                    ZStack(alignment: .leading) {
                        Capsule().fill(theme.cardElevated)
                        Capsule()
                            .fill(theme.accent)
                            .frame(width: max(pct > 0 ? 6 : 0, geo.size.width * CGFloat(pct)))
                    }
                }
                .frame(height: 6)

                Text("\(state.completedLessonIds.count) / \(state.allLessons.count)")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(theme.textPrimary)
            }
            .padding(.horizontal, 18)
            .frame(height: 52)
            .overlay(alignment: .top) {
                Rectangle().fill(theme.subtleBorder).frame(height: 1)
            }
        }
        .frame(width: 325)
        .background(theme.drawerBackground)
        .overlay(alignment: .trailing) {
            Rectangle().fill(theme.border).frame(width: 1)
        }
        .shadow(color: Color.black.opacity(0.35), radius: 24, x: 8, y: 0)
    }
}
