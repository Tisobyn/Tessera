import SwiftUI

// MARK: - Cheatsheets View

struct CheatsheetsView: View {
    @Bindable var state: AppState
    private var theme: TesseraTheme { state.theme }

    private struct SheetRow: Identifiable {
        let id = UUID()
        let name: String
        let access: String
        let search: String
        let insert: String
        let delete: String
        let space: String
        let lessonId: String
    }

    private let structures: [SheetRow] = [
        SheetRow(name: "Array / Dynamic Array", access: "O(1)", search: "O(n)", insert: "O(1)* / O(n)", delete: "O(n)", space: "O(n)", lessonId: "arrays"),
        SheetRow(name: "Singly / Doubly Linked List", access: "O(n)", search: "O(n)", insert: "O(1)", delete: "O(1)", space: "O(n)", lessonId: "linked-lists"),
        SheetRow(name: "Stack / Queue / Deque", access: "O(1) ends", search: "O(n)", insert: "O(1)", delete: "O(1)", space: "O(n)", lessonId: "stacks"),
        SheetRow(name: "Hash Table / Map / Set", access: "—", search: "O(1) avg", insert: "O(1) avg", delete: "O(1) avg", space: "O(n)", lessonId: "hash-tables"),
        SheetRow(name: "Balanced BST (AVL / RB)", access: "O(log n)", search: "O(log n)", insert: "O(log n)", delete: "O(log n)", space: "O(n)", lessonId: "balanced-trees"),
        SheetRow(name: "Binary Heap / Priority Queue", access: "O(1) top", search: "O(n)", insert: "O(log n)", delete: "O(log n)", space: "O(n)", lessonId: "binary-heaps"),
        SheetRow(name: "Trie (word length L)", access: "—", search: "O(L)", insert: "O(L)", delete: "O(L)", space: "O(total chars)", lessonId: "tries"),
        SheetRow(name: "Segment Tree", access: "O(log n)", search: "O(log n) range", insert: "O(log n) upd", delete: "—", space: "O(n)", lessonId: "segment-trees"),
        SheetRow(name: "Union-Find (DSU)", access: "—", search: "O(α(n))", insert: "O(α(n))", delete: "—", space: "O(n)", lessonId: "union-find")
    ]

    private let algorithms: [(name: String, time: String, space: String, note: String, lessonId: String)] = [
        ("Binary Search", "O(log n)", "O(1)", "Requires sorted or monotonic predicate", "binary-search"),
        ("Merge Sort", "O(n log n)", "O(n)", "Stable, worst-case guaranteed", "merge-sort"),
        ("Quick Sort", "O(n log n) avg", "O(log n)", "In-place, fast cache locality (random pivot)", "quick-sort"),
        ("Heap Sort", "O(n log n)", "O(1)", "In-place, guaranteed worst case", "heap-sort"),
        ("Counting / Radix Sort", "O(n + k) / O(dn)", "O(n + k)", "Non-comparison linear integer sort", "counting-radix-sort"),
        ("BFS / DFS", "O(V + E)", "O(V)", "BFS = unweighted shortest path; DFS = cycles/topo", "breadth-first-search"),
        ("Dijkstra's Algorithm", "O((V+E) log V)", "O(V)", "Weighted shortest paths (weights ≥ 0)", "shortest-paths"),
        ("Bellman–Ford", "O(V · E)", "O(V)", "Handles negative weights & detects negative cycles", "bellman-ford"),
        ("Kruskal / Prim MST", "O(E log E)", "O(V)", "Minimum cost spanning tree", "minimum-spanning-trees"),
        ("0/1 Knapsack DP", "O(n · W)", "O(W)", "Optimal packing with rolling row", "knapsack")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Algorithm & Complexity Reference")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textPrimary)
                    Text("Click any row to jump straight into its interactive 2.5D visual lesson.")
                        .font(.system(size: 13.5))
                        .foregroundStyle(theme.textSecondary)
                }

                // Data Structures Table
                VStack(alignment: .leading, spacing: 12) {
                    Text("DATA STRUCTURES")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.accent)

                    headerRow(["Structure", "Access", "Search", "Insert", "Delete", "Space"])

                    ForEach(structures) { row in
                        Button {
                            state.selectLesson(row.lessonId, step: 0)
                        } label: {
                            HStack {
                                Text(row.name)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(theme.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                monoCell(row.access)
                                monoCell(row.search)
                                monoCell(row.insert)
                                monoCell(row.delete)
                                monoCell(row.space)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(theme.cardElevated.opacity(0.65))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .tesseraCard(theme, cornerRadius: 16, padding: 18)

                // Core Algorithms Table
                VStack(alignment: .leading, spacing: 12) {
                    Text("CORE ALGORITHMS")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.accent)

                    ForEach(algorithms, id: \.name) { algo in
                        Button {
                            state.selectLesson(algo.lessonId, step: 0)
                        } label: {
                            HStack(spacing: 12) {
                                Text(algo.name)
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundStyle(theme.textPrimary)
                                    .frame(width: 200, alignment: .leading)

                                Text(algo.time)
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .background(RoundedRectangle(cornerRadius: 6).fill(theme.accent))
                                    .frame(width: 145, alignment: .leading)

                                Text(algo.space)
                                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(theme.textPrimary)
                                    .frame(width: 90, alignment: .leading)

                                Text(algo.note)
                                    .font(.system(size: 12.5))
                                    .foregroundStyle(theme.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(theme.textMuted)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(theme.cardElevated.opacity(0.65))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .tesseraCard(theme, cornerRadius: 16, padding: 18)
            }
            .padding(22)
        }
    }

    private func headerRow(_ cols: [String]) -> some View {
        HStack {
            Text(cols[0])
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(theme.textMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(cols.dropFirst(), id: \.self) { col in
                Text(col)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.textMuted)
                    .frame(width: 112, alignment: .leading)
            }
        }
        .padding(.horizontal, 12)
    }

    private func monoCell(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold, design: .monospaced))
            .foregroundStyle(text.contains("O(1)") || text.contains("log") ? theme.accent : theme.textPrimary)
            .frame(width: 112, alignment: .leading)
    }
}

// MARK: - Progress Dashboard View

struct ProgressDashboardView: View {
    @Bindable var state: AppState
    private var theme: TesseraTheme { state.theme }

    private let columns = [GridItem(.adaptive(minimum: 270, maximum: 360), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your Progress")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                        Text("\(state.completedLessonIds.count) of \(state.allLessons.count) lessons completed across 14 chapters (\(state.totalStepsCount) interactive steps).")
                            .font(.system(size: 13.5))
                            .foregroundStyle(theme.textSecondary)
                    }

                    Spacer()

                    Button {
                        state.resetProgress()
                    } label: {
                        Text("Reset Progress")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(theme.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 8).fill(theme.cardElevated))
                            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(theme.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                // Overall Progress Card
                VStack(alignment: .leading, spacing: 10) {
                    let pct = state.allLessons.isEmpty ? 0.0 : Double(state.completedLessonIds.count) / Double(state.allLessons.count)
                    HStack {
                        Text("COURSE COMPLETION")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(theme.accent)
                        Spacer()
                        Text("\(Int(pct * 100))%")
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundStyle(theme.textPrimary)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(theme.cardElevated)
                            Capsule()
                                .fill(theme.accent)
                                .frame(width: max(pct > 0 ? 10 : 0, geo.size.width * CGFloat(pct)))
                        }
                    }
                    .frame(height: 10)
                }
                .tesseraCard(theme, cornerRadius: 14, padding: 18)

                // Chapter Grid
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(state.chapters) { chapter in
                        let done = state.completedCount(in: chapter)
                        let total = chapter.lessons.count
                        let ratio = total == 0 ? 0.0 : Double(done) / Double(total)

                        Button {
                            if let firstUnfinished = chapter.lessons.first(where: { !state.completedLessonIds.contains($0.id) }) {
                                state.selectLesson(firstUnfinished.id, step: 0)
                            } else if let first = chapter.lessons.first {
                                state.selectLesson(first.id, step: 0)
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(chapter.number)
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(RoundedRectangle(cornerRadius: 5).fill(theme.accent))
                                    Text(chapter.title)
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .foregroundStyle(theme.textPrimary)
                                    Spacer()
                                    ChapterEmblemView(kind: chapter.emblem, theme: theme)
                                        .scaleEffect(0.72)
                                        .frame(width: 46, height: 34)
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(theme.cardElevated)
                                        Capsule()
                                            .fill(theme.accent)
                                            .frame(width: max(ratio > 0 ? 8 : 0, geo.size.width * CGFloat(ratio)))
                                    }
                                }
                                .frame(height: 6)

                                HStack {
                                    Text("\(done) / \(total) lessons done")
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(theme.textSecondary)
                                    Spacer()
                                    Text("Continue →")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(theme.accent)
                                }
                            }
                            .tesseraCard(theme, cornerRadius: 14, padding: 16)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(22)
        }
    }
}

// MARK: - Interactive Practice & Challenges View

struct PracticeQuizView: View {
    @Bindable var state: AppState
    let isChallengesMode: Bool

    @State private var currentIdx = 0
    @State private var selectedAnswer: Int? = nil
    @State private var score = 0

    private var theme: TesseraTheme { state.theme }

    private struct QuizQuestion {
        let tag: String
        let prompt: String
        let options: [String]
        let correctIndex: Int
        let explanation: String
        let relatedLessonId: String
    }

    private var questions: [QuizQuestion] {
        if isChallengesMode {
            return [
                QuizQuestion(
                    tag: "CHALLENGE 1",
                    prompt: "You must find the shortest path in a road graph that includes negative-weight toll rebates. Which algorithm works reliably?",
                    options: ["Dijkstra's Algorithm", "Breadth-First Search", "Bellman–Ford", "Prim's Algorithm"],
                    correctIndex: 2,
                    explanation: "Negative edge weights break Dijkstra's greedy assumption. Bellman–Ford relaxes all edges V − 1 times and detects negative cycles.",
                    relatedLessonId: "bellman-ford"
                ),
                QuizQuestion(
                    tag: "CHALLENGE 2",
                    prompt: "A live telemetry stream sends millions of numbers. You need the median in O(1) at any moment. What pair of structures should you combine?",
                    options: ["Two Stacks", "Max-heap (lower half) + Min-heap (upper half)", "Hash Table + Trie", "Sorted Array + Prefix Sum"],
                    correctIndex: 1,
                    explanation: "Balancing a max-heap on the lower half and a min-heap on the upper half puts the median right at the two heap tops in O(1).",
                    relatedLessonId: "median-of-a-stream"
                ),
                QuizQuestion(
                    tag: "CHALLENGE 3",
                    prompt: "You have an array of 100,000 numbers that updates frequently, and you need fast range sums sum(L..R). What gives O(log n) for both?",
                    options: ["Prefix Sums", "Binary Search", "Segment Tree", "Singly Linked List"],
                    correctIndex: 2,
                    explanation: "Prefix sums require O(n) to rebuild on every update. Segment Trees update and query any range in O(log n).",
                    relatedLessonId: "segment-trees"
                ),
                QuizQuestion(
                    tag: "CHALLENGE 4",
                    prompt: "You need an LRU Cache supporting O(1) get(key) and O(1) put(key, value) with eviction. What two structures combine to achieve this?",
                    options: ["Hash Map + Doubly Linked List", "Binary Heap + Array", "Trie + Stack", "Bloom Filter + Queue"],
                    correctIndex: 0,
                    explanation: "The Hash Map locates any node in O(1), and the Doubly Linked List unlinks and promotes nodes to the front in O(1).",
                    relatedLessonId: "lru-cache"
                )
            ]
        } else {
            return [
                QuizQuestion(
                    tag: "BIG-O DRILL",
                    prompt: "Binary search cuts a sorted shelf of 1 billion items in half on every look. Roughly how many looks does it need at most?",
                    options: ["10 looks", "30 looks", "1,000 looks", "500 million looks"],
                    correctIndex: 1,
                    explanation: "2³⁰ ≈ 1.07 billion, so O(log₂ n) needs at most 30 looks!",
                    relatedLessonId: "binary-search"
                ),
                QuizQuestion(
                    tag: "HEAPS DRILL",
                    prompt: "What is the time complexity of building a binary heap bottom-up from an unsorted array using Floyd's heapify?",
                    options: ["O(1)", "O(log n)", "O(n)", "O(n log n)"],
                    correctIndex: 2,
                    explanation: "Because most nodes sit near the bottom leaves and sift very short distances, bottom-up heapify sums to strictly O(n).",
                    relatedLessonId: "building-a-heap"
                ),
                QuizQuestion(
                    tag: "GRAPHS DRILL",
                    prompt: "In 3-color DFS on a directed graph, hitting which node state proves a cycle exists?",
                    options: ["UNSEEN", "VISITING (currently on recursion stack)", "DONE (already finished)", "Any leaf node"],
                    correctIndex: 1,
                    explanation: "An edge back to a VISITING ancestor forms a back-edge and proves a directed cycle.",
                    relatedLessonId: "cycle-detection"
                ),
                QuizQuestion(
                    tag: "BITS DRILL",
                    prompt: "For a positive integer x, what does `(x & (x - 1)) == 0` test in O(1)?",
                    options: ["x is even", "x is prime", "x is a power of two", "x is negative"],
                    correctIndex: 2,
                    explanation: "x & (x - 1) clears the lowest set 1-bit. If the result is 0, x had exactly one 1-bit — a power of two!",
                    relatedLessonId: "bit-tricks"
                )
            ]
        }
    }

    var body: some View {
        let q = questions[currentIdx % questions.count]
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(isChallengesMode ? "Algorithm Design Challenges" : "Quick Practice Drills")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                        Text("Test your intuition and jump straight to the matching 2.5D visual lesson.")
                            .font(.system(size: 13.5))
                            .foregroundStyle(theme.textSecondary)
                    }
                    Spacer()
                    Text("Score: \(score)")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 8).fill(theme.accentSoftFill))
                }

                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("\(currentIdx + 1) / \(questions.count)")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(theme.textSecondary)
                        Spacer()
                        Text(q.tag)
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(theme.accent)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(RoundedRectangle(cornerRadius: 6).fill(theme.accentSoftFill))
                    }

                    Text(q.prompt)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(spacing: 9) {
                        ForEach(Array(q.options.enumerated()), id: \.offset) { idx, opt in
                            let isChosen = selectedAnswer == idx
                            let isCorrect = idx == q.correctIndex
                            let revealed = selectedAnswer != nil

                            Button {
                                guard selectedAnswer == nil else { return }
                                selectedAnswer = idx
                                if idx == q.correctIndex { score += 1 }
                            } label: {
                                HStack(spacing: 12) {
                                    Text(["A", "B", "C", "D"][idx])
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                        .foregroundStyle((revealed && isCorrect) || isChosen ? Color.white : theme.textSecondary)
                                        .frame(width: 26, height: 26)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(revealed && isCorrect ? Color.green.opacity(0.8) : (isChosen ? theme.accent : theme.cardElevated))
                                        )
                                    Text(opt)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(theme.textPrimary)
                                    Spacer()
                                    if revealed && isCorrect {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color.green)
                                    } else if revealed && isChosen && !isCorrect {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(theme.accent)
                                    }
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(isChosen ? theme.accentRowHighlight : theme.cardElevated.opacity(0.6))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(revealed && isCorrect ? Color.green.opacity(0.7) : (isChosen ? theme.accent : theme.border), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if selectedAnswer != nil {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(q.explanation)
                                .font(.system(size: 13.5))
                                .foregroundStyle(theme.textPrimary)

                            HStack(spacing: 10) {
                                Button {
                                    state.selectLesson(q.relatedLessonId, step: 0)
                                } label: {
                                    Text("Review Lesson →")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(theme.accent)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(RoundedRectangle(cornerRadius: 8).fill(theme.accentSoftFill))
                                }
                                .buttonStyle(.plain)

                                Spacer()

                                Button {
                                    selectedAnswer = nil
                                    currentIdx = (currentIdx + 1) % questions.count
                                } label: {
                                    Text("Next Question →")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(RoundedRectangle(cornerRadius: 8).fill(theme.accent))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 10).fill(theme.accentCalloutFill))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(theme.accentCalloutBorder, lineWidth: 1))
                    }
                }
                .tesseraCard(theme, cornerRadius: 16, padding: 20)
                .frame(maxWidth: 760)
            }
            .padding(24)
        }
    }
}
