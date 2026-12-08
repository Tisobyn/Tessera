import SwiftUI

struct InspectorColumnView: View {
    @Bindable var state: AppState

    private var theme: TesseraTheme { state.theme }
    private var lesson: Lesson { state.currentLesson }
    private var step: LessonStep { state.currentStep }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 14) {
                // Card 1: Narrative & Step Controls
                NarrativeStepCard(state: state)

                // Card 2: Step-Synchronized Pseudocode (shown when lesson has pseudocode)
                if !lesson.pseudocode.isEmpty {
                    PseudocodeCard(
                        lines: lesson.pseudocode,
                        highlightedLines: step.highlightedLines,
                        theme: theme
                    )
                }

                // Card 3+: Custom Live State / Metrics Cards
                ForEach(step.stateCards) { card in
                    LiveStateCardView(card: card, theme: theme)
                }
            }
            .padding(.bottom, 8)
        }
    }
}

// MARK: - Card 1: Narrative Step Card

private struct NarrativeStepCard: View {
    @Bindable var state: AppState

    private var theme: TesseraTheme { state.theme }
    private var lesson: Lesson { state.currentLesson }
    private var step: LessonStep { state.currentStep }

    private var nextButtonTitle: String {
        if state.currentStepIndex + 1 < lesson.steps.count {
            return "Next: \(lesson.steps[state.currentStepIndex + 1].title)"
        } else if let next = state.nextLesson {
            return "Next lesson: \(next.title)"
        } else {
            return "Course complete"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Top metadata row
            HStack {
                Text("STEP \(state.currentStepIndex + 1) / \(lesson.steps.count)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.textSecondary)

                Spacer()

                Text(step.badge.uppercased())
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(theme.accent)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(theme.accentSoftFill)
                    )
            }

            // Step title
            Text(step.title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(theme.textPrimary)

            // Body paragraphs (supports inline **bold**, *italic*, `code`)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(step.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                    markdownText(paragraph)
                        .font(.system(size: 14, weight: .regular))
                        .lineSpacing(4)
                        .foregroundStyle(theme.textPrimary.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // Optional tinted callout box (NOTICE / READ IT AS / RULE OF THUMB)
            if let callout = step.callout {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 28, height: 28)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(theme.accentSoftFill)
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(callout.label.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(0.7)
                            .foregroundStyle(theme.accent)
                        Text(callout.text)
                            .font(.system(size: 13))
                            .lineSpacing(3)
                            .foregroundStyle(theme.textPrimary.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(theme.accentCalloutFill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(theme.accentCalloutBorder, lineWidth: 1)
                )
            }

            Spacer(minLength: 4)

            // Back / Next footer actions
            HStack(spacing: 10) {
                Button {
                    state.previousStep()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 13.5, weight: .semibold))
                    }
                    .foregroundStyle(state.canGoBack ? theme.textPrimary : theme.textMuted)
                    .padding(.horizontal, 16)
                    .frame(height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(theme.cardElevated)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(theme.border, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(!state.canGoBack)

                let isFinishedCourse = state.isLastStep && state.nextLesson == nil
                Button {
                    if isFinishedCourse {
                        state.activeSection = .progress
                    } else {
                        state.nextStepOrLesson()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(nextButtonTitle)
                            .font(.system(size: 13.5, weight: .semibold))
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Image(systemName: isFinishedCourse ? "checkmark.circle.fill" : "arrow.right")
                            .font(.system(size: 12.5, weight: .semibold))
                    }
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(theme.accentButtonGradient)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .tesseraCard(theme, cornerRadius: 14, padding: 18)
    }

    private func markdownText(_ raw: String) -> Text {
        if let attr = try? AttributedString(markdown: raw, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
            return Text(attr)
        }
        return Text(raw)
    }
}

// MARK: - Card 2: Step-Synchronized Pseudocode Card

private struct PseudocodeCard: View {
    let lines: [String]
    let highlightedLines: Set<Int>
    let theme: TesseraTheme

    private static let keywords: Set<String> = [
        "return", "for", "each", "in", "if", "else", "while", "repeat",
        "from", "to", "down", "and", "or", "not", "is", "of", "by", "continue", "break"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "list.bullet.rectangle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(theme.accent)
                Text("Pseudocode")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
            }

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(lines.enumerated()), id: \.offset) { idx, line in
                    let lineNum = idx + 1
                    let isHighlighted = highlightedLines.contains(lineNum)
                    let dimOthers = !highlightedLines.isEmpty && !isHighlighted

                    HStack(alignment: .top, spacing: 12) {
                        Text("\(lineNum)")
                            .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(theme.codeLineNumber)
                            .frame(width: 22, alignment: .trailing)

                        highlightedCodeText(line, dimmed: dimOthers)
                            .font(.system(size: 12.5, weight: .regular, design: .monospaced))
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 3.5)
                    .padding(.horizontal, 10)
                    .background(isHighlighted ? theme.codeActiveRow : Color.clear)
                    .overlay(alignment: .leading) {
                        if isHighlighted {
                            Rectangle()
                                .fill(theme.accent)
                                .frame(width: 2.5)
                        }
                    }
                }
            }
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(theme.codeBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(theme.subtleBorder, lineWidth: 1)
            )
        }
        .tesseraCard(theme, cornerRadius: 14, padding: 16)
    }

    private func highlightedCodeText(_ line: String, dimmed: Bool) -> Text {
        if line.trimmingCharacters(in: .whitespaces).isEmpty {
            return Text(" ")
        }

        // Split out trailing // comment
        if let commentRange = line.range(of: "//") {
            let codePart = String(line[..<commentRange.lowerBound])
            let commentPart = String(line[commentRange.lowerBound...])
            return colorizeCode(codePart, dimmed: dimmed) +
                Text(commentPart)
                    .italic()
                    .foregroundStyle(theme.codeComment)
        }
        return colorizeCode(line, dimmed: dimmed)
    }

    private func colorizeCode(_ code: String, dimmed: Bool) -> Text {
        let baseColor = dimmed ? theme.codeTextDimmed : theme.codeTextActive
        let kwColor = dimmed ? theme.codeKeyword.opacity(0.45) : theme.codeKeyword
        let opColor = dimmed ? theme.codeOperator.opacity(0.45) : theme.codeOperator

        // Tokenize preserving whitespace and highlighting keywords & ← arrows
        var result = Text("")
        var current = ""
        var inWord = false

        func flush() {
            guard !current.isEmpty else { return }
            if inWord && Self.keywords.contains(current) {
                result = result + Text(current).foregroundStyle(kwColor)
            } else {
                result = result + Text(current).foregroundStyle(baseColor)
            }
            current = ""
        }

        for ch in code {
            if ch == "←" || ch == "≤" || ch == "≥" || ch == "≠" {
                flush()
                result = result + Text(String(ch)).foregroundStyle(opColor)
                continue
            }
            let isLetter = ch.isLetter || ch == "_"
            if isLetter != inWord {
                flush()
                inWord = isLetter
            }
            current.append(ch)
        }
        flush()
        return result
    }
}

// MARK: - Card 3+: Custom Live State / Metrics Cards

private struct LiveStateCardView: View {
    let card: StateCard
    let theme: TesseraTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(card.title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)

                Spacer()

                if let badge = card.badge {
                    Text(badge)
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3.5)
                        .background(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(theme.accentSoftFill)
                        )
                }
            }

            switch card.content {
            case let .keyValues(rows):
                VStack(spacing: 6) {
                    ForEach(rows) { row in
                        HStack(spacing: 8) {
                            Text(row.label)
                                .font(.system(size: 13, weight: row.highlighted ? .bold : .semibold))
                                .foregroundStyle(theme.textPrimary)

                            if let sub = row.subtitle {
                                Text(sub)
                                    .font(.system(size: 12))
                                    .foregroundStyle(theme.textSecondary)
                            }

                            Spacer(minLength: 6)

                            if let ratio = row.progress {
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(theme.border)
                                        Capsule()
                                            .fill(theme.accent)
                                            .frame(width: max(4, geo.size.width * CGFloat(max(0, min(1, ratio)))))
                                    }
                                }
                                .frame(width: 72, height: 6)
                            }

                            HStack(spacing: 5) {
                                ForEach(Array(row.values.enumerated()), id: \.offset) { _, val in
                                    Text(val)
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                        .foregroundStyle(row.highlighted ? Color.white : theme.textPrimary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                .fill(row.highlighted ? theme.accent : theme.cardElevated)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(row.highlighted ? theme.accentRowHighlight : Color.clear)
                        )
                    }
                }

            case let .searchSpace(items, summaryBold, summaryRest, trail):
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 5) {
                        ForEach(items) { item in
                            Text(item.label)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(searchItemFg(item.state))
                                .frame(maxWidth: .infinity)
                                .frame(height: 30)
                                .background(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .fill(searchItemBg(item.state))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .strokeBorder(item.state == .mid || item.state == .found ? theme.accent : Color.clear, lineWidth: 1.5)
                                )
                        }
                    }

                    HStack(spacing: 4) {
                        Text(summaryBold)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                        Text(summaryRest)
                            .font(.system(size: 13))
                            .foregroundStyle(theme.textSecondary)
                    }

                    HStack(spacing: 6) {
                        ForEach(Array(trail.enumerated()), id: \.offset) { idx, t in
                            if idx > 0 {
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(theme.textMuted)
                            }
                            let isLast = idx == trail.count - 1
                            Text(t)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(isLast ? (theme.isDark ? Color(hex: 0x111112) : Color.white) : theme.textSecondary)
                                .padding(.horizontal, isLast ? 7 : 2)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(isLast ? theme.textPrimary : Color.clear)
                                )
                        }
                    }
                }

            case let .bars(subtitle, rows):
                VStack(alignment: .leading, spacing: 10) {
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 12.5))
                            .foregroundStyle(theme.textSecondary)
                    }
                    ForEach(rows) { row in
                        HStack(spacing: 10) {
                            HStack(spacing: 4) {
                                Text(row.boldPrefix)
                                    .font(.system(size: 12.5, weight: .bold))
                                    .foregroundStyle(theme.textPrimary)
                                Text(row.mutedSuffix)
                                    .font(.system(size: 12))
                                    .foregroundStyle(theme.textSecondary)
                            }
                            .frame(width: 112, alignment: .leading)

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(theme.cardElevated)
                                    Capsule()
                                        .fill(theme.accent)
                                        .frame(width: max(10, geo.size.width * CGFloat(max(0, min(1, row.ratio)))))
                                }
                            }
                            .frame(height: 7)

                            Text(row.valueLabel)
                                .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(theme.textPrimary)
                                .frame(width: 26, alignment: .trailing)
                        }
                    }
                }

            case let .badgeGroups(groups):
                VStack(spacing: 8) {
                    ForEach(groups) { group in
                        HStack(spacing: 8) {
                            Text(group.label)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(theme.textPrimary)
                            if let sub = group.subtitle {
                                Text(sub)
                                    .font(.system(size: 12))
                                    .foregroundStyle(theme.textSecondary)
                            }
                            Spacer()
                            HStack(spacing: 5) {
                                if group.chips.isEmpty {
                                    Text("—")
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(theme.textMuted)
                                } else {
                                    ForEach(group.chips) { chip in
                                        Text(chip.text)
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .foregroundStyle(chip.highlighted ? Color.white : theme.textPrimary)
                                            .frame(minWidth: 24, minHeight: 24)
                                            .padding(.horizontal, 5)
                                            .background(
                                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                    .fill(chip.highlighted ? theme.accent : theme.cardElevated)
                                            )
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(group.highlighted ? theme.accentRowHighlight : Color.clear)
                        )
                    }
                }
            }

            if let footer = card.footer {
                Text(footer)
                    .font(.system(size: 12))
                    .foregroundStyle(theme.textSecondary)
                    .padding(.top, 2)
            }
        }
        .tesseraCard(theme, cornerRadius: 14, padding: 16)
    }

    private func searchItemBg(_ st: SearchItemState) -> Color {
        switch st {
        case .eliminated: return theme.cardElevated.opacity(0.6)
        case .candidate: return theme.accentRowHighlight
        case .mid: return theme.accentRowHighlight
        case .found: return theme.accent
        }
    }

    private func searchItemFg(_ st: SearchItemState) -> Color {
        switch st {
        case .eliminated: return theme.textMuted
        case .candidate: return theme.textPrimary
        case .mid: return theme.textPrimary
        case .found: return Color.white
        }
    }
}
