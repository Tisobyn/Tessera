import Foundation

enum Curriculum {
    static let allChapters: [Chapter] = [
        Chapter(
            id: "01", number: "01", title: "Foundations", emblem: .stairs,
            lessons: LessonsPart1.foundations
        ),
        Chapter(
            id: "02", number: "02", title: "Arrays & Strings", emblem: .arrayRail,
            lessons: LessonsPart1.arraysAndStrings
        ),
        Chapter(
            id: "03", number: "03", title: "Linked Lists", emblem: .linkedBlocks,
            lessons: LessonsPart1.linkedLists
        ),
        Chapter(
            id: "04", number: "04", title: "Stacks & Queues", emblem: .stackTower,
            lessons: LessonsPart1.stacksAndQueues
        ),
        Chapter(
            id: "05", number: "05", title: "Hashing", emblem: .hashPrism,
            lessons: LessonsPart2.hashing
        ),
        Chapter(
            id: "06", number: "06", title: "Trees", emblem: .treeNodes,
            lessons: LessonsPart2.trees
        ),
        Chapter(
            id: "07", number: "07", title: "Heaps", emblem: .heapPyramid,
            lessons: LessonsPart2.heaps
        ),
        Chapter(
            id: "08", number: "08", title: "Graphs", emblem: .graphBridge,
            lessons: LessonsPart2.graphs
        ),
        Chapter(
            id: "09", number: "09", title: "Sorting & Searching", emblem: .sortSlope,
            lessons: LessonsPart3.sortingAndSearching
        ),
        Chapter(
            id: "10", number: "10", title: "Greedy Algorithms", emblem: .intervalBars,
            lessons: LessonsPart3.greedy
        ),
        Chapter(
            id: "11", number: "11", title: "Backtracking", emblem: .chessGrid,
            lessons: LessonsPart3.backtracking
        ),
        Chapter(
            id: "12", number: "12", title: "Dynamic Programming", emblem: .dpTable,
            lessons: LessonsPart3.dynamicProgramming
        ),
        Chapter(
            id: "13", number: "13", title: "Bit Manipulation", emblem: .bitRow,
            lessons: LessonsPart3.bitManipulation
        ),
        Chapter(
            id: "14", number: "14", title: "Hard Problems", emblem: .hardCube,
            lessons: LessonsPart3.hardProblems
        )
    ]

    // Concise factory helper for constructing multi-step interactive lessons cleanly
    static func makeLesson(
        id: String,
        chapterId: String,
        index: Int,
        total: Int,
        title: String,
        subtitle: String,
        pseudocode: [String],
        steps: [LessonStep]
    ) -> Lesson {
        Lesson(
            id: id,
            chapterId: chapterId,
            indexInChapter: index,
            totalInChapter: total,
            title: title,
            subtitle: subtitle,
            pseudocode: pseudocode,
            steps: steps
        )
    }

    static func step(
        _ id: Int,
        badge: String,
        title: String,
        paragraphs: [String],
        callout: StepCallout? = nil,
        lines: Set<Int> = [],
        cards: [StateCard] = [],
        scene: IsometricSceneSpec
    ) -> LessonStep {
        LessonStep(
            id: id,
            badge: badge,
            title: title,
            paragraphs: paragraphs,
            callout: callout,
            highlightedLines: lines,
            stateCards: cards,
            scene: scene
        )
    }

    static func kvCard(
        _ title: String,
        badge: String? = nil,
        footer: String? = nil,
        rows: [MetricRow]
    ) -> StateCard {
        StateCard(title: title, badge: badge, footer: footer, content: .keyValues(rows))
    }

    static func cells(
        _ values: [String],
        active: Set<Int> = [],
        dimmed: Set<Int> = [],
        done: Set<Int> = [],
        empty: Set<Int> = [],
        heights: [Double]? = nil,
        indexLabels: [String]? = nil
    ) -> [IsoArrayCell] {
        values.enumerated().map { idx, val in
            let state: IsoBlockState
            if empty.contains(idx) { state = .empty }
            else if active.contains(idx) { state = .active }
            else if dimmed.contains(idx) { state = .dimmed }
            else if done.contains(idx) { state = .done }
            else { state = .normal }
            let h = (heights != nil && idx < heights!.count) ? heights![idx] : 1.0
            let lbl = (indexLabels != nil && idx < indexLabels!.count) ? indexLabels![idx] : "\(idx)"
            return IsoArrayCell(val, index: lbl, state: state, height: h)
        }
    }
}
