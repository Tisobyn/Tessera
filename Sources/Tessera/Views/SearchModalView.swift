import SwiftUI

struct SearchModalView: View {
    @Bindable var state: AppState
    @State private var query: String = ""
    @State private var selectedIndex: Int = 0
    @FocusState private var isInputFocused: Bool

    private var theme: TesseraTheme { state.theme }

    private struct SearchResultItem: Identifiable {
        let id: String
        let lesson: Lesson
        let chapter: Chapter
        let continueStep: Int?
        let subtitleOverride: String?
    }

    private var flattenedResults: [SearchResultItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        var list: [SearchResultItem] = []

        if trimmed.isEmpty {
            // Recent lessons first
            for recent in state.recentLessons {
                if let lesson = state.allLessons.first(where: { $0.id == recent.lessonId }),
                   let chapter = state.chapters.first(where: { $0.id == lesson.chapterId }) {
                    let stepIdx = max(0, min(recent.stepIndex, lesson.steps.count - 1))
                    let stepTitle = lesson.steps[stepIdx].title
                    list.append(SearchResultItem(
                        id: "recent-\(lesson.id)",
                        lesson: lesson,
                        chapter: chapter,
                        continueStep: stepIdx,
                        subtitleOverride: "Continue at step \(stepIdx + 1): \(stepTitle)"
                    ))
                }
            }
        }

        for chapter in state.chapters {
            for lesson in chapter.lessons {
                if trimmed.isEmpty ||
                    lesson.title.lowercased().contains(trimmed) ||
                    lesson.subtitle.lowercased().contains(trimmed) ||
                    chapter.title.lowercased().contains(trimmed) ||
                    lesson.steps.contains(where: { $0.title.lowercased().contains(trimmed) }) {
                    list.append(SearchResultItem(
                        id: "lesson-\(lesson.id)",
                        lesson: lesson,
                        chapter: chapter,
                        continueStep: nil,
                        subtitleOverride: nil
                    ))
                }
            }
        }
        return list
    }

    var body: some View {
        let results = flattenedResults
        let recentItems = results.filter { $0.continueStep != nil }
        let catalogItems = results.filter { $0.continueStep == nil }

        VStack(spacing: 0) {
            // Search Bar Input Row
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(theme.textSecondary)

                TextField("Search lessons, concepts, algorithms...", text: $query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 15))
                    .foregroundStyle(theme.textPrimary)
                    .focused($isInputFocused)
                    .onSubmit {
                        openSelected(from: results)
                    }

                if !query.isEmpty {
                    Button {
                        query = ""
                        selectedIndex = 0
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(theme.textMuted)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    state.isSearchOpen = false
                } label: {
                    Text("esc")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(theme.textSecondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3.5)
                        .background(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(theme.cardElevated)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(theme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .frame(height: 54)
            .overlay(alignment: .bottom) {
                Rectangle().fill(theme.border).frame(height: 1)
            }

            // Results List
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(alignment: .leading, spacing: 6) {
                        if results.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 24))
                                    .foregroundStyle(theme.textMuted)
                                Text("No matching topics found")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(theme.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)
                        } else {
                            // RECENT section
                            if !recentItems.isEmpty {
                                HStack {
                                    Text("RECENT")
                                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                        .tracking(0.8)
                                        .foregroundStyle(theme.textMuted)
                                    Spacer()
                                    Text("\(recentItems.count)")
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundStyle(theme.textMuted)
                                }
                                .padding(.horizontal, 14)
                                .padding(.top, 10)
                                .padding(.bottom, 2)

                                ForEach(Array(recentItems.enumerated()), id: \.element.id) { idx, item in
                                    resultRow(item: item, flatIndex: idx, showChapterInline: true)
                                        .id(idx)
                                }
                            }

                            // Grouped by Chapter
                            ForEach(state.chapters) { chapter in
                                let chapterMatches = catalogItems.filter { $0.chapter.id == chapter.id }
                                if !chapterMatches.isEmpty {
                                    HStack {
                                        Text("\(chapter.number) · \(chapter.title.uppercased())")
                                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                            .tracking(0.8)
                                            .foregroundStyle(theme.textMuted)
                                        Spacer()
                                        Text("\(state.completedCount(in: chapter))/\(chapter.lessons.count) done")
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundStyle(theme.textMuted)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.top, 14)
                                    .padding(.bottom, 2)

                                    ForEach(chapterMatches) { item in
                                        let flatIdx = results.firstIndex(where: { $0.id == item.id }) ?? 0
                                        resultRow(item: item, flatIndex: flatIdx, showChapterInline: false)
                                            .id(flatIdx)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 12)
                }
                .onChange(of: selectedIndex) { _, newIdx in
                    proxy.scrollTo(newIdx, anchor: .center)
                }
            }

            // Footer Bar
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    keyCap("↑")
                    keyCap("↓")
                    Text("move")
                        .font(.system(size: 11.5))
                        .foregroundStyle(theme.textSecondary)
                }
                HStack(spacing: 4) {
                    keyCap("↵")
                    Text("open")
                        .font(.system(size: 11.5))
                        .foregroundStyle(theme.textSecondary)
                }
                HStack(spacing: 4) {
                    keyCap("esc")
                    Text("close")
                        .font(.system(size: 11.5))
                        .foregroundStyle(theme.textSecondary)
                }
                Spacer()
                Text("\(state.allLessons.count) lessons · \(state.totalStepsCount) steps")
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundStyle(theme.textMuted)
            }
            .padding(.horizontal, 16)
            .frame(height: 42)
            .background(theme.cardBackground)
            .overlay(alignment: .top) {
                Rectangle().fill(theme.border).frame(height: 1)
            }
        }
        .frame(width: 620, height: 540)
        .background(theme.modalBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(theme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.45), radius: 36, y: 16)
        .onAppear {
            selectedIndex = 0
            isInputFocused = true
        }
        .onChange(of: query) { _, _ in
            selectedIndex = 0
        }
        .onKeyPress(.upArrow) {
            if !results.isEmpty {
                selectedIndex = max(0, selectedIndex - 1)
            }
            return .handled
        }
        .onKeyPress(.downArrow) {
            if !results.isEmpty {
                selectedIndex = min(results.count - 1, selectedIndex + 1)
            }
            return .handled
        }
        .onKeyPress(.escape) {
            state.isSearchOpen = false
            return .handled
        }
    }

    @ViewBuilder
    private func resultRow(item: SearchResultItem, flatIndex: Int, showChapterInline: Bool) -> some View {
        let isSelected = flatIndex == selectedIndex
        let isDone = state.completedLessonIds.contains(item.lesson.id)

        Button {
            state.selectLesson(item.lesson.id, step: item.continueStep ?? 0)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isDone ? "checkmark.circle.fill" : "doc.text")
                    .font(.system(size: 13.5))
                    .foregroundStyle(isSelected || isDone ? theme.accent : theme.textMuted)
                    .frame(width: 30, height: 30)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(isSelected ? theme.accentSoftFill : theme.cardElevated)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(isSelected ? theme.accent.opacity(0.6) : theme.subtleBorder, lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(item.lesson.title)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(theme.textPrimary)

                        if showChapterInline {
                            Text("\(item.chapter.number) · \(item.chapter.title)")
                                .font(.system(size: 11.5))
                                .foregroundStyle(theme.textSecondary)
                        }
                    }

                    Text(item.subtitleOverride ?? item.lesson.subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(theme.textSecondary)
                        .lineLimit(1)
                }

                Spacer()

                Text("\(item.lesson.steps.count) steps")
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundStyle(theme.textMuted)

                if isSelected {
                    Text("↵")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.accent)
                        .frame(width: 24, height: 22)
                        .background(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(theme.accentSoftFill)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .strokeBorder(theme.accent.opacity(0.6), lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? theme.accentRowHighlight : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(isSelected ? theme.accent.opacity(0.55) : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            if hovering { selectedIndex = flatIndex }
        }
    }

    private func openSelected(from results: [SearchResultItem]) {
        guard !results.isEmpty else { return }
        let idx = max(0, min(selectedIndex, results.count - 1))
        let item = results[idx]
        state.selectLesson(item.lesson.id, step: item.continueStep ?? 0)
    }

    private func keyCap(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
            .foregroundStyle(theme.textSecondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 2.5)
            .background(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(theme.cardElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(theme.border, lineWidth: 1)
            )
    }
}
