import Foundation

enum LessonsPart3 {

    // MARK: - 09 · Sorting & Searching (8 lessons)

    static let sortingAndSearching: [Lesson] = [
        binarySearchLesson,
        binarySearchAnswerLesson,
        simpleSortsLesson,
        mergeSortLesson,
        quickSortLesson,
        quickselectLesson,
        countingRadixLesson,
        stabilityLimitsLesson
    ]

    // SIGNATURE LESSON: Exact match to Algo Lab Binary Search screenshot (including Search space + How far it stretches cards, no Pseudocode)!
    private static var binarySearchLesson: Lesson {
        let shelf = ["4", "9", "15", "21", "28", "34", "42", "51", "60"]

        func spaceCard(looks: Int, low: Int, high: Int, mid: Int?, found: Bool = false, trail: [String]) -> StateCard {
            let items: [SearchSpaceItem] = shelf.enumerated().map { idx, val in
                let st: SearchItemState
                if found && idx == mid { st = .found }
                else if idx == mid { st = .mid }
                else if idx >= low && idx <= high { st = .candidate }
                else { st = .eliminated }
                return SearchSpaceItem(id: idx, label: val, state: st)
            }
            let remaining = max(0, high - low + 1)
            return StateCard(
                title: "Search space",
                badge: looks == 1 ? "1 LOOK" : "\(looks) LOOKS",
                content: .searchSpace(
                    items: items,
                    summaryBold: "\(remaining)",
                    summaryRest: "of 9 still possible",
                    trail: trail
                )
            )
        }

        let stretchCard = StateCard(
            title: "How far it stretches",
            content: .bars(
                subtitle: "The most looks binary search can need:",
                rows: [
                    BarMetricRow(boldPrefix: "9", mutedSuffix: "items", ratio: 0.13, valueLabel: "4"),
                    BarMetricRow(boldPrefix: "1,000", mutedSuffix: "items", ratio: 0.33, valueLabel: "10"),
                    BarMetricRow(boldPrefix: "1 million", mutedSuffix: "items", ratio: 0.67, valueLabel: "20"),
                    BarMetricRow(boldPrefix: "1 billion", mutedSuffix: "items", ratio: 1.0, valueLabel: "30")
                ]
            )
        )

        return Curriculum.makeLesson(
            id: "binary-search", chapterId: "09", index: 1, total: 8,
            title: "Binary Search", subtitle: "A sorted shelf", pseudocode: [],
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A sorted shelf",
                    paragraphs: ["We are looking for **34** on a shelf of 9 sorted numbers. Walking left to right could take 9 looks. Because the shelf is **sorted**, one look in the middle tells us which half to throw away."],
                    cards: [spaceCard(looks: 0, low: 0, high: 8, mid: nil, trail: ["9"]), stretchCard],
                    scene: .arrayTrack(cells: Curriculum.cells(shelf), pointers: [IsoPointer("low", at: 0, above: false, accent: false), IsoPointer("high", at: 8, above: false, accent: false)], windowStart: 0, windowEnd: 8, target: "34", caption: nil)),
                Curriculum.step(2, badge: "COMPARE", title: "Look in the middle",
                    paragraphs: ["The middle of `0..8` is index `4`, which holds **28**.", "Since `28 < 34`, 28 and *everything to its left* are too small."],
                    cards: [spaceCard(looks: 1, low: 0, high: 8, mid: 4, trail: ["9"]), stretchCard],
                    scene: .arrayTrack(cells: Curriculum.cells(shelf, active: [4]), pointers: [IsoPointer("mid", at: 4, above: false, accent: true)], windowStart: 0, windowEnd: 8, target: "34", caption: nil)),
                Curriculum.step(3, badge: "HALVE", title: "Throw away half",
                    paragraphs: ["In a single comparison we eliminated 5 of 9 items! `low` jumps to `5`, narrowing our window to `[34, 42, 51, 60]`."],
                    cards: [spaceCard(looks: 1, low: 5, high: 8, mid: nil, trail: ["9", "4"]), stretchCard],
                    scene: .arrayTrack(cells: Curriculum.cells(shelf, dimmed: [0, 1, 2, 3, 4]), pointers: [IsoPointer("low", at: 5, above: false, accent: true)], windowStart: 5, windowEnd: 8, target: "34", caption: nil)),
                Curriculum.step(4, badge: "COMPARE", title: "Middle again",
                    paragraphs: ["Do exactly the same thing on what is left. The middle of the window is now **42**.", "That is more than 34, so 42 and everything to its right is too big."],
                    callout: StepCallout(label: "NOTICE", text: "That hop was half as long as the first. The next will be half as long again."),
                    cards: [spaceCard(looks: 2, low: 5, high: 8, mid: 6, trail: ["9", "4"]), stretchCard],
                    scene: .arrayTrack(cells: Curriculum.cells(shelf, active: [6], dimmed: [0, 1, 2, 3, 4]), pointers: [IsoPointer("low", at: 5, above: false, accent: false)], windowStart: 5, windowEnd: 8, target: "34", caption: nil)),
                Curriculum.step(5, badge: "HALVE", title: "And the other side",
                    paragraphs: ["`high` pulls back to `5`. Only **1 item** remains in the search window!"],
                    cards: [spaceCard(looks: 2, low: 5, high: 5, mid: nil, trail: ["9", "4", "1"]), stretchCard],
                    scene: .arrayTrack(cells: Curriculum.cells(shelf, dimmed: [0, 1, 2, 3, 4, 6, 7, 8]), pointers: [IsoPointer("low=high", at: 5, above: false, accent: true)], windowStart: 5, windowEnd: 5, target: "34", caption: nil)),
                Curriculum.step(6, badge: "FOUND", title: "Found",
                    paragraphs: ["Look #3 checks index `5`: **34 == 34**! Found in just 3 looks."],
                    cards: [spaceCard(looks: 3, low: 5, high: 5, mid: 5, found: true, trail: ["9", "4", "1"]), stretchCard],
                    scene: .arrayTrack(cells: Curriculum.cells(shelf, active: [5], dimmed: [0, 1, 2, 3, 4, 6, 7, 8]), pointers: [IsoPointer("FOUND!", at: 5, above: true, accent: true)], windowStart: 5, windowEnd: 5, target: "34", caption: nil)),
                Curriculum.step(7, badge: "SCALE", title: "How far O(log n) stretches",
                    paragraphs: ["Each look halves the remaining shelf. Even a **billion** sorted items collapses to 1 in at most **30 looks**!"],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Every 10 doublings multiplies n by ~1,000 while adding only 10 looks."),
                    cards: [spaceCard(looks: 3, low: 5, high: 5, mid: 5, found: true, trail: ["9", "4", "1"]), stretchCard],
                    scene: .arrayTrack(cells: Curriculum.cells(shelf, active: [5], done: [0, 1, 2, 3, 4, 6, 7, 8]), pointers: [], windowStart: 0, windowEnd: 8, target: "34", caption: nil))
            ]
        )
    }

    private static var binarySearchAnswerLesson: Lesson {
        let code = [
            "min_feasible(lo, hi):",
            "    while lo < hi:",
            "        mid ← (lo + hi) / 2",
            "        if feasible(mid): hi ← mid",
            "        else:             lo ← mid + 1",
            "    return lo"
        ]
        return Curriculum.makeLesson(
            id: "binary-search-on-answer", chapterId: "09", index: 2, total: 8,
            title: "Binary Search on the Answer", subtitle: "No array to search", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "No array to search",
                    paragraphs: ["You don’t need a sorted array to run binary search — you only need a **monotonic yes/no test**: `F, F, F, T, T, T`."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Capacity test", rows: [MetricRow(label: "Search range", values: ["1 .. 8"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "F", "F", "F", "T", "T", "T", "T"], indexLabels: ["1", "2", "3", "4", "5", "6", "7", "8"]), pointers: [IsoPointer("lo", at: 0, above: false, accent: false), IsoPointer("hi", at: 7, above: false, accent: false)], windowStart: 0, windowEnd: 7, target: "min T", caption: "Find first feasible answer")),
                Curriculum.step(2, badge: "TEST", title: "Test the midpoint: 4",
                    paragraphs: ["Is speed `4` enough to finish in time? `feasible(4) = false` — so `1, 2, 3, 4` are all impossible too!"],
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Mid = 4", rows: [MetricRow(label: "feasible(4)", values: ["false → lo = 5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "F", "F", "F", "T", "T", "T", "T"], active: [3], dimmed: [0, 1, 2], indexLabels: ["1", "2", "3", "4", "5", "6", "7", "8"]), pointers: [IsoPointer("mid=4 (F)", at: 3, above: true, accent: true)], windowStart: 4, windowEnd: 7, target: "min T", caption: "Discard 1..4")),
                Curriculum.step(3, badge: "TEST", title: "Test midpoint: 6",
                    paragraphs: ["`feasible(6) = true`! That works, so `6` stays in the window (`hi ← 6`) while we look for something even smaller."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Mid = 6", rows: [MetricRow(label: "feasible(6)", values: ["true → hi = 6"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "F", "F", "F", "T", "T", "T", "T"], active: [5], dimmed: [0, 1, 2, 3, 6, 7], indexLabels: ["1", "2", "3", "4", "5", "6", "7", "8"]), pointers: [IsoPointer("mid=6 (T)", at: 5, above: true, accent: true)], windowStart: 4, windowEnd: 5, target: "min T", caption: "Keep 6, check 5")),
                Curriculum.step(4, badge: "FOUND", title: "Pinpoint the exact boundary: 5",
                    paragraphs: ["`feasible(5) = true` pulls `hi ← 5`. Now `lo == hi == 5` — the exact minimum feasible answer!"],
                    lines: [4, 6],
                    cards: [Curriculum.kvCard("Boundary", rows: [MetricRow(label: "Minimum feasible", values: ["5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "F", "F", "F", "T", "T", "T", "T"], active: [4], dimmed: [0, 1, 2, 3, 5, 6, 7], indexLabels: ["1", "2", "3", "4", "5", "6", "7", "8"]), pointers: [IsoPointer("ANSWER 5", at: 4, above: true, accent: true)], windowStart: 4, windowEnd: 4, target: "min T", caption: "First True found in 3 tests")),
                Curriculum.step(5, badge: "PATTERN", title: "Turn optimization into yes/no checks",
                    paragraphs: ["Minimizing shipping capacity, maximizing minimum distance, or partitioning workloads all become trivial once you binary-search the answer!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(check × log range)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 1)),
                Curriculum.step(6, badge: "DONE", title: "Watch the `hi ← mid` invariant",
                    paragraphs: ["When `mid` is feasible, keep `mid` inside `[lo, hi]` (`hi ← mid`) instead of `mid - 1` so you never step past the boundary."],
                    lines: [2, 4, 6],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Invariant", values: ["answer ∈ [lo, hi]"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "F", "F", "F", "T", "T", "T", "T"], active: [4], indexLabels: ["1", "2", "3", "4", "5", "6", "7", "8"]), pointers: [], windowStart: 4, windowEnd: 7, target: nil, caption: "Binary search beyond arrays"))
            ]
        )
    }

    private static var simpleSortsLesson: Lesson {
        let code = [
            "insertion_sort(a):",
            "    for i from 1 to n - 1:",
            "        key ← a[i]",
            "        slide larger items in a[0..i-1] right",
            "        insert key into the gap"
        ]
        return Curriculum.makeLesson(
            id: "simple-sorts", chapterId: "09", index: 3, total: 8,
            title: "Simple Sorts", subtitle: "Put them in order", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Put them in order",
                    paragraphs: ["**Bubble**, **Selection**, and **Insertion** sort all sort an array in-place using two nested loops — simple to understand, `O(n²)` in the worst case."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Unsorted", rows: [MetricRow(label: "Array", values: ["6, 3, 8, 2, 5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["6", "3", "8", "2", "5"], heights: [1.1, 0.6, 1.4, 0.4, 0.9]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Sort into ascending order")),
                Curriculum.step(2, badge: "BUBBLE", title: "Bubble sort swaps adjacent pairs",
                    paragraphs: ["Compare neighbors and swap if out of order. After one pass, the largest bar (`8`) has bubbled all the way to the right."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Bubble sort", rows: [MetricRow(label: "Pass 1 max", values: ["8 → end"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "6", "2", "5", "8"], active: [4], heights: [0.6, 1.1, 0.4, 0.9, 1.4]), pointers: [IsoPointer("bubbled", at: 4, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Largest floats right")),
                Curriculum.step(3, badge: "SELECTION", title: "Selection sort picks the minimum",
                    paragraphs: ["Scan the unsorted suffix for the smallest item (`2`) and swap it once into index `0`."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Selection sort", rows: [MetricRow(label: "Swaps", values: ["At most n"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "3", "8", "6", "5"], active: [0], heights: [0.4, 0.6, 1.4, 1.1, 0.9]), pointers: [IsoPointer("min!", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 0, target: nil, caption: "Lock minimum at front")),
                Curriculum.step(4, badge: "INSERTION", title: "Insertion sort: like sorting playing cards",
                    paragraphs: ["Maintain a sorted prefix on the left. Pick the next card (`3`) and slide `6` right so `3` drops into place."],
                    lines: [2, 3, 4, 5],
                    cards: [Curriculum.kvCard("Insertion sort", rows: [MetricRow(label: "Sorted prefix", values: ["[3, 6]"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "6", "8", "2", "5"], active: [0, 1], heights: [0.6, 1.1, 1.4, 0.4, 0.9]), pointers: [IsoPointer("inserted 3", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 1, target: nil, caption: "Prefix [3, 6] is sorted")),
                Curriculum.step(5, badge: "INSERTION", title: "8 is already in order!",
                    paragraphs: ["`8 > 6` needs zero shifts! Insertion sort skips work whenever items are already near their spot."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Sorted prefix", rows: [MetricRow(label: "Prefix", values: ["[3, 6, 8]"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "6", "8", "2", "5"], active: [2], done: [0, 1], heights: [0.6, 1.1, 1.4, 0.4, 0.9]), pointers: [], windowStart: 0, windowEnd: 2, target: nil, caption: "Zero shifts for 8")),
                Curriculum.step(6, badge: "INSERTION", title: "Slide 2 all the way left",
                    paragraphs: ["`2` shifts past `8, 6, 3` into index 0. Then `5` slides past `8, 6` into index 2."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Sorted prefix", rows: [MetricRow(label: "Prefix", values: ["[2, 3, 6, 8]"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "3", "6", "8", "5"], active: [0], done: [1, 2, 3], heights: [0.4, 0.6, 1.1, 1.4, 0.9]), pointers: [IsoPointer("2 placed", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 3, target: nil, caption: "4 of 5 sorted")),
                Curriculum.step(7, badge: "FAST ON TINY", title: "Why Insertion Sort still lives in standard libraries",
                    paragraphs: ["On tiny arrays (`n ≤ 32`) or nearly-sorted arrays, Insertion Sort runs in **O(n)** and beats Merge Sort and Quick Sort on real hardware!"],
                    callout: StepCallout(label: "NOTICE", text: "TimSort (Python/Swift) and Introsort switch to Insertion Sort for small subarrays."),
                    lines: [2, 4],
                    cards: [Curriculum.kvCard("Best case", rows: [MetricRow(label: "Nearly sorted", values: ["O(n)"], highlighted: true), MetricRow(label: "Worst case", values: ["O(n²)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "3", "5", "6", "8"], done: [0, 1, 2, 3, 4], heights: [0.4, 0.6, 0.9, 1.1, 1.4]), pointers: [], windowStart: 0, windowEnd: 4, target: nil, caption: "Sorted!")),
                Curriculum.step(8, badge: "DONE", title: "Ready for O(n log n)",
                    paragraphs: ["To sort large inputs quickly, we need Divide & Conquer: Merge Sort and Quick Sort."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Simple sorts", rows: [MetricRow(label: "Time", values: ["O(n²)"]), MetricRow(label: "Space", values: ["O(1)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 3))
            ]
        )
    }

    private static var mergeSortLesson: Lesson {
        let code = [
            "merge_sort(a):",
            "    if length(a) ≤ 1: return a",
            "    mid ← length(a) / 2",
            "    L ← merge_sort(a[0..mid])",
            "    R ← merge_sort(a[mid..end])",
            "    return merge(L, R)"
        ]
        return Curriculum.makeLesson(
            id: "merge-sort", chapterId: "09", index: 4, total: 8,
            title: "Merge Sort", subtitle: "Divide and conquer", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "DIVIDE", title: "Divide and conquer",
                    paragraphs: ["Split `[6, 2, 8, 3, 5, 1]` in half repeatedly until every piece has length 1 — already sorted!"],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Split", rows: [MetricRow(label: "Left", values: ["6, 2, 8"]), MetricRow(label: "Right", values: ["3, 5, 1"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "6 2 8 3 5 1", level: 0, slot: 0.5, state: .active), IsoTreeNode("l", label: "6 2 8", level: 1, slot: 0.28), IsoTreeNode("ri", label: "3 5 1", level: 1, slot: 0.72)], edges: [IsoTreeEdge("r", "l", active: true), IsoTreeEdge("r", "ri", active: true)], callout: "Halve the array")),
                Curriculum.step(2, badge: "DIVIDE", title: "Split all the way to singletons",
                    paragraphs: ["Every leaf is a size-1 sorted array. Only `log₂(n)` split levels deep."],
                    lines: [2, 4, 5],
                    cards: [Curriculum.kvCard("Leaves", rows: [MetricRow(label: "Pieces", values: ["[6] [2] [8] [3] [5] [1]"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["6", "2", "8", "3", "5", "1"], active: [0, 1, 2, 3, 4, 5], heights: [1.1, 0.5, 1.4, 0.7, 0.9, 0.3]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "6 trivial sorted runs of size 1")),
                Curriculum.step(3, badge: "MERGE", title: "Zip adjacent runs in order",
                    paragraphs: ["Merge `[6]` & `[2]` → `[2, 6]`, merge with `[8]` → `[2, 6, 8]`. Right side merges into `[1, 3, 5]`."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Sorted halves", rows: [MetricRow(label: "Left", values: ["2, 6, 8"], highlighted: true), MetricRow(label: "Right", values: ["1, 3, 5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "6", "8", "1", "3", "5"], active: [0, 1, 2], done: [3, 4, 5], heights: [0.5, 1.1, 1.4, 0.3, 0.7, 0.9]), pointers: [IsoPointer("L", at: 0, above: true, accent: true), IsoPointer("R", at: 3, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "Two sorted halves ready to zip")),
                Curriculum.step(4, badge: "MERGE", title: "Compare fronts: 1 < 2, then 2 < 3...",
                    paragraphs: ["Always copy the smaller front element into the output buffer: `1, 2, 3, 5, 6, 8` — just **O(n)** work for the whole level!"],
                    lines: [6],
                    cards: [Curriculum.kvCard("Final merge", rows: [MetricRow(label: "Output", values: ["1, 2, 3, 5, 6, 8"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "3", "5", "6", "8"], active: [0, 1, 2, 3], done: [4, 5], heights: [0.3, 0.5, 0.7, 0.9, 1.1, 1.4]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Single O(n) linear zip")),
                Curriculum.step(5, badge: "ANALYSIS", title: "Guaranteed O(n log n) — even in worst case",
                    paragraphs: ["`log n` merge levels × `O(n)` work per level = **O(n log n)** ALWAYS, plus it is **stable** (preserves equal keys’ order)."],
                    lines: [3, 6],
                    cards: [Curriculum.kvCard("Properties", rows: [MetricRow(label: "Time (all cases)", values: ["O(n log n)"], highlighted: true), MetricRow(label: "Stable?", values: ["Yes ✓"]), MetricRow(label: "Extra space", values: ["O(n)"])])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 24], highlightedIndex: 2)),
                Curriculum.step(6, badge: "DONE", title: "Best choice for linked lists & external disk sort",
                    paragraphs: ["Merge sort reads sequentially and merges cleanly without random access — ideal for linked lists and datasets bigger than RAM."],
                    lines: [1, 6],
                    cards: [Curriculum.kvCard("Sorted", rows: [MetricRow(label: "Result", values: ["1, 2, 3, 5, 6, 8"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "3", "5", "6", "8"], done: [0, 1, 2, 3, 4, 5], heights: [0.3, 0.5, 0.7, 0.9, 1.1, 1.4]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Guaranteed O(n log n)"))
            ]
        )
    }

    private static var quickSortLesson: Lesson {
        let code = [
            "quick_sort(a, lo, hi):",
            "    if lo ≥ hi: return",
            "    p ← partition(a, lo, hi)  // < pivot | pivot | > pivot",
            "    quick_sort(a, lo, p - 1)",
            "    quick_sort(a, p + 1, hi)"
        ]
        return Curriculum.makeLesson(
            id: "quick-sort", chapterId: "09", index: 5, total: 8,
            title: "Quick Sort", subtitle: "Pick a pivot", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Pick a pivot",
                    paragraphs: ["Quick Sort does its work **before** recursing: pick a **pivot** (`5`) and rearrange the array in-place so everything `< 5` is on the left and everything `> 5` is on the right."],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Partition", rows: [MetricRow(label: "Pivot", values: ["5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["7", "2", "8", "1", "4", "5"], active: [5], heights: [1.3, 0.5, 1.5, 0.3, 0.8, 1.0]), pointers: [IsoPointer("pivot=5", at: 5, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Choose 5 as pivot")),
                Curriculum.step(2, badge: "PARTITION", title: "Sweep smaller items left",
                    paragraphs: ["Walk left-to-right: `2`, `1`, and `4` are all `< 5`, so swap them into the front zone `[2, 1, 4]`."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Zones", rows: [MetricRow(label: "< 5", values: ["2, 1, 4"], highlighted: true), MetricRow(label: "> 5", values: ["7, 8"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "1", "4", "7", "8", "5"], active: [0, 1, 2], heights: [0.5, 0.3, 0.8, 1.3, 1.5, 1.0]), pointers: [IsoPointer("< 5", at: 1, above: false, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "Partitioned around 5")),
                Curriculum.step(3, badge: "LOCK PIVOT", title: "Drop pivot 5 into its permanent home",
                    paragraphs: ["Swap `5` into index `3` right between the two zones! `5` is now in its **exact final sorted position** and never moves again."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Locked!", rows: [MetricRow(label: "a[3]", values: ["5 (final!)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "1", "4", "5", "8", "7"], active: [3], heights: [0.5, 0.3, 0.8, 1.0, 1.5, 1.3]), pointers: [IsoPointer("FINAL", at: 3, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Left < 5 < Right")),
                Curriculum.step(4, badge: "RECURSE", title: "Sort both sides independently",
                    paragraphs: ["Recurse on `[2, 1, 4]` → `[1, 2, 4]` and on `[8, 7]` → `[7, 8]`. No merge step is needed at the end!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Subproblems", rows: [MetricRow(label: "Left", values: ["1, 2, 4"], highlighted: true), MetricRow(label: "Right", values: ["7, 8"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "4", "5", "7", "8"], active: [0, 1, 2, 4, 5], done: [3], heights: [0.3, 0.5, 0.8, 1.0, 1.3, 1.5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Zero merge step needed")),
                Curriculum.step(5, badge: "PIVOT TRAP", title: "Why random pivots matter",
                    paragraphs: ["Always picking the last element on an already-sorted array creates lopsided `0` vs `n-1` splits — **O(n²)**! Choosing a **random** (or median-of-3) pivot avoids that trap cleanly."],
                    callout: StepCallout(label: "NOTICE", text: "Random pivot makes O(n log n) expected on EVERY input, including already-sorted arrays."),
                    lines: [3],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Average", values: ["O(n log n)"], highlighted: true), MetricRow(label: "Bad pivot worst", values: ["O(n²)"])])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 24], highlightedIndex: 2)),
                Curriculum.step(6, badge: "DONE", title: "In-place & cache blazing fast",
                    paragraphs: ["Zero merge buffer + tight sequential scans make Quick Sort one of the fastest practical sorts ever invented."],
                    lines: [1, 4, 5],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Space", values: ["O(log n) stack"], highlighted: true), MetricRow(label: "In-place?", values: ["Yes ✓"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "4", "5", "7", "8"], done: [0, 1, 2, 3, 4, 5], heights: [0.3, 0.5, 0.8, 1.0, 1.3, 1.5]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Sorted in place"))
            ]
        )
    }

    private static var quickselectLesson: Lesson {
        let code = [
            "quickselect(a, lo, hi, k):",
            "    p ← partition(a, lo, hi)",
            "    if p == k: return a[p]",
            "    if k < p:  return quickselect(a, lo, p - 1, k)",
            "    else:      return quickselect(a, p + 1, hi, k)"
        ]
        return Curriculum.makeLesson(
            id: "quickselect", chapterId: "09", index: 6, total: 8,
            title: "Quickselect", subtitle: "One item, not the whole order", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "One item, not the whole order",
                    paragraphs: ["Want just the **median** (or k-th smallest item, `k = 2`) without paying `O(n log n)` to sort everything? Partition like Quick Sort, then recurse into **only one half**!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Target", rows: [MetricRow(label: "Find index k", values: ["k = 2 (3rd smallest)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["7", "2", "8", "1", "4", "5"], active: [5]), pointers: [IsoPointer("pivot 5", at: 5, above: true, accent: true)], windowStart: 0, windowEnd: 5, target: "k=2", caption: "Partition around 5")),
                Curriculum.step(2, badge: "DISCARD", title: "Pivot lands at p = 3 → discard right half!",
                    paragraphs: ["After partitioning, `5` sits at `p = 3`. Since `k = 2 < 3`, our answer MUST live in `0..2`. Throw away `3..5` completely!"],
                    lines: [2, 4],
                    cards: [Curriculum.kvCard("Compare k vs p", rows: [MetricRow(label: "k = 2 < p = 3", values: ["Go left (0..2)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "1", "4", "5", "8", "7"], active: [0, 1, 2], dimmed: [3, 4, 5]), pointers: [IsoPointer("p=3", at: 3, above: false, accent: false)], windowStart: 0, windowEnd: 2, target: "k=2", caption: "Right half never sorted")),
                Curriculum.step(3, badge: "PARTITION", title: "Partition [2, 1, 4] around pivot 4",
                    paragraphs: ["`4` is larger than both `2` and `1`, so `4` lands right at `p = 2`!"],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Hit!", rows: [MetricRow(label: "p == k == 2", values: ["return 4!"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "1", "4", "5", "8", "7"], active: [2], dimmed: [0, 1, 3, 4, 5]), pointers: [IsoPointer("FOUND = 4", at: 2, above: true, accent: true)], windowStart: 2, windowEnd: 2, target: "k=2", caption: "a[2] = 4 — notice [2,1] stayed unsorted!")),
                Curriculum.step(4, badge: "MATH", title: "Why average time is O(n)!",
                    paragraphs: ["Each round halves the remaining work: `n + n/2 + n/4 + n/8 + ... = 2n = O(n)`! Recursing into 1 side instead of 2 eliminates the `log n` factor."],
                    callout: StepCallout(label: "NOTICE", text: "2 subproblems → O(n log n) (Quick Sort). 1 subproblem → O(n) (Quickselect)."),
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Work sum", rows: [MetricRow(label: "n + n/2 + n/4 + ...", values: ["= 2n = O(n)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 2)),
                Curriculum.step(5, badge: "ORDER", title: "Bonus: top-k in O(n)",
                    paragraphs: ["Everything left of `p` is guaranteed `≤ a[p]`, giving you all `k` smallest elements (unsorted) in linear time!"],
                    lines: [3],
                    cards: [Curriculum.kvCard("Bonus", rows: [MetricRow(label: "Indices 0..2", values: ["{1, 2, 4}"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "1", "4", "5", "8", "7"], dimmed: [3, 4, 5], done: [0, 1, 2]), pointers: [], windowStart: 0, windowEnd: 2, target: nil, caption: "3 smallest found in O(n)")),
                Curriculum.step(6, badge: "DONE", title: "Linear-time order statistics",
                    paragraphs: ["Use a random pivot to guarantee O(n) expected time on any input."],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Average time", values: ["O(n)"], highlighted: true), MetricRow(label: "Extra space", values: ["O(1)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "1", "4", "5", "8", "7"], active: [2], dimmed: [0, 1, 3, 4, 5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Answer: 4"))
            ]
        )
    }

    private static var countingRadixLesson: Lesson {
        let code = [
            "counting_sort(a, max_val):",
            "    count ← zeros(max_val + 1)",
            "    for x in a: count[x] += 1",
            "    write each value v count[v] times",
            "// Radix Sort: run stable counting sort digit by digit"
        ]
        return Curriculum.makeLesson(
            id: "counting-radix-sort", chapterId: "09", index: 7, total: 8,
            title: "Counting & Radix Sort", subtitle: "Sorting without comparing", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Sorting without comparing",
                    paragraphs: ["Comparison sorts cannot beat `O(n log n)`. But if values are small integers (`0..5`), we don’t have to compare pairs at all — just **count** how many of each appear!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Input", rows: [MetricRow(label: "Values in 0..4", values: ["3, 1, 3, 0, 2, 1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "3", "0", "2", "1"]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Small integer keys")),
                Curriculum.step(2, badge: "TALLY", title: "Tally frequencies into buckets",
                    paragraphs: ["One pass increments `count[x]`: one `0`, two `1`s, one `2`, two `3`s, zero `4`s."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Counts", rows: [MetricRow(label: "0 / 1 / 2 / 3 / 4", values: ["1, 2, 1, 2, 0"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "1", "2", "0"], active: [0, 1, 2, 3], heights: [0.6, 1.1, 0.6, 1.1, 0.2]), pointers: [IsoPointer("two 1s", at: 1, above: true, accent: true), IsoPointer("two 3s", at: 3, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Bucket tallies for keys 0..4")),
                Curriculum.step(3, badge: "EMIT", title: "Read the buckets left-to-right",
                    paragraphs: ["Emit one `0`, two `1`s, one `2`, two `3`s → `[0, 1, 1, 2, 3, 3]`. Not a single `<` comparison occurred!"],
                    lines: [4],
                    cards: [Curriculum.kvCard("Sorted", rows: [MetricRow(label: "Output", values: ["0, 1, 1, 2, 3, 3"], highlighted: true), MetricRow(label: "Time", values: ["O(n + k)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "2", "3", "3"], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Sorted in O(n + k)")),
                Curriculum.step(4, badge: "LIMIT", title: "What if numbers are up to 1,000,000?",
                    paragraphs: ["A million-slot count array wastes memory. **Radix Sort** fixes this by sorting **one digit at a time** using just 10 buckets (`0..9`)!"],
                    lines: [5],
                    cards: [Curriculum.kvCard("Radix input", rows: [MetricRow(label: "Numbers", values: ["42, 15, 22, 11"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["42", "15", "22", "11"]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Sort by ones digit first")),
                Curriculum.step(5, badge: "ONES", title: "Pass 1: sort by ones digit",
                    paragraphs: ["Group by the last digit (`1, 2, 2, 5`): `[11, 42, 22, 15]`. Notice `42` stays ahead of `22` because counting sort is **stable**."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Ones pass", rows: [MetricRow(label: "Order", values: ["11, 42, 22, 15"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["11", "42", "22", "15"], active: [1, 2]), pointers: [IsoPointer("both end in 2", at: 1, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Sorted by ones digit")),
                Curriculum.step(6, badge: "TENS", title: "Pass 2: sort by tens digit",
                    paragraphs: ["Now stably sort by tens digit (`1, 1, 2, 4`): `11` stays before `15` because the ones pass already ordered them → `[11, 15, 22, 42]`!"],
                    callout: StepCallout(label: "NOTICE", text: "Stability on the tens pass preserves the tie-breaking work done by the ones pass!"),
                    lines: [5],
                    cards: [Curriculum.kvCard("Tens pass", rows: [MetricRow(label: "Sorted", values: ["11, 15, 22, 42"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["11", "15", "22", "42"], done: [0, 1, 2, 3]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "Completely sorted!")),
                Curriculum.step(7, badge: "COMPLEXITY", title: "O(d · n) linear time",
                    paragraphs: ["For fixed-width 32-bit integers (`d = 4` base-256 passes), Radix Sort runs in strictly **O(n)** time!"],
                    lines: [5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Radix Sort", values: ["O(d · (n + b))"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 2)),
                Curriculum.step(8, badge: "DONE", title: "Breaking the n log n barrier",
                    paragraphs: ["Exploiting the **structure of keys** (digits or small ranges) lets you bypass comparison lower bounds completely."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Best for", rows: [MetricRow(label: "Integers / fixed strings", values: ["Counting / Radix"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["11", "15", "22", "42"], active: [0, 1, 2, 3]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "Zero element comparisons"))
            ]
        )
    }

    private static var stabilityLimitsLesson: Lesson {
        let code = [
            "// n items have n! possible permutations",
            "// Each comparison halves the remaining outcomes:",
            "// 2^k ≥ n!  ⟹  k ≥ log₂(n!) = Ω(n log n)"
        ]
        return Curriculum.makeLesson(
            id: "stability-and-limits", chapterId: "09", index: 8, total: 8,
            title: "Stability & the Sorting Limit", subtitle: "When two keys are equal", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "When two keys are equal",
                    paragraphs: ["Suppose you sort emails by **Sender**, then re-sort by **Date**. A **stable** sort keeps equal-date emails in their original sender order."],
                    lines: [],
                    cards: [Curriculum.kvCard("Equal keys", rows: [MetricRow(label: "Input", values: ["2a, 1, 2b"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2a", "1", "2b"], active: [0, 2]), pointers: [IsoPointer("first 2", at: 0, above: true, accent: true), IsoPointer("second 2", at: 2, above: true, accent: false)], windowStart: nil, windowEnd: nil, target: nil, caption: "2a appears before 2b")),
                Curriculum.step(2, badge: "STABLE", title: "Stable sort preserves relative order",
                    paragraphs: ["Merge Sort, Insertion Sort, and TimSort output `[1, 2a, 2b]` — never swapping equal keys past each other."],
                    lines: [],
                    cards: [Curriculum.kvCard("Stable", rows: [MetricRow(label: "Output", values: ["1, 2a, 2b ✓"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2a", "2b"], active: [1, 2], done: [0]), pointers: [IsoPointer("preserved", at: 1, above: true, accent: true)], windowStart: 1, windowEnd: 2, target: nil, caption: "2a stays before 2b")),
                Curriculum.step(3, badge: "UNSTABLE", title: "Long-distance swaps break stability",
                    paragraphs: ["Quick Sort and Heap Sort jump elements across the array, which can flip `2b` ahead of `2a`."],
                    lines: [],
                    cards: [Curriculum.kvCard("Unstable", rows: [MetricRow(label: "Output", values: ["1, 2b, 2a"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2b", "2a"], active: [1, 2]), pointers: [IsoPointer("flipped!", at: 1, above: true, accent: true)], windowStart: 1, windowEnd: 2, target: nil, caption: "Equal items swapped")),
                Curriculum.step(4, badge: "LIMIT", title: "Can ANY comparison sort beat O(n log n)?",
                    paragraphs: ["There are `n!` possible orderings of *n* distinct items. A comparison (`a < b?`) has only **2 outcomes** (yes/no), forming a binary decision tree."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Decision tree", rows: [MetricRow(label: "Leaves needed", values: ["n!"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("q1", label: "a<b?", level: 0, slot: 0.5, state: .active), IsoTreeNode("q2", label: "b<c?", level: 1, slot: 0.28), IsoTreeNode("q3", label: "a<c?", level: 1, slot: 0.72), IsoTreeNode("l1", label: "abc", level: 2, slot: 0.14), IsoTreeNode("l2", label: "acb", level: 2, slot: 0.36), IsoTreeNode("l3", label: "bac", level: 2, slot: 0.64), IsoTreeNode("l4", label: "cba", level: 2, slot: 0.86)], edges: [IsoTreeEdge("q1", "q2", active: true), IsoTreeEdge("q1", "q3"), IsoTreeEdge("q2", "l1"), IsoTreeEdge("q2", "l2"), IsoTreeEdge("q3", "l3"), IsoTreeEdge("q3", "l4")], callout: "Every permutation needs its own leaf")),
                Curriculum.step(5, badge: "PROOF", title: "The information-theoretic wall",
                    paragraphs: ["A binary tree with `n!` leaves MUST have height at least `log₂(n!)`. By Stirling’s formula, `log₂(n!) ≈ n log₂(n)` — an unbreakable speed limit for comparison sorts!"],
                    callout: StepCallout(label: "READ IT AS", text: "No comparison-based sort can ever guarantee fewer than Ω(n log n) comparisons."),
                    lines: [3],
                    cards: [Curriculum.kvCard("Lower bound", rows: [MetricRow(label: "Minimum height", values: ["Ω(n log n)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 24], highlightedIndex: 2)),
                Curriculum.step(6, badge: "TIMSORT", title: "How real languages sort today",
                    paragraphs: ["Swift, Python, and Java use **TimSort** (hybrid Merge + Insertion sort): O(n log n) worst case, O(n) on nearly sorted runs, and 100% stable!"],
                    lines: [3],
                    cards: [Curriculum.kvCard("Real world", rows: [MetricRow(label: "Swift / Python / Java", values: ["TimSort (stable)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2a", "2b", "3", "4"], done: [0, 1, 2, 3, 4]), pointers: [], windowStart: 0, windowEnd: 4, target: nil, caption: "Fast, adaptive, and stable")),
                Curriculum.step(7, badge: "DONE", title: "Choosing the right sort",
                    paragraphs: ["General data → TimSort/Merge/Quick. Tiny/nearly sorted → Insertion. Small ints → Counting/Radix. Tight RAM → Heap Sort."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Cheat sheet", rows: [MetricRow(label: "Comparison limit", values: ["Ω(n log n)"]), MetricRow(label: "Integer keys", values: ["O(n) Radix"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2a", "2b", "3", "4"], active: [0, 1, 2, 3, 4]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Sorting mastered"))
            ]
        )
    }

    // MARK: - 10 · Greedy Algorithms (3 lessons)

    static let greedy: [Lesson] = [
        intervalSchedulingLesson,
        huffmanCodingLesson,
        whenGreedyFailsLesson
    ]

    private static var intervalSchedulingLesson: Lesson {
        let code = [
            "schedule(requests):",
            "    sort requests by END time",
            "    last_end ← -∞",
            "    for [s, e] in requests:",
            "        if s ≥ last_end:",
            "            pick [s, e]; last_end ← e"
        ]
        return Curriculum.makeLesson(
            id: "interval-scheduling", chapterId: "10", index: 1, total: 3,
            title: "Interval Scheduling", subtitle: "One room, five requests", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "One room, five requests",
                    paragraphs: ["Fit the **maximum number of non-overlapping meetings** into one room. Which greedy rule always wins?"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Requests", rows: [MetricRow(label: "Count", values: ["5 meetings"]), MetricRow(label: "Picked", values: ["0"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "A 1–4", start: 1, end: 4, lane: 0, state: .normal), IsoIntervalBar(label: "B 2–7", start: 2, end: 7, lane: 1, state: .normal), IsoIntervalBar(label: "C 4–6", start: 4, end: 6, lane: 2, state: .normal), IsoIntervalBar(label: "D 5–9", start: 5, end: 9, lane: 3, state: .normal), IsoIntervalBar(label: "E 7–10", start: 7, end: 10, lane: 1, state: .normal)], maxTick: 11, sweepX: nil)),
                Curriculum.step(2, badge: "RULE", title: "Sort by earliest FINISH time",
                    paragraphs: ["Picking the meeting that **finishes earliest** frees the room as soon as possible, leaving maximum time for everything else!"],
                    callout: StepCallout(label: "NOTICE", text: "Earliest start or shortest duration can fail! Earliest FINISH time is provably optimal."),
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Greedy choice", rows: [MetricRow(label: "First finish", values: ["A (ends at 4)"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "A 1–4", start: 1, end: 4, lane: 0, state: .active), IsoIntervalBar(label: "C 4–6", start: 4, end: 6, lane: 1, state: .normal), IsoIntervalBar(label: "B 2–7", start: 2, end: 7, lane: 2, state: .normal), IsoIntervalBar(label: "D 5–9", start: 5, end: 9, lane: 3, state: .normal), IsoIntervalBar(label: "E 7–10", start: 7, end: 10, lane: 1, state: .normal)], maxTick: 11, sweepX: 4)),
                Curriculum.step(3, badge: "PICK", title: "Pick A (1–4), then C (4–6)",
                    paragraphs: ["`C` starts at `4 ≥ 4` — compatible! Pick `C` and move `last_end ← 6`."],
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("Schedule", rows: [MetricRow(label: "Picked", values: ["A, C"], highlighted: true), MetricRow(label: "last_end", values: ["6"])])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "A 1–4", start: 1, end: 4, lane: 0, state: .done), IsoIntervalBar(label: "C 4–6", start: 4, end: 6, lane: 1, state: .active), IsoIntervalBar(label: "B 2–7", start: 2, end: 7, lane: 2, state: .dimmed), IsoIntervalBar(label: "D 5–9", start: 5, end: 9, lane: 3, state: .normal), IsoIntervalBar(label: "E 7–10", start: 7, end: 10, lane: 1, state: .normal)], maxTick: 11, sweepX: 6)),
                Curriculum.step(4, badge: "SKIP", title: "Skip B and D (overlap)",
                    paragraphs: ["`B (2–7)` and `D (5–9)` both start before `6`, so skip them immediately."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Skipped", rows: [MetricRow(label: "Conflicts", values: ["B, D"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "A 1–4", start: 1, end: 4, lane: 0, state: .done), IsoIntervalBar(label: "C 4–6", start: 4, end: 6, lane: 1, state: .done), IsoIntervalBar(label: "B 2–7", start: 2, end: 7, lane: 2, state: .dimmed), IsoIntervalBar(label: "D 5–9", start: 5, end: 9, lane: 3, state: .dimmed), IsoIntervalBar(label: "E 7–10", start: 7, end: 10, lane: 1, state: .active)], maxTick: 11, sweepX: 7)),
                Curriculum.step(5, badge: "PICK", title: "Pick E (7–10) → 3 meetings!",
                    paragraphs: ["`E` starts at `7 ≥ 6` — compatible! Final optimal count: **3 meetings** (`A, C, E`)."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Optimal", rows: [MetricRow(label: "Picked", values: ["A, C, E (3)"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "A 1–4", start: 1, end: 4, lane: 0, state: .active), IsoIntervalBar(label: "C 4–6", start: 4, end: 6, lane: 0, state: .active), IsoIntervalBar(label: "E 7–10", start: 7, end: 10, lane: 0, state: .active)], maxTick: 11, sweepX: nil)),
                Curriculum.step(6, badge: "DONE", title: "O(n log n) greedy perfection",
                    paragraphs: ["An **exchange argument** proves swapping any optimal schedule’s first meeting for the earliest finisher never loses room — locking in optimality."],
                    lines: [2, 6],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n log n)"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "A", start: 1, end: 4, lane: 0, state: .done), IsoIntervalBar(label: "C", start: 4, end: 6, lane: 0, state: .done), IsoIntervalBar(label: "E", start: 7, end: 10, lane: 0, state: .done)], maxTick: 11, sweepX: nil))
            ]
        )
    }

    private static var huffmanCodingLesson: Lesson {
        let code = [
            "huffman(freqs):",
            "    put every symbol in a min-heap",
            "    while heap.size > 1:",
            "        a ← heap.pop_min(), b ← heap.pop_min()",
            "        heap.push(Node(a.freq + b.freq, left=a, right=b))",
            "    // left edge = 0, right edge = 1"
        ]
        return Curriculum.makeLesson(
            id: "huffman-coding", chapterId: "10", index: 2, total: 3,
            title: "Huffman Coding", subtitle: "Short codes for common letters", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Short codes for common letters",
                    paragraphs: ["Giving every letter 8 bits wastes space when `'E'` appears 50% of the time and `'Z'` appears 2%. Give common letters **short bit codes** and rare letters **longer codes**!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Frequencies", rows: [MetricRow(label: "A / B / C / D", values: ["45, 25, 18, 12"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A:45", "B:25", "C:18", "D:12"], active: [2, 3]), pointers: [IsoPointer("2 rarest", at: 2, above: true, accent: true)], windowStart: 2, windowEnd: 3, target: nil, caption: "Start with the two rarest symbols")),
                Curriculum.step(2, badge: "MERGE", title: "Merge the two rarest symbols",
                    paragraphs: ["Pop the two smallest frequencies (`D:12` and `C:18`) and combine them into a parent node of weight `30`."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Step 1", rows: [MetricRow(label: "Merged", values: ["D(12) + C(18) = 30"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("30", level: 0, slot: 0.5, state: .active), IsoTreeNode("D", label: "D:12", level: 1, slot: 0.30), IsoTreeNode("C", label: "C:18", level: 1, slot: 0.70)], edges: [IsoTreeEdge("30", "D", active: true, label: "0"), IsoTreeEdge("30", "C", active: true, label: "1")], callout: "Rarest letters sit deepest")),
                Curriculum.step(3, badge: "MERGE", title: "Merge next two smallest: B(25) + 30",
                    paragraphs: ["Pop `B(25)` and `(30)` → combined node `55`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Step 2", rows: [MetricRow(label: "Merged", values: ["B(25) + 30 = 55"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("55", level: 0, slot: 0.5, state: .active), IsoTreeNode("B", label: "B:25", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72), IsoTreeNode("D", label: "D:12", level: 2, slot: 0.58), IsoTreeNode("C", label: "C:18", level: 2, slot: 0.86)], edges: [IsoTreeEdge("55", "B", active: true, label: "0"), IsoTreeEdge("55", "30", active: true, label: "1"), IsoTreeEdge("30", "D", label: "0"), IsoTreeEdge("30", "C", label: "1")], callout: "Tree grows bottom-up")),
                Curriculum.step(4, badge: "FINAL TREE", title: "Merge A(45) + 55 = 100",
                    paragraphs: ["Final merge attaches `A(45)` right beneath the root — giving `A` a tiny 1-bit code `0`!"],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Bit codes", rows: [MetricRow(label: "A (45%)", values: ["0 (1 bit)"], highlighted: true), MetricRow(label: "B (25%)", values: ["10 (2 bits)"]), MetricRow(label: "D / C", values: ["110 / 111 (3 bits)"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("100", level: 0, slot: 0.5, state: .active), IsoTreeNode("A", label: "A:45", level: 1, slot: 0.24, badge: "0", state: .active), IsoTreeNode("55", level: 1, slot: 0.72), IsoTreeNode("B", label: "B:25", level: 2, slot: 0.52, badge: "10"), IsoTreeNode("30", level: 2, slot: 0.84), IsoTreeNode("D", label: "D", level: 3, slot: 0.74, badge: "110"), IsoTreeNode("C", label: "C", level: 3, slot: 0.94, badge: "111")], edges: [IsoTreeEdge("100", "A", active: true, label: "0"), IsoTreeEdge("100", "55", label: "1"), IsoTreeEdge("55", "B", label: "0"), IsoTreeEdge("55", "30", label: "1"), IsoTreeEdge("30", "D", label: "0"), IsoTreeEdge("30", "C", label: "1")], callout: "Common letters get shortest paths")),
                Curriculum.step(5, badge: "PREFIX-FREE", title: "No separator needed between codes",
                    paragraphs: ["Because every symbol is a **leaf**, no code is a prefix of another! You can decode `010110` unambiguously in one left-to-right walk: `A, B, D`."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Savings", rows: [MetricRow(label: "Fixed-width", values: ["2.00 bits/char"]), MetricRow(label: "Huffman", values: ["1.85 bits/char"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "A B D", bits: [0, 1, 0, 1, 1, 0], highlightMask: [true, false, false, false, false, false])], opLabel: "0 | 10 | 110", resultLabel: "Unambiguously prefix-free")),
                Curriculum.step(6, badge: "DONE", title: "Inside ZIP, PNG, JPEG & MP3",
                    paragraphs: ["Huffman coding runs in **O(n log n)** and produces the provably optimal prefix-free compression code."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Build time", values: ["O(n log n)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("100", level: 0, slot: 0.5, state: .done), IsoTreeNode("A", label: "A", level: 1, slot: 0.25, badge: "0", state: .done), IsoTreeNode("55", level: 1, slot: 0.72, state: .done), IsoTreeNode("B", label: "B", level: 2, slot: 0.54, badge: "10", state: .done), IsoTreeNode("30", level: 2, slot: 0.86, state: .done)], edges: [IsoTreeEdge("100", "A", active: true), IsoTreeEdge("100", "55", active: true), IsoTreeEdge("55", "B", active: true), IsoTreeEdge("55", "30", active: true)], callout: "Optimal prefix coding"))
            ]
        )
    }

    private static var whenGreedyFailsLesson: Lesson {
        let code = [
            "// Greedy coin change on {1, 3, 4} for target 6:",
            "greedy(6)  → 4 + 1 + 1  (3 coins ✗)",
            "optimal(6) → 3 + 3      (2 coins ✓)"
        ]
        return Curriculum.makeLesson(
            id: "when-greedy-fails", chapterId: "10", index: 3, total: 3,
            title: "When Greedy Fails", subtitle: "Take the best on offer", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Take the best on offer",
                    paragraphs: ["Greedy algorithms are fast and seductive — grab whatever looks best **right now** and never look back. But does local best always give global best?"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Make 6¢", rows: [MetricRow(label: "Coins", values: ["1¢, 3¢, 4¢"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1¢", "3¢", "4¢"], active: [2]), pointers: [IsoPointer("tempting!", at: 2, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: "6¢", caption: "Which coins make 6¢ fewest?")),
                Curriculum.step(2, badge: "TRAP", title: "Greedy grabs the biggest coin: 4¢",
                    paragraphs: ["Greedy immediately takes `4¢`, leaving `2¢`. With only `1¢` left small enough, it has to take `1¢ + 1¢` → **3 coins**!"],
                    lines: [2],
                    cards: [Curriculum.kvCard("Greedy result", rows: [MetricRow(label: "Coins", values: ["4 + 1 + 1 = 3 coins"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4¢", "1¢", "1¢"], active: [0, 1, 2]), pointers: [IsoPointer("3 coins ✗", at: 1, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: "6¢", caption: "Greedy is stuck with 3 coins")),
                Curriculum.step(3, badge: "OPTIMAL", title: "Two 3¢ coins beat it!",
                    paragraphs: ["Skipping `4¢` and taking `3¢ + 3¢` hits `6¢` in just **2 coins**! One shortsighted grab locked out the better combination."],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Never trust a greedy idea without a counterexample check or proof. If a choice narrows future options unpredictably, reach for DP."),
                    lines: [3],
                    cards: [Curriculum.kvCard("Optimal result", rows: [MetricRow(label: "Coins", values: ["3 + 3 = 2 coins ✓"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3¢", "3¢"], active: [0, 1]), pointers: [IsoPointer("2 coins ✓", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 1, target: "6¢", caption: "True optimum: 2 coins")),
                Curriculum.step(4, badge: "KNAPSACK", title: "Same trap in 0/1 Knapsack",
                    paragraphs: ["In a 5 kg bag, grabbing one shiny 4 kg item (worth 5) blocks taking two items (2 kg + 3 kg = worth 7)!"],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Knapsack trap", rows: [MetricRow(label: "Greedy", values: ["4 kg → worth 5"]), MetricRow(label: "Optimal", values: ["2+3 kg → worth 7 ✓"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "4kg (val 5)", start: 0, end: 4, lane: 0, state: .warning), IsoIntervalBar(label: "2kg (val 3)", start: 0, end: 2, lane: 1, state: .active), IsoIntervalBar(label: "3kg (val 4)", start: 2, end: 5, lane: 1, state: .active)], maxTick: 5, sweepX: nil)),
                Curriculum.step(5, badge: "TEST", title: "How to spot when greedy works",
                    paragraphs: ["Greedy works only when the problem has the **greedy-choice property**: committing to the locally best pick never closes off an optimal completion."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Checklist", rows: [MetricRow(label: "Greedy works", values: ["MST, Dijkstra+, Intervals, Huffman"]), MetricRow(label: "Needs DP / Search", values: ["Coins, Knapsack, TSP"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3¢", "3¢"], done: [0, 1]), pointers: [], windowStart: 0, windowEnd: 1, target: nil, caption: "Test small counterexamples first!")),
                Curriculum.step(6, badge: "NEXT", title: "When greedy fails, explore systematically",
                    paragraphs: ["Next up: **Backtracking** (exploring choices with undo) and **Dynamic Programming** (remembering overlapping subproblems)."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Next chapters", rows: [MetricRow(label: "Ch 11", values: ["Backtracking"]), MetricRow(label: "Ch 12", values: ["Dynamic Programming"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1¢", "3¢", "4¢"], active: [1]), pointers: [], windowStart: nil, windowEnd: nil, target: "6¢", caption: "Try all choices smartly"))
            ]
        )
    }

    // MARK: - 11 · Backtracking (4 lessons)

    static let backtracking: [Lesson] = [
        subsetsLesson,
        permutationsLesson,
        nQueensLesson,
        mazeLesson
    ]

    private static var subsetsLesson: Lesson {
        let code = [
            "subsets(i, chosen):",
            "    if i == n: output chosen; return",
            "    subsets(i + 1, chosen + [a[i]])  // include",
            "    subsets(i + 1, chosen)           // exclude"
        ]
        return Curriculum.makeLesson(
            id: "subsets", chapterId: "11", index: 1, total: 4,
            title: "Subsets", subtitle: "Every possible choice", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Every possible choice",
                    paragraphs: ["For `[A, B, C]`, each item gives a simple yes/no fork: **take it** or **skip it**. Those forks form a binary decision tree of `2ⁿ` leaves."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Power set", rows: [MetricRow(label: "n = 3 items", values: ["2³ = 8 subsets"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "∅", level: 0, slot: 0.5, state: .active), IsoTreeNode("a", label: "A", level: 1, slot: 0.28), IsoTreeNode("noa", label: "∅", level: 1, slot: 0.72)], edges: [IsoTreeEdge("r", "a", active: true, label: "+A"), IsoTreeEdge("r", "noa", label: "-A")], callout: "Branch on A: take or skip")),
                Curriculum.step(2, badge: "BRANCH", title: "Branch on B, then C",
                    paragraphs: ["Every extra item doubles the number of partial choices: 1 → 2 → 4 → 8 leaves."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Level 2", rows: [MetricRow(label: "Partial sets", values: ["AB, A, B, ∅"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "∅", level: 0, slot: 0.5), IsoTreeNode("a", label: "A", level: 1, slot: 0.28, state: .done), IsoTreeNode("na", label: "∅", level: 1, slot: 0.72), IsoTreeNode("ab", label: "AB", level: 2, slot: 0.14, state: .active), IsoTreeNode("ao", label: "A", level: 2, slot: 0.40, state: .active), IsoTreeNode("b", label: "B", level: 2, slot: 0.60), IsoTreeNode("e", label: "∅", level: 2, slot: 0.86)], edges: [IsoTreeEdge("r", "a", active: true), IsoTreeEdge("r", "na"), IsoTreeEdge("a", "ab", active: true), IsoTreeEdge("a", "ao", active: true), IsoTreeEdge("na", "b"), IsoTreeEdge("na", "e")], callout: "Doubles at every level")),
                Curriculum.step(3, badge: "UNDO", title: "Choose, explore, undo",
                    paragraphs: ["Instead of copying the array at every branch, push `a[i]`, recurse, and **pop** `a[i]` back off on return — that undo is **backtracking**!"],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Backtrack", rows: [MetricRow(label: "Push → Recurse → Pop", values: ["O(n) stack"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("A"), IsoBlockItem("B"), IsoBlockItem("C", state: .active)], floatingItem: nil, topLabel: "POP TO UNDO", bottomLabel: "CHOSEN")),
                Curriculum.step(4, badge: "LEAVES", title: "All 8 subsets collected at the leaves",
                    paragraphs: ["When `i == n`, record the current subset: `∅, C, B, BC, A, AC, AB, ABC`."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Collected", rows: [MetricRow(label: "Total", values: ["8 subsets"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["∅", "C", "B", "BC", "A", "AC", "AB", "ABC"], done: [0, 1, 2, 3, 4, 5, 6, 7]), pointers: [], windowStart: 0, windowEnd: 7, target: nil, caption: "All 2³ = 8 subsets")),
                Curriculum.step(5, badge: "DONE", title: "Exponential O(n · 2ⁿ) — prune early when you can",
                    paragraphs: ["Generating all subsets grows exponentially, so practical backtracking adds **pruning** checks to cut dead branches early."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n · 2ⁿ)"], highlighted: true)])],
                    scene: .bigOStacks(n: 6, counts: [1, 3, 6, 64], highlightedIndex: 3))
            ]
        )
    }

    private static var permutationsLesson: Lesson {
        let code = [
            "permute(path, used):",
            "    if length(path) == n: output path; return",
            "    for x in items:",
            "        if x not in used:",
            "            path.push(x); used.add(x)",
            "            permute(path, used)",
            "            path.pop(); used.remove(x)"
        ]
        return Curriculum.makeLesson(
            id: "permutations", chapterId: "11", index: 2, total: 4,
            title: "Permutations", subtitle: "Every possible order", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Every possible order",
                    paragraphs: ["How many ways can you arrange `[A, B, C]`? 3 choices for slot 1, 2 left for slot 2, 1 left for slot 3 → `3! = 6` orders."],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Choices", rows: [MetricRow(label: "Slot 1", values: ["A, B, or C (3)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "[]", level: 0, slot: 0.5, state: .active), IsoTreeNode("a", label: "A", level: 1, slot: 0.20), IsoTreeNode("b", label: "B", level: 1, slot: 0.50), IsoTreeNode("c", label: "C", level: 1, slot: 0.80)], edges: [IsoTreeEdge("r", "a", active: true), IsoTreeEdge("r", "b"), IsoTreeEdge("r", "c")], callout: "3 choices for the first slot")),
                Curriculum.step(2, badge: "PICK", title: "Pick A, then try remaining {B, C}",
                    paragraphs: ["Mark `A` as used. Now slot 2 only branches over `{B, C}`."],
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("State", rows: [MetricRow(label: "path", values: ["[A, B]"], highlighted: true), MetricRow(label: "remaining", values: ["{C}"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "[]", level: 0, slot: 0.5), IsoTreeNode("a", label: "A", level: 1, slot: 0.28, state: .done), IsoTreeNode("ab", label: "AB", level: 2, slot: 0.16, state: .active), IsoTreeNode("ac", label: "AC", level: 2, slot: 0.42), IsoTreeNode("b", label: "B", level: 1, slot: 0.72, state: .dimmed)], edges: [IsoTreeEdge("r", "a", active: true), IsoTreeEdge("a", "ab", active: true), IsoTreeEdge("a", "ac"), IsoTreeEdge("r", "b")], callout: "Remaining choices shrink by 1")),
                Curriculum.step(3, badge: "EMIT", title: "Reach length 3 → output [A, B, C]",
                    paragraphs: ["Only `C` is left → `[A, B, C]` is complete! Record it."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Found #1", rows: [MetricRow(label: "Output", values: ["A B C"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C"], active: [0, 1, 2]), pointers: [IsoPointer("#1", at: 1, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "First permutation complete")),
                Curriculum.step(4, badge: "UNDO", title: "Unwind & unmark to try [A, C, B]",
                    paragraphs: ["Pop `C`, pop `B` (unmarking both), then pick `C` in slot 2 and `B` in slot 3 → `[A, C, B]`!"],
                    lines: [7],
                    cards: [Curriculum.kvCard("Found #2", rows: [MetricRow(label: "Output", values: ["A C B"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "C", "B"], active: [1, 2], done: [0]), pointers: [IsoPointer("swapped", at: 1, above: true, accent: true)], windowStart: 1, windowEnd: 2, target: nil, caption: "Backtracked to try C before B")),
                Curriculum.step(5, badge: "ALL", title: "Repeat with B first, then C first",
                    paragraphs: ["Backtrack all the way to the root to explore `B` first (`BAC, BCA`) and `C` first (`CAB, CBA`)."],
                    lines: [3, 6],
                    cards: [Curriculum.kvCard("All 6 orders", rows: [MetricRow(label: "Total", values: ["3! = 6"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["ABC", "ACB", "BAC", "BCA", "CAB", "CBA"], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "All 3! = 6 permutations")),
                Curriculum.step(6, badge: "GROWTH", title: "Factorial growth explodes fast",
                    paragraphs: ["`5! = 120`, `10! = 3,628,800`, `20! > 2 quintillion`! Pure permutation search only works for tiny `n` (`n ≤ 11`) unless heavily pruned."],
                    callout: StepCallout(label: "NOTICE", text: "n! grows even faster than 2ⁿ."),
                    lines: [2],
                    cards: [Curriculum.kvCard("n! scale", rows: [MetricRow(label: "n = 3 / 5 / 10", values: ["6 / 120 / 3.6M"], highlighted: true)])],
                    scene: .bigOStacks(n: 4, counts: [1, 2, 4, 24], highlightedIndex: 3)),
                Curriculum.step(7, badge: "DONE", title: "Template for constraint search",
                    paragraphs: ["That exact 3-step loop (`choose → recurse → unchoose`) solves Sudoku, N-Queens, and puzzle solvers."],
                    lines: [5, 6, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n · n!)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["ABC", "ACB", "BAC", "BCA", "CAB", "CBA"], active: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Choose → Explore → Undo"))
            ]
        )
    }

    // SIGNATURE LESSON: Exact match to Algo Lab N-Queens screenshot!
    private static var nQueensLesson: Lesson {
        let code = [
            "place(row):",
            "    if row is past the last: a solution",
            "    for each column in this row:",
            "        if no queen attacks that square:",
            "            put a queen there",
            "            place(row + 1)",
            "            take it off again        // backtrack"
        ]
        func searchCard(placed: Int, backedUp: Int) -> StateCard {
            Curriculum.kvCard("The search", rows: [
                MetricRow(label: "Queens placed", subtitle: "of 4", values: ["\(placed)"], progress: Double(placed) / 4.0, highlighted: true),
                MetricRow(label: "Times backed up", values: ["\(backedUp)"])
            ])
        }
        return Curriculum.makeLesson(
            id: "n-queens", chapterId: "11", index: 3, total: 4,
            title: "N-Queens", subtitle: "Four queens, no attacks", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Four queens, no attacks",
                    paragraphs: ["Place **4 queens** on a 4×4 chessboard so no two share a row, column, or diagonal. Placing one queen per row immediately handles row conflicts!"],
                    lines: [1, 3],
                    cards: [searchCard(placed: 0, backedUp: 0)],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["row 1", "row 2", "row 3", "row 4"], colLabels: ["a", "b", "c", "d"], cells: [], highlightRow: 0)),
                Curriculum.step(2, badge: "PLACE", title: "Try column a in row 1",
                    paragraphs: ["Put the first queen at `(row 1, a)`. Every square in column `a` and along its diagonal is now under attack (`×`)."],
                    lines: [4, 5, 6],
                    cards: [searchCard(placed: 1, backedUp: 0)],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["row 1", "row 2", "row 3", "row 4"], colLabels: ["a", "b", "c", "d"], cells: [IsoGridCell(row: 0, col: 0, label: "Q", state: .active, height: 0.9), IsoGridCell(row: 1, col: 0, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 1, col: 1, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 0, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 2, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 3, col: 0, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 3, col: 3, label: "×", state: .dimmed, height: 0.5)], highlightRow: 1)),
                Curriculum.step(3, badge: "PLACE", title: "The next row",
                    paragraphs: ["In row 2, `a` and `b` are attacked. The first safe square is `c` — place queen #2 at `(row 2, c)` and descend to row 3."],
                    lines: [4, 5, 6],
                    cards: [searchCard(placed: 2, backedUp: 0)],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["row 1", "row 2", "row 3", "row 4"], colLabels: ["a", "b", "c", "d"], cells: [IsoGridCell(row: 0, col: 0, label: "Q", state: .active, height: 0.9), IsoGridCell(row: 1, col: 2, label: "Q", state: .active, height: 0.9), IsoGridCell(row: 2, col: 0, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 1, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 2, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 3, label: "×", state: .dimmed, height: 0.5)], highlightRow: 2)),
                Curriculum.step(4, badge: "DEAD END", title: "A dead end",
                    paragraphs: ["Row 3 has no safe square at all. This board can never be finished, whatever is done in row 4.", "So nothing more is tried on it. Everything that would have followed is skipped at a stroke: that is the power of backtracking."],
                    lines: [4],
                    cards: [searchCard(placed: 2, backedUp: 0)],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["row 1", "row 2", "row 3", "row 4"], colLabels: ["a", "b", "c", "d"], cells: [IsoGridCell(row: 0, col: 0, label: "Q", state: .active, height: 0.9), IsoGridCell(row: 1, col: 2, label: "Q", state: .active, height: 0.9), IsoGridCell(row: 2, col: 0, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 1, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 2, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 2, col: 3, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 3, col: 0, label: "×", state: .dimmed, height: 0.5), IsoGridCell(row: 3, col: 2, label: "×", state: .dimmed, height: 0.5)], highlightRow: 2)),
                Curriculum.step(5, badge: "BACKTRACK", title: "Step back and try the next",
                    paragraphs: ["Lift the queen off `(row 2, c)` and try `d`, which also hits a dead end in row 4. Backtrack all the way to row 1 and move the first queen to column `b`!"],
                    lines: [7],
                    cards: [searchCard(placed: 2, backedUp: 3)],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["row 1", "row 2", "row 3", "row 4"], colLabels: ["a", "b", "c", "d"], cells: [IsoGridCell(row: 0, col: 1, label: "Q", state: .active, height: 0.9), IsoGridCell(row: 1, col: 3, label: "Q", state: .active, height: 0.9)], highlightRow: 2)),
                Curriculum.step(6, badge: "SOLVED", title: "A solution!",
                    paragraphs: ["Row 3 lands safely on `a`, and row 4 lands safely on `c`! All **4 queens** sit with zero attacks: `(1,b), (2,d), (3,a), (4,c)`."],
                    lines: [2],
                    cards: [searchCard(placed: 4, backedUp: 3)],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["row 1", "row 2", "row 3", "row 4"], colLabels: ["a", "b", "c", "d"], cells: [IsoGridCell(row: 0, col: 1, label: "Q", state: .active, height: 0.95), IsoGridCell(row: 1, col: 3, label: "Q", state: .active, height: 0.95), IsoGridCell(row: 2, col: 0, label: "Q", state: .active, height: 0.95), IsoGridCell(row: 3, col: 2, label: "Q", state: .active, height: 0.95)], highlightRow: nil))
            ]
        )
    }

    private static var mazeLesson: Lesson {
        let code = [
            "solve(r, c):",
            "    if (r, c) is EXIT: return true",
            "    mark (r, c) on path",
            "    for each open neighbour (nr, nc):",
            "        if solve(nr, nc): return true",
            "    unmark (r, c)          // dead end, back up",
            "    return false"
        ]
        return Curriculum.makeLesson(
            id: "maze", chapterId: "11", index: 4, total: 4,
            title: "Solving a Maze", subtitle: "A way through", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "START", title: "A way through",
                    paragraphs: ["Find a path from `S` to `E` through a 4×4 maze without stepping through walls (`█`) or revisiting squares already on your trail."],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Explorer", rows: [MetricRow(label: "Position", values: ["(0, 0) Start"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["r0", "r1", "r2", "r3"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "S", state: .active), IsoGridCell(row: 0, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 1, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 2, col: 1, label: "█", state: .dimmed), IsoGridCell(row: 3, col: 3, label: "E", state: .done)], highlightRow: nil)),
                Curriculum.step(2, badge: "EXPLORE", title: "Walk into the first corridor",
                    paragraphs: ["Step right to `(0, 1)` — blocked by wall at `(0, 2)`! Step down to `(1, 1)`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Trail", rows: [MetricRow(label: "Steps", values: ["(0,0) → (0,1) → (1,1)"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["r0", "r1", "r2", "r3"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "S", state: .done), IsoGridCell(row: 0, col: 1, label: "·", state: .done), IsoGridCell(row: 1, col: 1, label: "★", state: .active), IsoGridCell(row: 0, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 1, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 2, col: 1, label: "█", state: .dimmed), IsoGridCell(row: 3, col: 3, label: "E", state: .done)], highlightRow: nil)),
                Curriculum.step(3, badge: "DEAD END", title: "Boxed in at (1, 1)",
                    paragraphs: ["Right `(1, 2)` is a wall and down `(2, 1)` is a wall! `(1, 1)` can only go left to `(1, 0)`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Detour", rows: [MetricRow(label: "Turn left", values: ["(1, 0)"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["r0", "r1", "r2", "r3"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "S", state: .done), IsoGridCell(row: 0, col: 1, label: "·", state: .done), IsoGridCell(row: 1, col: 1, label: "·", state: .done), IsoGridCell(row: 1, col: 0, label: "★", state: .active), IsoGridCell(row: 0, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 1, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 2, col: 1, label: "█", state: .dimmed), IsoGridCell(row: 3, col: 3, label: "E", state: .done)], highlightRow: nil)),
                Curriculum.step(4, badge: "ADVANCE", title: "Clear path along the bottom",
                    paragraphs: ["Step down `(2, 0) → (3, 0)` and sweep right `(3, 1) → (3, 2)` toward the exit!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Trail", rows: [MetricRow(label: "Heading", values: ["→ (3, 2)"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["r0", "r1", "r2", "r3"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "S", state: .done), IsoGridCell(row: 1, col: 0, label: "·", state: .done), IsoGridCell(row: 2, col: 0, label: "·", state: .done), IsoGridCell(row: 3, col: 0, label: "·", state: .done), IsoGridCell(row: 3, col: 1, label: "·", state: .done), IsoGridCell(row: 3, col: 2, label: "★", state: .active), IsoGridCell(row: 0, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 1, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 2, col: 1, label: "█", state: .dimmed), IsoGridCell(row: 3, col: 3, label: "E", state: .done)], highlightRow: nil)),
                Curriculum.step(5, badge: "SOLVED", title: "Exit reached!",
                    paragraphs: ["Step into `(3, 3)` — `return true` unwinds the recursion keeping the winning breadcrumbs intact!"],
                    lines: [2],
                    cards: [Curriculum.kvCard("Solved", rows: [MetricRow(label: "Reached", values: ["(3, 3) EXIT ✓"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["r0", "r1", "r2", "r3"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "S", state: .active), IsoGridCell(row: 1, col: 0, label: "·", state: .active), IsoGridCell(row: 2, col: 0, label: "·", state: .active), IsoGridCell(row: 3, col: 0, label: "·", state: .active), IsoGridCell(row: 3, col: 1, label: "·", state: .active), IsoGridCell(row: 3, col: 2, label: "·", state: .active), IsoGridCell(row: 3, col: 3, label: "E", state: .active), IsoGridCell(row: 0, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 1, col: 2, label: "█", state: .dimmed), IsoGridCell(row: 2, col: 1, label: "█", state: .dimmed)], highlightRow: nil)),
                Curriculum.step(6, badge: "DONE", title: "DFS finds A path; BFS finds the SHORTEST path",
                    paragraphs: ["Backtracking uses less memory (`O(path length)`), while BFS guarantees the shortest walk through the maze."],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Compare", rows: [MetricRow(label: "Backtracking (DFS)", values: ["Any path"]), MetricRow(label: "BFS", values: ["Shortest path"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["r0", "r1", "r2", "r3"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "S", state: .done), IsoGridCell(row: 1, col: 0, label: "·", state: .done), IsoGridCell(row: 2, col: 0, label: "·", state: .done), IsoGridCell(row: 3, col: 0, label: "·", state: .done), IsoGridCell(row: 3, col: 1, label: "·", state: .done), IsoGridCell(row: 3, col: 2, label: "·", state: .done), IsoGridCell(row: 3, col: 3, label: "E", state: .active)], highlightRow: nil))
            ]
        )
    }

    // MARK: - 12 · Dynamic Programming (8 lessons)

    static let dynamicProgramming: [Lesson] = [
        memoizationLesson,
        tabulationLesson,
        gridPathsLesson,
        knapsackLesson,
        coinChangeLesson,
        lisLesson,
        sequencesLesson,
        editDistanceLesson
    ]

    private static var memoizationLesson: Lesson {
        let code = [
            "fib(n, memo):",
            "    if n ≤ 1: return n",
            "    if n in memo: return memo[n]   // reuse!",
            "    memo[n] ← fib(n - 1) + fib(n - 2)",
            "    return memo[n]"
        ]
        return Curriculum.makeLesson(
            id: "memoization", chapterId: "12", index: 1, total: 8,
            title: "Memoization", subtitle: "A recursion that branches", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "PROBLEM", title: "A recursion that branches",
                    paragraphs: ["Naive `fib(5)` calls `fib(3)` twice and `fib(2)` three times! Without remembering past answers, work explodes to **O(2ⁿ)**."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Overlap", rows: [MetricRow(label: "fib(3) computed", values: ["2×"], highlighted: true), MetricRow(label: "fib(2) computed", values: ["3×"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("f5", label: "f(5)", level: 0, slot: 0.5), IsoTreeNode("f4", label: "f(4)", level: 1, slot: 0.28), IsoTreeNode("f3a", label: "f(3)", level: 1, slot: 0.72, state: .warning), IsoTreeNode("f3b", label: "f(3)", level: 2, slot: 0.16, state: .warning), IsoTreeNode("f2a", label: "f(2)", level: 2, slot: 0.40), IsoTreeNode("f2b", label: "f(2)", level: 2, slot: 0.62), IsoTreeNode("f1", label: "f(1)", level: 2, slot: 0.84)], edges: [IsoTreeEdge("f5", "f4"), IsoTreeEdge("f5", "f3a"), IsoTreeEdge("f4", "f3b"), IsoTreeEdge("f4", "f2a"), IsoTreeEdge("f3a", "f2b"), IsoTreeEdge("f3a", "f1")], callout: "Same subproblems solved over and over")),
                Curriculum.step(2, badge: "CACHE", title: "Save every answer in a notebook",
                    paragraphs: ["Before recursing, check `memo`. On the left branch, compute `f(2) = 1` and `f(3) = 2` once and write them down."],
                    lines: [2, 4, 5],
                    cards: [Curriculum.kvCard("Memo cache", rows: [MetricRow(label: "memo[2]", values: ["1"]), MetricRow(label: "memo[3]", values: ["2"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("f5", label: "f(5)", level: 0, slot: 0.5), IsoTreeNode("f4", label: "f(4)", level: 1, slot: 0.28, state: .active), IsoTreeNode("f3a", label: "f(3)", level: 1, slot: 0.72), IsoTreeNode("f3b", label: "f(3)", level: 2, slot: 0.16, badge: "=2", state: .done), IsoTreeNode("f2a", label: "f(2)", level: 2, slot: 0.40, badge: "=1", state: .done)], edges: [IsoTreeEdge("f5", "f4", active: true), IsoTreeEdge("f5", "f3a"), IsoTreeEdge("f4", "f3b", active: true), IsoTreeEdge("f4", "f2a", active: true)], callout: "Saved f(2) and f(3)")),
                Curriculum.step(3, badge: "HIT!", title: "Cache hit prunes an entire subtree",
                    paragraphs: ["When `f(5)` asks for `f(3)` on the right, `3 in memo` returns `2` in **O(1)**! Everything underneath disappears."],
                    callout: StepCallout(label: "NOTICE", text: "Memoization = Recursion + Cache. Just 2 extra lines turn O(2ⁿ) into O(n)!"),
                    lines: [3],
                    cards: [Curriculum.kvCard("Cache hit!", rows: [MetricRow(label: "memo[3]", values: ["2 (instant!)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("f5", label: "f(5)", level: 0, slot: 0.5, badge: "=5", state: .active), IsoTreeNode("f4", label: "f(4)", level: 1, slot: 0.28, badge: "=3", state: .done), IsoTreeNode("f3a", label: "f(3)", level: 1, slot: 0.72, badge: "HIT!", state: .active)], edges: [IsoTreeEdge("f5", "f4", active: true), IsoTreeEdge("f5", "f3a", active: true)], callout: "Entire right subtree skipped")),
                Curriculum.step(4, badge: "COUNT", title: "Every unique input computed at most once",
                    paragraphs: ["There are only `n + 1` distinct subproblems (`0..n`), and each takes O(1) once its children return → **O(n)** total!"],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Speedup", rows: [MetricRow(label: "Naive fib(40)", values: ["~330,000,000 calls"]), MetricRow(label: "Memo fib(40)", values: ["41 calls"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 2)),
                Curriculum.step(5, badge: "TOP-DOWN", title: "Top-down DP",
                    paragraphs: ["Memoization is **top-down DP**: start at the big question you care about and compute only the subproblems you actually need."],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Memo table", rows: [MetricRow(label: "Entries", values: ["0, 1, 1, 2, 3, 5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "2", "3", "5"], done: [0, 1, 2, 3, 4, 5]), pointers: [IsoPointer("f(5)=5", at: 5, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Cached values 0..5")),
                Curriculum.step(6, badge: "DONE", title: "Two ingredients for DP",
                    paragraphs: ["Whenever a recursive solution has **overlapping subproblems** and **optimal substructure**, add memoization!"],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time / Space", values: ["O(n) / O(n)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "2", "3", "5"], active: [5], done: [0, 1, 2, 3, 4]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Exponential → Linear"))
            ]
        )
    }

    private static var tabulationLesson: Lesson {
        let code = [
            "fib_tab(n):",
            "    dp[0] ← 0, dp[1] ← 1",
            "    for i from 2 to n:",
            "        dp[i] ← dp[i - 1] + dp[i - 2]",
            "    return dp[n]"
        ]
        return Curriculum.makeLesson(
            id: "tabulation", chapterId: "12", index: 2, total: 8,
            title: "Tabulation", subtitle: "Start from the bottom", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Start from the bottom",
                    paragraphs: ["Instead of recursing down from `n`, **tabulation** fills a table from the smallest base cases upward using a plain loop — zero recursion stack!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Table dp", rows: [MetricRow(label: "Base cases", values: ["dp[0]=0, dp[1]=1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "", "", "", ""], active: [0, 1], empty: [2, 3, 4, 5]), pointers: [], windowStart: 0, windowEnd: 1, target: nil, caption: "Seed base cases")),
                Curriculum.step(2, badge: "FILL", title: "Fill slot 2 from 0 and 1",
                    paragraphs: ["`dp[2] = dp[1] + dp[0] = 1 + 0 = 1`. Every dependency is already filled to the left!"],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("i = 2", rows: [MetricRow(label: "dp[2]", values: ["1 + 0 = 1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "", "", ""], active: [2], done: [0, 1], empty: [3, 4, 5]), pointers: [IsoPointer("dp[2]", at: 2, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "Left-to-right sweep")),
                Curriculum.step(3, badge: "FILL", title: "Sweep forward to dp[4]",
                    paragraphs: ["`dp[3] = 1 + 1 = 2`, then `dp[4] = 2 + 1 = 3`."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("i = 4", rows: [MetricRow(label: "dp[4]", values: ["2 + 1 = 3"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "2", "3", ""], active: [4], done: [0, 1, 2, 3], empty: [5]), pointers: [IsoPointer("dp[4]", at: 4, above: true, accent: true)], windowStart: 2, windowEnd: 4, target: nil, caption: "Each cell reads previous two")),
                Curriculum.step(4, badge: "ANSWER", title: "Final cell holds the answer",
                    paragraphs: ["`dp[5] = 3 + 2 = 5`. No call stack overhead and blazing cache performance."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "dp[5]", values: ["5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "2", "3", "5"], active: [5], done: [0, 1, 2, 3, 4]), pointers: [IsoPointer("ANSWER", at: 5, above: true, accent: true)], windowStart: 0, windowEnd: 5, target: nil, caption: "dp[5] = 5")),
                Curriculum.step(5, badge: "SPACE OPT", title: "Drop the table to O(1) space!",
                    paragraphs: ["Notice `dp[i]` only ever looks at the **last two** numbers! Keep just two variables `prev2, prev1` and shrink memory from `O(n)` to **O(1)**!"],
                    callout: StepCallout(label: "NOTICE", text: "Rolling variables or rolling rows are a superpower of bottom-up tabulation."),
                    lines: [4],
                    cards: [Curriculum.kvCard("Optimized", rows: [MetricRow(label: "Variables needed", values: ["2 (O(1) space)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "2", "3", "5"], active: [4, 5], dimmed: [0, 1, 2, 3]), pointers: [IsoPointer("only need last 2", at: 4, above: true, accent: true)], windowStart: 4, windowEnd: 5, target: nil, caption: "O(1) memory!")),
                Curriculum.step(6, badge: "DONE", title: "Memoization vs Tabulation",
                    paragraphs: ["Same recurrence, opposite directions: memoization is intuitive to derive; tabulation is iterative and easy to space-optimize."],
                    lines: [2, 4, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n)"]), MetricRow(label: "Space", values: ["O(1)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "1", "2", "3", "5"], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Bottom-up DP mastered"))
            ]
        )
    }

    private static var gridPathsLesson: Lesson {
        let code = [
            "paths(R, C):",
            "    dp[0][c] ← 1, dp[r][0] ← 1",
            "    for r from 1 to R - 1:",
            "        for c from 1 to C - 1:",
            "            dp[r][c] ← dp[r - 1][c] + dp[r][c - 1]"
        ]
        return Curriculum.makeLesson(
            id: "grid-paths", chapterId: "12", index: 3, total: 8,
            title: "Grid Paths", subtitle: "Only right, only down", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Only right, only down",
                    paragraphs: ["How many distinct paths lead from top-left to bottom-right of a 3×3 grid if you may only step **right** or **down**?"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Rule", rows: [MetricRow(label: "Ways into (r, c)", values: ["from above + from left"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .active)], highlightRow: nil)),
                Curriculum.step(2, badge: "EDGES", title: "Top row & left column are all 1s",
                    paragraphs: ["There is only **1** straight-line way to reach any cell along the top border or the left border."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Base cases", rows: [MetricRow(label: "Borders", values: ["All 1s"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 0, col: 1, label: "1", state: .done), IsoGridCell(row: 0, col: 2, label: "1", state: .done), IsoGridCell(row: 1, col: 0, label: "1", state: .done), IsoGridCell(row: 2, col: 0, label: "1", state: .done)], highlightRow: nil)),
                Curriculum.step(3, badge: "FILL", title: "Add top + left",
                    paragraphs: ["`(1, 1)` receives `1` path from above and `1` path from the left → `1 + 1 = 2`! Then `(1, 2)` gets `1 + 2 = 3`."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Row 1", rows: [MetricRow(label: "dp[1][1]", values: ["1 + 1 = 2"]), MetricRow(label: "dp[1][2]", values: ["1 + 2 = 3"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 0, col: 1, label: "1", state: .done), IsoGridCell(row: 0, col: 2, label: "1", state: .done), IsoGridCell(row: 1, col: 0, label: "1", state: .done), IsoGridCell(row: 1, col: 1, label: "2", state: .active), IsoGridCell(row: 1, col: 2, label: "3", state: .active), IsoGridCell(row: 2, col: 0, label: "1", state: .done)], highlightRow: 1)),
                Curriculum.step(4, badge: "FILL", title: "Finish the bottom row",
                    paragraphs: ["`(2, 1) = 2 + 1 = 3`, and bottom-right `(2, 2) = 3 + 3 = 6` total paths!"],
                    lines: [5],
                    cards: [Curriculum.kvCard("Answer", rows: [MetricRow(label: "dp[2][2]", values: ["3 + 3 = 6"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 0, col: 1, label: "1", state: .done), IsoGridCell(row: 0, col: 2, label: "1", state: .done), IsoGridCell(row: 1, col: 0, label: "1", state: .done), IsoGridCell(row: 1, col: 1, label: "2", state: .done), IsoGridCell(row: 1, col: 2, label: "3", state: .done), IsoGridCell(row: 2, col: 0, label: "1", state: .done), IsoGridCell(row: 2, col: 1, label: "3", state: .done), IsoGridCell(row: 2, col: 2, label: "6", state: .active, height: 1.15)], highlightRow: 2)),
                Curriculum.step(5, badge: "OBSTACLES", title: "Walls just set a cell to 0",
                    paragraphs: ["Blocked squares? Just put `dp[r][c] = 0` at any obstacle — the exact same recurrence handles arbitrary mazes and min-cost paths!"],
                    lines: [5],
                    cards: [Curriculum.kvCard("Variants", rows: [MetricRow(label: "Min path sum", values: ["min(up, left) + cost"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 0, col: 1, label: "1", state: .done), IsoGridCell(row: 0, col: 2, label: "1", state: .done), IsoGridCell(row: 1, col: 0, label: "1", state: .done), IsoGridCell(row: 1, col: 1, label: "0", state: .dimmed), IsoGridCell(row: 1, col: 2, label: "1", state: .done), IsoGridCell(row: 2, col: 0, label: "1", state: .done), IsoGridCell(row: 2, col: 1, label: "1", state: .done), IsoGridCell(row: 2, col: 2, label: "2", state: .active)], highlightRow: nil)),
                Curriculum.step(6, badge: "DONE", title: "O(R · C) time, O(C) rolling row",
                    paragraphs: ["Each row only reads the row directly above it, so you can even keep just a single 1D row of length `C`."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(R · C)"]), MetricRow(label: "Space", values: ["O(C)"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 0, col: 1, label: "1", state: .done), IsoGridCell(row: 0, col: 2, label: "1", state: .done), IsoGridCell(row: 1, col: 0, label: "1", state: .done), IsoGridCell(row: 1, col: 1, label: "2", state: .done), IsoGridCell(row: 1, col: 2, label: "3", state: .done), IsoGridCell(row: 2, col: 0, label: "1", state: .done), IsoGridCell(row: 2, col: 1, label: "3", state: .done), IsoGridCell(row: 2, col: 2, label: "6", state: .active)], highlightRow: nil))
            ]
        )
    }

    // SIGNATURE LESSON: Exact match to Algo Lab Knapsack screenshot!
    private static var knapsackLesson: Lesson {
        let code = [
            "knapsack(items, capacity):",
            "    best[0][any c] ← 0",
            "    for each item i, of weight w and value v:",
            "        for c from 0 to capacity:",
            "            leave ← best[i - 1][c]",
            "            if w ≤ c: take ← v + best[i - 1][c - w]",
            "            best[i][c] ← the larger of leave and take"
        ]
        func itemsCard(highlight: String?) -> StateCard {
            Curriculum.kvCard("The items", rows: [
                MetricRow(label: "Item A", values: ["2 kg", "worth 3"], highlighted: highlight == "A"),
                MetricRow(label: "Item B", values: ["3 kg", "worth 4"], highlighted: highlight == "B"),
                MetricRow(label: "Item C", values: ["4 kg", "worth 5"], highlighted: highlight == "C"),
                MetricRow(label: "The bag holds", values: ["5 kg"])
            ])
        }
        let rows = ["no items", "A", "A B", "A B C"]
        let cols = ["0", "1", "2", "3", "4", "5"]

        let row0 = (0...5).map { IsoGridCell(row: 0, col: $0, label: "0", state: .done, height: 0.65) }
        let row1 = [0, 0, 3, 3, 3, 3].enumerated().map { IsoGridCell(row: 1, col: $0.offset, label: "\($0.element)", state: $0.element > 0 ? .normal : .done, height: $0.element > 0 ? 0.9 : 0.65) }
        let row2 = [0, 0, 3, 4, 4, 7].enumerated().map { IsoGridCell(row: 2, col: $0.offset, label: "\($0.element)", state: $0.offset == 5 ? .active : .normal, height: $0.element >= 7 ? 1.2 : 0.85) }
        let row3 = [0, 0, 3, 4, 5, 7].enumerated().map { IsoGridCell(row: 3, col: $0.offset, label: "\($0.element)", state: $0.offset == 5 ? .active : .normal, height: $0.element >= 7 ? 1.25 : 0.85) }

        return Curriculum.makeLesson(
            id: "knapsack", chapterId: "12", index: 4, total: 8,
            title: "Knapsack", subtitle: "What to pack", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "What to pack",
                    paragraphs: ["You have a **5 kg** bag and three items (`A, B, C`). Each item can either be **packed** or **left behind**. Build a table `best[item][capacity]` starting from 0 items."],
                    lines: [1, 2],
                    cards: [itemsCard(highlight: nil)],
                    scene: .gridBoard(rows: 4, cols: 6, rowLabels: rows, colLabels: cols, cells: row0, highlightRow: 0)),
                Curriculum.step(2, badge: "FILL", title: "Row A (2 kg, worth 3)",
                    paragraphs: ["With only Item A available, capacities `0` and `1` can’t hold it (`0`), while capacities `2..5` all pack A for value `3`."],
                    lines: [3, 4, 5, 6, 7],
                    cards: [itemsCard(highlight: "A")],
                    scene: .gridBoard(rows: 4, cols: 6, rowLabels: rows, colLabels: cols, cells: row0 + row1, highlightRow: 1)),
                Curriculum.step(3, badge: "FILL", title: "Take it or leave it",
                    paragraphs: ["Row B (`3 kg, worth 4`): at capacity `5 kg`, taking B leaves `2 kg` whose best from row A is `3` → `4 + 3 = 7`!"],
                    lines: [5, 6, 7],
                    cards: [itemsCard(highlight: "B")],
                    scene: .gridBoard(rows: 4, cols: 6, rowLabels: rows, colLabels: cols, cells: row0 + row1 + row2, highlightRow: 2)),
                Curriculum.step(4, badge: "FILL", title: "The last row",
                    paragraphs: ["Item C is 4 kg, worth 5. In the 5 kg bag, taking it leaves 1 kg, and the best for 1 kg is 0: so 5 in total. Leaving it keeps the 7 above.", "7 wins. The bottom-right cell is the answer to the whole problem."],
                    callout: StepCallout(label: "NOTICE", text: "Each row only ever reads the row above it."),
                    lines: [3, 4, 5, 6, 7],
                    cards: [itemsCard(highlight: "C")],
                    scene: .gridBoard(rows: 4, cols: 6, rowLabels: rows, colLabels: cols, cells: row0 + row1 + row2 + row3, highlightRow: 3)),
                Curriculum.step(5, badge: "TRACE", title: "Which items, though?",
                    paragraphs: ["Walk backwards from `(C, 5) = 7`: same as `(B, 5) = 7` → skipped C! `(B, 5) = 7 ≠ (A, 5) = 3` → **packed B**, jump left 3 kg to `(A, 2) = 3` → **packed A**!"],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Packed items", rows: [MetricRow(label: "Item A", values: ["2 kg", "worth 3"], highlighted: true), MetricRow(label: "Item B", values: ["3 kg", "worth 4"], highlighted: true), MetricRow(label: "Total", values: ["5 kg", "worth 7"])])],
                    scene: .gridBoard(rows: 4, cols: 6, rowLabels: rows, colLabels: cols, cells: [IsoGridCell(row: 1, col: 2, label: "3", state: .active, height: 1.0), IsoGridCell(row: 2, col: 5, label: "7", state: .active, height: 1.25), IsoGridCell(row: 3, col: 5, label: "7", state: .done, height: 1.25)], highlightRow: nil)),
                Curriculum.step(6, badge: "COST", title: "What it costs",
                    paragraphs: ["Filling `n` rows × `W` columns runs in **O(n · W)** time (pseudo-polynomial in capacity `W`)."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n · W)"], highlighted: true), MetricRow(label: "Rolling space", values: ["O(W)"])])],
                    scene: .gridBoard(rows: 4, cols: 6, rowLabels: rows, colLabels: cols, cells: row0 + row1 + row2 + row3, highlightRow: nil))
            ]
        )
    }

    private static var coinChangeLesson: Lesson {
        let code = [
            "min_coins(coins, amount):",
            "    dp[0] ← 0, dp[1..amount] ← ∞",
            "    for a from 1 to amount:",
            "        for c in coins:",
            "            if c ≤ a: dp[a] ← min(dp[a], 1 + dp[a - c])",
            "    return dp[amount]"
        ]
        return Curriculum.makeLesson(
            id: "coin-change", chapterId: "12", index: 5, total: 8,
            title: "Coin Change", subtitle: "When greedy goes wrong", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "When greedy goes wrong",
                    paragraphs: ["Remember `{1, 3, 4}` for target `6` where greedy failed? DP solves it cleanly by finding the fewest coins for **every amount** `0, 1, 2, 3, 4, 5, 6`!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Coins: {1, 3, 4}", rows: [MetricRow(label: "dp[0]", values: ["0 coins"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "∞", "∞", "∞", "∞", "∞", "∞"], active: [0]), pointers: [], windowStart: nil, windowEnd: nil, target: "6¢", caption: "0 coins to make 0¢")),
                Curriculum.step(2, badge: "FILL", title: "Amounts 1, 2, 3",
                    paragraphs: ["`dp[1]=1` (1), `dp[2]=2` (1+1), and `dp[3] = min(1+dp[2], 1+dp[0]) = 1` (single 3¢ coin!)."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("dp[0..3]", rows: [MetricRow(label: "dp[3]", values: ["1 (coin 3)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "2", "1", "∞", "∞", "∞"], active: [3], done: [0, 1, 2]), pointers: [IsoPointer("3¢ coin!", at: 3, above: true, accent: true)], windowStart: 0, windowEnd: 3, target: "6¢", caption: "dp[3] = 1")),
                Curriculum.step(3, badge: "FILL", title: "Amounts 4 and 5",
                    paragraphs: ["`dp[4] = 1` (single 4¢ coin). `dp[5] = 1 + dp[4] = 2` (4¢ + 1¢)."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("dp[4..5]", rows: [MetricRow(label: "dp[4]", values: ["1"]), MetricRow(label: "dp[5]", values: ["2"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "2", "1", "1", "2", "∞"], active: [4, 5], done: [0, 1, 2, 3]), pointers: [], windowStart: 0, windowEnd: 5, target: "6¢", caption: "Ready for amount 6")),
                Curriculum.step(4, badge: "WIN", title: "Amount 6 tries ALL three coins!",
                    paragraphs: ["Try 1¢ → `1 + dp[5] = 3`. Try 4¢ → `1 + dp[2] = 3`. Try **3¢** → `1 + dp[3] = 2`! DP finds `3 + 3 = 2 coins`!"],
                    callout: StepCallout(label: "NOTICE", text: "Trying every coin against already-solved subproblems guarantees the true global minimum."),
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("dp[6]", rows: [MetricRow(label: "1 + dp[5] (via 1¢)", values: ["3"]), MetricRow(label: "1 + dp[3] (via 3¢)", values: ["2 ✓"], highlighted: true), MetricRow(label: "1 + dp[2] (via 4¢)", values: ["3"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "2", "1", "1", "2", "2"], active: [3, 6], done: [0, 1, 2, 4, 5]), pointers: [IsoPointer("dp[3]=1", at: 3, above: false, accent: false), IsoPointer("1+1=2 ✓", at: 6, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: "6¢", caption: "3¢ + 3¢ beats greedy!")),
                Curriculum.step(5, badge: "UNBOUNDED", title: "Unbounded knapsack in disguise",
                    paragraphs: ["Because coins can be reused, `dp[a]` looks back inside the **same** 1D array — turning this into unbounded knapsack."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(amount × coins)"], highlighted: true), MetricRow(label: "Space", values: ["O(amount)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "2", "1", "1", "2", "2"], done: [0, 1, 2, 3, 4, 5, 6]), pointers: [], windowStart: 0, windowEnd: 6, target: nil, caption: "1D DP table complete")),
                Curriculum.step(6, badge: "DONE", title: "Optimal for ANY coin system",
                    paragraphs: ["Whether coins are US cents or alien denominations, Coin Change DP always finds the minimum count."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "dp[6]", values: ["2 coins"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "2", "1", "1", "2", "2"], active: [6], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Solved in O(A · C)"))
            ]
        )
    }

    private static var lisLesson: Lesson {
        let code = [
            "lis(a):",
            "    dp[i] ← 1 for all i",
            "    for i from 0 to n - 1:",
            "        for j from 0 to i - 1:",
            "            if a[j] < a[i]: dp[i] ← max(dp[i], dp[j] + 1)",
            "    return max(dp)"
        ]
        return Curriculum.makeLesson(
            id: "longest-increasing-subsequence", chapterId: "12", index: 6, total: 8,
            title: "Longest Increasing Subsequence", subtitle: "Rising, with gaps allowed", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Rising, with gaps allowed",
                    paragraphs: ["In `[3, 1, 4, 2, 5, 7]`, pick the longest strictly rising chain (skipping elements is allowed). `dp[i]` stores the best chain **ending at index i**."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Input", rows: [MetricRow(label: "Values", values: ["3, 1, 4, 2, 5, 7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "4", "2", "5", "7"], heights: [0.7, 0.4, 0.9, 0.55, 1.15, 1.5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Every item starts with dp[i] = 1")),
                Curriculum.step(2, badge: "STEP", title: "4 can extend 3 or 1",
                    paragraphs: ["At `4`: both `3 < 4` and `1 < 4` have length 1, so `dp[2] = 2` (`[1, 4]` or `[3, 4]`)."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("dp so far", rows: [MetricRow(label: "dp[0..2]", values: ["1, 1, 2"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "4", "2", "5", "7"], active: [1, 2], heights: [0.7, 0.4, 0.9, 0.55, 1.15, 1.5]), pointers: [IsoPointer("dp=2", at: 2, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "1 → 4 (length 2)")),
                Curriculum.step(3, badge: "STEP", title: "5 extends 4 to length 3",
                    paragraphs: ["At `5`, the best smaller predecessor is `4` (`dp = 2`), giving `dp[4] = 3` (`[1, 4, 5]`)."],
                    lines: [5],
                    cards: [Curriculum.kvCard("dp so far", rows: [MetricRow(label: "dp[4]", values: ["3 ([1,4,5])"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "4", "2", "5", "7"], active: [1, 2, 4], heights: [0.7, 0.4, 0.9, 0.55, 1.15, 1.5]), pointers: [IsoPointer("dp=3", at: 4, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "1 → 4 → 5 (length 3)")),
                Curriculum.step(4, badge: "PEAK", title: "7 extends 5 to length 4!",
                    paragraphs: ["At `7`, `5 < 7` lifts `dp[5]` to **4**: `[1, 4, 5, 7]` (or `[3, 4, 5, 7]`)."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Best LIS", rows: [MetricRow(label: "Chain", values: ["1 → 4 → 5 → 7"], highlighted: true), MetricRow(label: "Length", values: ["4"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "4", "2", "5", "7"], active: [1, 2, 4, 5], dimmed: [0, 3], heights: [0.7, 0.4, 0.9, 0.55, 1.15, 1.5]), pointers: [IsoPointer("LIS = 4", at: 5, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Length 4 increasing chain")),
                Curriculum.step(5, badge: "FAST", title: "Patience sorting upgrades to O(n log n)",
                    paragraphs: ["Keeping an array `tails[len]` of the smallest possible tail for each chain length lets you binary-search where each new number fits — **O(n log n)**!"],
                    callout: StepCallout(label: "NOTICE", text: "Classic DP: O(n²). Binary-search tails array: O(n log n)!"),
                    lines: [5],
                    cards: [Curriculum.kvCard("Speeds", rows: [MetricRow(label: "2-loop DP", values: ["O(n²)"]), MetricRow(label: "Tails + Binary Search", values: ["O(n log n)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "5", "7"], active: [0, 1, 2, 3]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "Smallest tail per length")),
                Curriculum.step(6, badge: "DONE", title: "Foundation of sequence DP",
                    paragraphs: ["LIS appears in scheduling, box stacking, Russian doll envelopes, and diff tools."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "LIS length", values: ["4"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "4", "2", "5", "7"], active: [1, 2, 4, 5], dimmed: [0, 3], heights: [0.7, 0.4, 0.9, 0.55, 1.15, 1.5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "1 → 4 → 5 → 7"))
            ]
        )
    }

    private static var sequencesLesson: Lesson {
        let code = [
            "lcs(A, B):",
            "    for i from 1 to |A|, j from 1 to |B|:",
            "        if A[i] == B[j]: dp[i][j] ← 1 + dp[i-1][j-1]",
            "        else:            dp[i][j] ← max(dp[i-1][j], dp[i][j-1])"
        ]
        return Curriculum.makeLesson(
            id: "sequences", chapterId: "12", index: 7, total: 8,
            title: "Sequences", subtitle: "What two sequences share", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "What two sequences share",
                    paragraphs: ["**Longest Common Subsequence (LCS)** finds the longest sequence of characters appearing in the same order inside both `\"ACE\"` and `\"ABCDE\"`."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Strings", rows: [MetricRow(label: "A", values: ["A C E"]), MetricRow(label: "B", values: ["A B C D E"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 5, rowLabels: ["A", "C", "E"], colLabels: ["A", "B", "C", "D", "E"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .active)], highlightRow: 0)),
                Curriculum.step(2, badge: "MATCH", title: "Matching letters step diagonally (+1)",
                    paragraphs: ["When `A[i] == B[j]` (like `'A' == 'A'`), extend the best match of the prefixes before both letters: `1 + dp[i-1][j-1]`!"],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Match rule", rows: [MetricRow(label: "Diagonal", values: ["1 + top-left"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 5, rowLabels: ["A", "C", "E"], colLabels: ["A", "B", "C", "D", "E"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .active), IsoGridCell(row: 0, col: 1, label: "1"), IsoGridCell(row: 0, col: 2, label: "1"), IsoGridCell(row: 0, col: 3, label: "1"), IsoGridCell(row: 0, col: 4, label: "1")], highlightRow: 0)),
                Curriculum.step(3, badge: "MISMATCH", title: "Mismatches inherit the better neighbor",
                    paragraphs: ["When characters differ, take `max(above, left)` — skipping one character from either A or B."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Row C", rows: [MetricRow(label: "Match at C", values: ["dp = 2"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 5, rowLabels: ["A", "C", "E"], colLabels: ["A", "B", "C", "D", "E"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 1, col: 0, label: "1"), IsoGridCell(row: 1, col: 1, label: "1"), IsoGridCell(row: 1, col: 2, label: "2", state: .active), IsoGridCell(row: 1, col: 3, label: "2"), IsoGridCell(row: 1, col: 4, label: "2")], highlightRow: 1)),
                Curriculum.step(4, badge: "ANSWER", title: "Bottom-right hits 3: \"ACE\"",
                    paragraphs: ["At `(E, E)`, `'E' == 'E'` adds 1 to diagonal `2` → **3**! The shared subsequence is `\"A C E\"`."],
                    lines: [3],
                    cards: [Curriculum.kvCard("LCS", rows: [MetricRow(label: "Shared", values: ["\"ACE\" (length 3)"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 5, rowLabels: ["A", "C", "E"], colLabels: ["A", "B", "C", "D", "E"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .active), IsoGridCell(row: 1, col: 2, label: "2", state: .active), IsoGridCell(row: 2, col: 4, label: "3", state: .active, height: 1.2)], highlightRow: 2)),
                Curriculum.step(5, badge: "GIT DIFF", title: "How `git diff` compares files",
                    paragraphs: ["Treat each line of code as a symbol: lines in the LCS are unchanged; everything else is an insertion (`+`) or deletion (`−`)!"],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Used in", rows: [MetricRow(label: "git diff / DNA alignment", values: ["LCS DP"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "+B", "C", "+D", "E"], active: [0, 2, 4], dimmed: [1, 3]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Unchanged LCS vs added lines")),
                Curriculum.step(6, badge: "DONE", title: "O(m · n) 2D string DP",
                    paragraphs: ["Nearly every two-string DP problem (LCS, Edit Distance, Regex Matching) fills this exact `|A| × |B|` grid."],
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(m · n)"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 5, rowLabels: ["A", "C", "E"], colLabels: ["A", "B", "C", "D", "E"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 1, col: 2, label: "2", state: .done), IsoGridCell(row: 2, col: 4, label: "3", state: .active)], highlightRow: nil))
            ]
        )
    }

    private static var editDistanceLesson: Lesson {
        let code = [
            "edit_dist(A, B):",
            "    if A[i] == B[j]: dp[i][j] ← dp[i-1][j-1]",
            "    else: dp[i][j] ← 1 + min(",
            "        dp[i-1][j],     // delete",
            "        dp[i][j-1],     // insert",
            "        dp[i-1][j-1])   // replace"
        ]
        return Curriculum.makeLesson(
            id: "edit-distance", chapterId: "12", index: 8, total: 8,
            title: "Edit Distance", subtitle: "How far apart are two words?", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "How far apart are two words?",
                    paragraphs: ["**Levenshtein Edit Distance** counts the fewest single-character **inserts, deletes, or replacements** needed to turn `\"CAT\"` into `\"CUT\"` or `\"CAR\"`."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Transform", rows: [MetricRow(label: "CAT → CUT", values: ["1 replace"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["∅", "C", "A", "T"], colLabels: ["∅", "C", "U", "T"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 0, col: 1, label: "1"), IsoGridCell(row: 0, col: 2, label: "2"), IsoGridCell(row: 0, col: 3, label: "3"), IsoGridCell(row: 1, col: 0, label: "1"), IsoGridCell(row: 2, col: 0, label: "2"), IsoGridCell(row: 3, col: 0, label: "3")], highlightRow: 0)),
                Curriculum.step(2, badge: "FREE", title: "Matching letters cost 0",
                    paragraphs: ["`'C' == 'C'` carries `0` straight down the diagonal — zero edits spent!"],
                    lines: [2],
                    cards: [Curriculum.kvCard("C == C", rows: [MetricRow(label: "dp[1][1]", values: ["0 edits"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["∅", "C", "A", "T"], colLabels: ["∅", "C", "U", "T"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 1, col: 1, label: "0", state: .active), IsoGridCell(row: 1, col: 2, label: "1"), IsoGridCell(row: 1, col: 3, label: "2")], highlightRow: 1)),
                Curriculum.step(3, badge: "EDIT", title: "Three directions = three edits",
                    paragraphs: ["At `'A'` vs `'U'`, choose the cheapest of **delete** (above), **insert** (left), or **replace** (diagonal): `1 + 0 = 1` (replace `A → U`)."],
                    lines: [3, 4, 5, 6],
                    cards: [Curriculum.kvCard("A → U", rows: [MetricRow(label: "Replace", values: ["1 edit"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["∅", "C", "A", "T"], colLabels: ["∅", "C", "U", "T"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 1, col: 1, label: "0", state: .done), IsoGridCell(row: 2, col: 2, label: "1", state: .active)], highlightRow: 2)),
                Curriculum.step(4, badge: "DONE", title: "'T' == 'T' finishes at 1!",
                    paragraphs: ["Final diagonal `'T' == 'T'` copies `1` unchanged — total edit distance from `\"CAT\"` to `\"CUT\"` is **1**."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Distance", rows: [MetricRow(label: "CAT → CUT", values: ["1 edit"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["∅", "C", "A", "T"], colLabels: ["∅", "C", "U", "T"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 1, col: 1, label: "0", state: .done), IsoGridCell(row: 2, col: 2, label: "1", state: .done), IsoGridCell(row: 3, col: 3, label: "1", state: .active, height: 1.2)], highlightRow: 3)),
                Curriculum.step(5, badge: "USES", title: "Spellcheckers, fuzzy search & bioinformatics",
                    paragraphs: ["Every *\"Did you mean...\"* suggestion computes edit distance in **O(m · n)**."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(m · n)"], highlighted: true)])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["∅", "C", "A", "T"], colLabels: ["∅", "C", "U", "T"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 1, col: 1, label: "0", state: .done), IsoGridCell(row: 2, col: 2, label: "1", state: .done), IsoGridCell(row: 3, col: 3, label: "1", state: .active)], highlightRow: nil))
            ]
        )
    }

    // MARK: - 13 · Bit Manipulation (3 lessons)

    static let bitManipulation: [Lesson] = [
        bitsAndMasksLesson,
        bitTricksLesson,
        bitsetsLesson
    ]

    private static var bitsAndMasksLesson: Lesson {
        let code = [
            "test(x, k):   return (x & (1 << k)) ≠ 0",
            "set(x, k):    return x | (1 << k)",
            "clear(x, k):  return x & ~(1 << k)",
            "toggle(x, k): return x ^ (1 << k)"
        ]
        return Curriculum.makeLesson(
            id: "bits-and-masks", chapterId: "13", index: 1, total: 3,
            title: "Bits & Masks", subtitle: "A number is a row of switches", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A number is a row of switches",
                    paragraphs: ["Inside the CPU, every integer is a row of `0` / `1` switches worth powers of two (`128, 64, 32, 16, 8, 4, 2, 1`). Here `42 = 32 + 8 + 2`."],
                    lines: [],
                    cards: [Curriculum.kvCard("Decimal 42", rows: [MetricRow(label: "Binary", values: ["0010 1010"], highlighted: true), MetricRow(label: "Sum", values: ["32 + 8 + 2"])])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "x = 42", bits: [0, 0, 1, 0, 1, 0, 1, 0], highlightMask: [false, false, true, false, true, false, true, false])], opLabel: nil, resultLabel: "32 + 8 + 2 = 42")),
                Curriculum.step(2, badge: "MASK", title: "Build a single-bit mask with `1 << k`",
                    paragraphs: ["Shifting `1` left by `2` positions (`1 << 2 = 4`) lights up ONLY bit 2 — a laser pointer aimed at one switch!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Mask", rows: [MetricRow(label: "1 << 2", values: ["0000 0100 (4)"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "1 << 2", bits: [0, 0, 0, 0, 0, 1, 0, 0], highlightMask: [false, false, false, false, false, true, false, false])], opLabel: "SHIFT LEFT 2", resultLabel: "Targets bit 2 (value 4)")),
                Curriculum.step(3, badge: "OR", title: "OR (`|`) turns a switch ON",
                    paragraphs: ["`42 | (1 << 2)` flips bit 2 ON while leaving all 7 other switches untouched → `46`!"],
                    lines: [2],
                    cards: [Curriculum.kvCard("Set bit 2", rows: [MetricRow(label: "42 | 4", values: ["46"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "x = 42", bits: [0, 0, 1, 0, 1, 0, 1, 0]), IsoBitRow(title: "mask", bits: [0, 0, 0, 0, 0, 1, 0, 0], highlightMask: [false, false, false, false, false, true, false, false]), IsoBitRow(title: "x | m", bits: [0, 0, 1, 0, 1, 1, 1, 0], highlightMask: [false, false, false, false, false, true, false, false])], opLabel: "BITWISE OR", resultLabel: "42 | 4 = 46")),
                Curriculum.step(4, badge: "AND", title: "AND (`&`) tests or clears switches",
                    paragraphs: ["`x & mask` keeps ONLY bits that are `1` in BOTH rows. Combining `&` with `~mask` (inverted) turns bit 3 OFF!"],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Clear bit 3", rows: [MetricRow(label: "42 & ~(1<<3)", values: ["34"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "x = 42", bits: [0, 0, 1, 0, 1, 0, 1, 0]), IsoBitRow(title: "~(1<<3)", bits: [1, 1, 1, 1, 0, 1, 1, 1]), IsoBitRow(title: "result", bits: [0, 0, 1, 0, 0, 0, 1, 0], highlightMask: [false, false, true, false, false, false, true, false])], opLabel: "CLEAR BIT 3", resultLabel: "42 − 8 = 34")),
                Curriculum.step(5, badge: "XOR", title: "XOR (`^`) toggles switches",
                    paragraphs: ["XOR outputs `1` where bits **differ**. XORing with `1 << k` flips switch `k` from `0→1` or `1→0` — and doing it twice restores the original!"],
                    lines: [4],
                    cards: [Curriculum.kvCard("Toggle", rows: [MetricRow(label: "x ^ m ^ m", values: ["= x"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "x = 42", bits: [0, 0, 1, 0, 1, 0, 1, 0]), IsoBitRow(title: "toggle", bits: [0, 0, 0, 0, 1, 1, 0, 0]), IsoBitRow(title: "x ^ m", bits: [0, 0, 1, 0, 0, 1, 1, 0], highlightMask: [false, false, false, false, true, true, false, false])], opLabel: "BITWISE XOR", resultLabel: "Flipped bits 2 and 3")),
                Curriculum.step(6, badge: "DONE", title: "64 switches in 1 CPU cycle",
                    paragraphs: ["Bitwise operations update all 64 bits simultaneously inside a single hardware instruction — O(1) at raw silicon speed."],
                    lines: [1, 2, 3, 4],
                    cards: [Curriculum.kvCard("Speed", rows: [MetricRow(label: "Cost", values: ["1 CPU cycle"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "x = 42", bits: [0, 0, 1, 0, 1, 0, 1, 0], highlightMask: [false, false, true, false, true, false, true, false])], opLabel: "O(1) HARDWARE", resultLabel: "Flags, permissions & masks"))
            ]
        )
    }

    private static var bitTricksLesson: Lesson {
        let code = [
            "is_even(x):      (x & 1) == 0",
            "is_pow2(x):      x > 0 and (x & (x - 1)) == 0",
            "clear_lowest(x): x & (x - 1)",
            "single_num(a):   XOR all elements together"
        ]
        return Curriculum.makeLesson(
            id: "bit-tricks", chapterId: "13", index: 2, total: 3,
            title: "Bit Tricks", subtitle: "Every place is worth double", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "SHIFT", title: "Every place is worth double",
                    paragraphs: ["Sliding all switches left (`x << 1`) multiplies by **2**; sliding right (`x >> 1`) divides by **2**!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Shift", rows: [MetricRow(label: "5 << 1", values: ["10 (×2)"], highlighted: true), MetricRow(label: "10 >> 1", values: ["5 (÷2)"])])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "5", bits: [0, 0, 0, 0, 0, 1, 0, 1]), IsoBitRow(title: "5 << 1", bits: [0, 0, 0, 0, 1, 0, 1, 0], highlightMask: [false, false, false, false, true, false, true, false])], opLabel: "× 2", resultLabel: "Left shift doubles the value")),
                Curriculum.step(2, badge: "PARITY", title: "Check even/odd with `x & 1`",
                    paragraphs: ["Every place value except `1` is even! So the rightmost bit alone determines whether a number is odd (`1`) or even (`0`)."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Parity", rows: [MetricRow(label: "13 & 1", values: ["1 (odd)"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "13", bits: [0, 0, 0, 0, 1, 1, 0, 1], highlightMask: [false, false, false, false, false, false, false, true])], opLabel: "LOWEST BIT", resultLabel: "Bit 0 = 1 → odd")),
                Curriculum.step(3, badge: "MAGIC", title: "What does `x - 1` do in binary?",
                    paragraphs: ["Subtracting 1 flips the **lowest `1` bit** to `0` and turns every trailing `0` below it into `1`!"],
                    lines: [3],
                    cards: [Curriculum.kvCard("Borrow cascade", rows: [MetricRow(label: "12", values: ["0000 1100"]), MetricRow(label: "11 (12-1)", values: ["0000 1011"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "12", bits: [0, 0, 0, 0, 1, 1, 0, 0], highlightMask: [false, false, false, false, false, true, false, false]), IsoBitRow(title: "11", bits: [0, 0, 0, 0, 1, 0, 1, 1], highlightMask: [false, false, false, false, false, true, true, true])], opLabel: "x - 1", resultLabel: "Lowest 1 and trailing 0s flip")),
                Curriculum.step(4, badge: "CLEAR", title: "`x & (x - 1)` erases the lowest 1 bit!",
                    paragraphs: ["ANDing `12` (`1100`) with `11` (`1011`) wipes out the lowest set bit (`1000 = 8`) in ONE step! Repeating until `0` counts set bits in O(number of 1s)."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Kernighan's trick", rows: [MetricRow(label: "12 & 11", values: ["8 (1000)"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "12", bits: [0, 0, 0, 0, 1, 1, 0, 0]), IsoBitRow(title: "11", bits: [0, 0, 0, 0, 1, 0, 1, 1]), IsoBitRow(title: "12 & 11", bits: [0, 0, 0, 0, 1, 0, 0, 0], highlightMask: [false, false, false, false, true, false, false, false])], opLabel: "x & (x - 1)", resultLabel: "Lowest 1 bit erased")),
                Curriculum.step(5, badge: "POW 2", title: "Instant power-of-two test",
                    paragraphs: ["A power of two (`8 = 1000`, `16 = 10000`) has **exactly one `1` bit**! So erasing its lowest `1` bit leaves `0`!"],
                    callout: StepCallout(label: "READ IT AS", text: "x & (x - 1) == 0 iff x has at most one 1-bit."),
                    lines: [2],
                    cards: [Curriculum.kvCard("Power of 2?", rows: [MetricRow(label: "16 & 15", values: ["0 → YES!"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "16", bits: [0, 0, 0, 1, 0, 0, 0, 0], highlightMask: [false, false, false, true, false, false, false, false]), IsoBitRow(title: "15", bits: [0, 0, 0, 0, 1, 1, 1, 1])], opLabel: "16 & 15 = 0", resultLabel: "Confirmed power of two!")),
                Curriculum.step(6, badge: "XOR CANCEL", title: "XOR cancels pairs cleanly",
                    paragraphs: ["Because `a ^ a = 0` and `a ^ 0 = a`, XORing `[4, 7, 2, 4, 2]` cancels both `4`s and both `2`s, leaving the lone survivor `7` in O(n) time and **O(1)** space!"],
                    lines: [4],
                    cards: [Curriculum.kvCard("Single number", rows: [MetricRow(label: "4 ^ 7 ^ 2 ^ 4 ^ 2", values: ["= 7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "7", "2", "4", "2"], active: [1], dimmed: [0, 2, 3, 4]), pointers: [IsoPointer("lone survivor", at: 1, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Pairs self-destruct under XOR")),
                Curriculum.step(7, badge: "DONE", title: "Tiny tricks, huge leverage",
                    paragraphs: ["Binary structure lets you replace loops and hash sets with single-instruction arithmetic."],
                    lines: [1, 2, 3, 4],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "All tricks", values: ["O(1) time/space"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "pow2", bits: [0, 0, 1, 0, 0, 0, 0, 0], highlightMask: [false, false, true, false, false, false, false, false])], opLabel: "BITWISE", resultLabel: "Clean binary intuition"))
            ]
        )
    }

    private static var bitsetsLesson: Lesson {
        let code = [
            "union(A, B):        A | B     // 1 cycle!",
            "intersection(A, B): A & B     // 1 cycle!",
            "difference(A, B):   A & ~B    // 1 cycle!",
            "is_subset(A, B):    (A & B) == A"
        ]
        return Curriculum.makeLesson(
            id: "bitsets", chapterId: "13", index: 3, total: 3,
            title: "Bitsets", subtitle: "A set in a single number", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A set in a single number",
                    paragraphs: ["If your universe has ≤ 64 items (`0..7`), pack an entire **Set** into ONE integer: bit `k` is `1` iff item `k` is in the set!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Set A = {1, 3, 4}", rows: [MetricRow(label: "Bitmask", values: ["0001 1010 (26)"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "Set A", bits: [0, 0, 0, 1, 1, 0, 1, 0], highlightMask: [false, false, false, true, true, false, true, false])], opLabel: "{1, 3, 4}", resultLabel: "3 elements in 1 integer")),
                Curriculum.step(2, badge: "UNION", title: "Set union = bitwise OR (`|`)",
                    paragraphs: ["Combine `A = {1, 3, 4}` and `B = {0, 3, 5}` in ONE instruction: `A | B = {0, 1, 3, 4, 5}`!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("A ∪ B", rows: [MetricRow(label: "A | B", values: ["{0, 1, 3, 4, 5}"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "A", bits: [0, 0, 0, 1, 1, 0, 1, 0]), IsoBitRow(title: "B", bits: [0, 0, 1, 0, 1, 0, 0, 1]), IsoBitRow(title: "A | B", bits: [0, 0, 1, 1, 1, 0, 1, 1], highlightMask: [false, false, true, true, true, false, true, true])], opLabel: "UNION (A | B)", resultLabel: "All elements in A or B")),
                Curriculum.step(3, badge: "INTERSECT", title: "Set intersection = bitwise AND (`&`)",
                    paragraphs: ["`A & B` instantly finds what both sets share: `{3}` — 64 comparisons happening in parallel!"],
                    lines: [2],
                    cards: [Curriculum.kvCard("A ∩ B", rows: [MetricRow(label: "A & B", values: ["{3}"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "A", bits: [0, 0, 0, 1, 1, 0, 1, 0]), IsoBitRow(title: "B", bits: [0, 0, 1, 0, 1, 0, 0, 1]), IsoBitRow(title: "A & B", bits: [0, 0, 0, 0, 1, 0, 0, 0], highlightMask: [false, false, false, false, true, false, false, false])], opLabel: "INTERSECT (A & B)", resultLabel: "Shared element: {3}")),
                Curriculum.step(4, badge: "SUBSETS", title: "Iterate all subsets with a plain integer loop",
                    paragraphs: ["`for mask from 0 to (1 << n) - 1:` visits every single subset of `n` items with zero recursion!"],
                    lines: [4],
                    cards: [Curriculum.kvCard("Bitmask DP", rows: [MetricRow(label: "Subsets of n items", values: ["0 .. 2ⁿ - 1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["000", "001", "010", "011", "100", "101", "110", "111"], active: [3, 5, 7]), pointers: [], windowStart: 0, windowEnd: 7, target: nil, caption: "Integers 0..7 enumerate all subsets of 3 items")),
                Curriculum.step(5, badge: "SCALE", title: "64× speedup via word-level parallelism",
                    paragraphs: ["Even for 1,000,000 items, an array of 64-bit words (`BitSet`) intersects two sets **64 bits per cycle** using only 125 KB of RAM!"],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Efficiency", rows: [MetricRow(label: "Speedup", values: ["64× per word"], highlighted: true), MetricRow(label: "Memory", values: ["1 bit / item"])])],
                    scene: .bigOStacks(n: 8, counts: [1, 2, 4, 64], highlightedIndex: 0)),
                Curriculum.step(6, badge: "DONE", title: "Bitmask DP, permissions & database indexes",
                    paragraphs: ["From Unix `rwx` permissions to TSP bitmask DP and roaring bitmaps in search engines, bitsets pack extraordinary speed into tiny memory."],
                    lines: [1, 2, 3, 4],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Union / Intersect / Diff", values: ["O(1) per 64 bits"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "Bitset", bits: [0, 0, 1, 1, 1, 0, 1, 1], highlightMask: [false, false, true, true, true, false, true, true])], opLabel: "64× PARALLEL", resultLabel: "Compact, lightning-fast sets"))
            ]
        )
    }

    // MARK: - 14 · Hard Problems (1 lesson)

    static let hardProblems: [Lesson] = [pVsNpLesson]

    private static var pVsNpLesson: Lesson {
        let code = [
            "// P:  problems we can SOLVE fast (polynomial time)",
            "// NP: problems whose answer we can VERIFY fast",
            "verify_tour(tour, budget):",
            "    return visits_all(tour) and total_cost(tour) ≤ budget",
            "// Famous open question: does P == NP?"
        ]
        return Curriculum.makeLesson(
            id: "p-vs-np", chapterId: "14", index: 1, total: 1,
            title: "P vs NP", subtitle: "A delivery round", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A delivery round",
                    paragraphs: ["Visit every city `A, B, C, D, E` once and return home within a budget of `15` (the **Traveling Salesperson Problem**). Easy to state — notoriously hard to solve!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("TSP (5 cities)", rows: [MetricRow(label: "Budget", values: ["≤ 15"], highlighted: true), MetricRow(label: "Possible tours", values: ["(n-1)!/2 = 12"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .active), IsoGraphNode("B", x: 0.44, y: 0.20), IsoGraphNode("C", x: 0.82, y: 0.30), IsoGraphNode("D", x: 0.78, y: 0.78), IsoGraphNode("E", x: 0.38, y: 0.80)], edges: [IsoGraphEdge("A", "B", weight: "3"), IsoGraphEdge("B", "C", weight: "4"), IsoGraphEdge("C", "D", weight: "2"), IsoGraphEdge("D", "E", weight: "3"), IsoGraphEdge("E", "A", weight: "2"), IsoGraphEdge("A", "C", weight: "7"), IsoGraphEdge("B", "D", weight: "6")], directed: false)),
                Curriculum.step(2, badge: "VERIFY", title: "Checking a tour is effortless (NP)",
                    paragraphs: ["Hand me a candidate tour `A → B → C → D → E → A`. I just add 5 edges: `3 + 4 + 2 + 3 + 2 = 14 ≤ 15` — verified in **O(n)**! That puts TSP inside **NP**."],
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Verification", rows: [MetricRow(label: "Tour cost", values: ["14 ≤ 15 ✓"], highlighted: true), MetricRow(label: "Verify time", values: ["O(n) (fast!)"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .done), IsoGraphNode("B", x: 0.44, y: 0.20, state: .done), IsoGraphNode("C", x: 0.82, y: 0.30, state: .done), IsoGraphNode("D", x: 0.78, y: 0.78, state: .done), IsoGraphNode("E", x: 0.38, y: 0.80, state: .done)], edges: [IsoGraphEdge("A", "B", weight: "3", active: true), IsoGraphEdge("B", "C", weight: "4", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("D", "E", weight: "3", active: true), IsoGraphEdge("E", "A", weight: "2", active: true), IsoGraphEdge("A", "C", weight: "7", dimmed: true), IsoGraphEdge("B", "D", weight: "6", dimmed: true)], directed: false)),
                Curriculum.step(3, badge: "EXPLOSION", title: "Finding the tour explodes",
                    paragraphs: ["For 5 cities there are 12 tours. For 30 cities there are `4 × 10³⁰` tours — no known polynomial-time algorithm can always find the shortest one!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Scale", rows: [MetricRow(label: "5 cities", values: ["12 tours"]), MetricRow(label: "20 cities", values: ["6 × 10¹⁶ tours"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 3)),
                Curriculum.step(4, badge: "NP-COMPLETE", title: "All linked together",
                    paragraphs: ["Hundreds of hard problems — TSP, SAT, Graph Coloring, Knapsack, Scheduling — are **NP-Complete**: a fast solver for ANY ONE of them would immediately solve ALL of them!"],
                    lines: [5],
                    cards: [Curriculum.kvCard("NP-Complete", rows: [MetricRow(label: "Solve 1 fast", values: ["Solves all of NP!"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("SAT", x: 0.50, y: 0.24, state: .active), IsoGraphNode("TSP", x: 0.18, y: 0.68, state: .active), IsoGraphNode("KNAP", x: 0.50, y: 0.78, state: .active), IsoGraphNode("3COL", x: 0.82, y: 0.68, state: .active)], edges: [IsoGraphEdge("SAT", "TSP", active: true), IsoGraphEdge("SAT", "KNAP", active: true), IsoGraphEdge("SAT", "3COL", active: true), IsoGraphEdge("TSP", "KNAP"), IsoGraphEdge("KNAP", "3COL")], directed: false)),
                Curriculum.step(5, badge: "QUESTION", title: "The million-dollar question: P vs NP",
                    paragraphs: ["Every problem in **P** (sorting, shortest paths, MST) is in **NP**. Nobody has proved whether `P ≠ NP` or `P == NP` — though nearly all scientists believe `P ≠ NP`."],
                    callout: StepCallout(label: "NOTICE", text: "Modern encryption relies on some problems being far harder to invert than to verify."),
                    lines: [5],
                    cards: [Curriculum.kvCard("Classes", rows: [MetricRow(label: "P", values: ["Fast to solve"]), MetricRow(label: "NP", values: ["Fast to verify"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["P", "NP", "NP-Hard"], active: [0, 1]), pointers: [IsoPointer("P ⊆ NP", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 1, target: nil, caption: "Does P equal NP? Still unsolved!")),
                Curriculum.step(6, badge: "PRACTICE", title: "Knowing when to stop looking",
                    paragraphs: ["Recognizing an NP-Hard problem saves weeks of chasing an impossible O(n²) exact solver! Switch to **approximations**, **heuristics**, **branch-and-bound**, or **small-n DP** instead."],
                    callout: StepCallout(label: "RULE OF THUMB", text: "You just completed all 86 interactive lessons in Tessera!"),
                    lines: [1, 2, 5],
                    cards: [Curriculum.kvCard("Practical tools", rows: [MetricRow(label: "Exact (small n)", values: ["Backtracking / Bitmask DP"]), MetricRow(label: "Large n", values: ["Approximations / Heuristics"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .done), IsoGraphNode("B", x: 0.44, y: 0.20, state: .done), IsoGraphNode("C", x: 0.82, y: 0.30, state: .done), IsoGraphNode("D", x: 0.78, y: 0.78, state: .done), IsoGraphNode("E", x: 0.38, y: 0.80, state: .done)], edges: [IsoGraphEdge("A", "B", weight: "3", active: true), IsoGraphEdge("B", "C", weight: "4", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("D", "E", weight: "3", active: true), IsoGraphEdge("E", "A", weight: "2", active: true)], directed: false))
            ]
        )
    }
}
