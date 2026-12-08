import Foundation

enum LessonsPart1 {

    // MARK: - 01 · Foundations (4 lessons)

    static let foundations: [Lesson] = [
        bigOLesson,
        memoryLesson,
        recursionLesson,
        divideAndConquerLesson
    ]

    private static var bigOLesson: Lesson {
        let code = [
            "first(a):",
            "    return a[0]",
            "",
            "search(a, x):",
            "    repeat: look at the middle, keep one half",
            "",
            "total(a):",
            "    for each item in a:",
            "        add it on",
            "",
            "any_pair(a):",
            "    for each item in a:",
            "        for each other item in a:",
            "            compare the two"
        ]

        func stepsCard(n: Int, c1: Int, cLog: Int, cLin: Int, cQuad: Int, highlight: Int? = nil) -> StateCard {
            Curriculum.kvCard(
                "Steps taken",
                footer: "Steps for n = \(n) items.",
                rows: [
                    MetricRow(label: "O(1)", subtitle: "constant", values: ["\(c1)"], highlighted: highlight == 0),
                    MetricRow(label: "O(log n)", subtitle: "logarithmic", values: ["\(cLog)"], highlighted: highlight == 1),
                    MetricRow(label: "O(n)", subtitle: "linear", values: ["\(cLin)"], highlighted: highlight == 2),
                    MetricRow(label: "O(n²)", subtitle: "quadratic", values: ["\(cQuad)"], highlighted: highlight == 3)
                ]
            )
        }

        return Curriculum.makeLesson(
            id: "big-o", chapterId: "01", index: 1, total: 4,
            title: "Big-O Notation",
            subtitle: "Count steps, not seconds",
            pseudocode: code,
            steps: [
                Curriculum.step(
                    1, badge: "CONCEPT", title: "Count steps, not seconds",
                    paragraphs: [
                        "How fast is an algorithm? Seconds depend on the machine. So instead we count **steps**, and ask how that count depends on the size of the input, *n*.",
                        "Here are four kinds of algorithm working on 2 items. Each block is one step of work. They look much the same."
                    ],
                    callout: StepCallout(label: "NOTICE", text: "On small inputs almost anything is fast. The differences show when n grows."),
                    lines: [],
                    cards: [stepsCard(n: 2, c1: 1, cLog: 1, cLin: 2, cQuad: 4)],
                    scene: .bigOStacks(n: 2, counts: [1, 1, 2, 4], highlightedIndex: nil)
                ),
                Curriculum.step(
                    2, badge: "GROW", title: "Double the input",
                    paragraphs: [
                        "Double *n* from 2 to 4. The first stack does not move at all. The second gains just one block. The third doubles from 2 to 4.",
                        "The fourth quadruples from 4 to 16. Already the gap is unmistakable."
                    ],
                    lines: [],
                    cards: [stepsCard(n: 4, c1: 1, cLog: 2, cLin: 4, cQuad: 16)],
                    scene: .bigOStacks(n: 4, counts: [1, 2, 4, 16], highlightedIndex: nil)
                ),
                Curriculum.step(
                    3, badge: "GROW", title: "Double it again",
                    paragraphs: [
                        "At *n* = 8, the quadratic stack hits 64 steps while logarithmic work sits at 3. Big-O captures this **growth shape** while ignoring constant multipliers.",
                        "At a million items, linear work takes a million steps; quadratic takes a trillion."
                    ],
                    callout: StepCallout(label: "READ IT AS", text: "“O(n)” is “the work grows in step with n.”"),
                    lines: [],
                    cards: [stepsCard(n: 8, c1: 1, cLog: 3, cLin: 8, cQuad: 64)],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: nil)
                ),
                Curriculum.step(
                    4, badge: "CONSTANT", title: "O(1): constant",
                    paragraphs: [
                        "Reading `a[0]` takes the exact same single step whether the array holds 8 items or 8 million.",
                        "The input size never enters the cost formula."
                    ],
                    lines: [1, 2],
                    cards: [stepsCard(n: 8, c1: 1, cLog: 3, cLin: 8, cQuad: 64, highlight: 0)],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 0)
                ),
                Curriculum.step(
                    5, badge: "LOGARITHMIC", title: "O(log n): logarithmic",
                    paragraphs: [
                        "Every step cuts the remaining problem in half. Doubling *n* only adds **one** extra step.",
                        "That is why binary search can check a billion sorted items in at most 30 looks."
                    ],
                    lines: [4, 5],
                    cards: [stepsCard(n: 8, c1: 1, cLog: 3, cLin: 8, cQuad: 64, highlight: 1)],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 1)
                ),
                Curriculum.step(
                    6, badge: "LINEAR", title: "O(n): linear",
                    paragraphs: [
                        "A single pass visits every item once. Twice as much data means twice as much work.",
                        "Often this is the best possible when you must at least inspect every input."
                    ],
                    lines: [7, 8, 9],
                    cards: [stepsCard(n: 8, c1: 1, cLog: 3, cLin: 8, cQuad: 64, highlight: 2)],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 2)
                ),
                Curriculum.step(
                    7, badge: "QUADRATIC", title: "O(n²): quadratic",
                    paragraphs: [
                        "A loop inside a loop pairs every item with every other item. Multiply *n* by 10 and the work multiplies by 100.",
                        "Recognizing nested-loop bottlenecks is the first step toward faster algorithms."
                    ],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Much of this course is turning an O(n²) idea into O(n) or O(n log n)."),
                    lines: [11, 12, 13, 14],
                    cards: [stepsCard(n: 8, c1: 1, cLog: 3, cLin: 8, cQuad: 64, highlight: 3)],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 3)
                )
            ]
        )
    }

    private static var memoryLesson: Lesson {
        let code = [
            "read(base, index):",
            "    address ← base + index × cell_size",
            "    return memory[address]",
            "",
            "follow(pointer):",
            "    return memory[pointer]"
        ]
        return Curriculum.makeLesson(
            id: "memory", chapterId: "01", index: 2, total: 4,
            title: "Memory & Pointers",
            subtitle: "Numbered cells",
            pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Numbered cells",
                    paragraphs: ["Computer memory is one long row of numbered slots. Every slot has an **address** and holds a small fixed piece of data.", "The machine can jump straight to any address in a single step."],
                    callout: StepCallout(label: "PICTURE IT", text: "Think of numbered lockers along a corridor: knowing the number gets you there immediately."),
                    lines: [],
                    cards: [Curriculum.kvCard("Memory view", rows: [MetricRow(label: "Base address", values: ["100"]), MetricRow(label: "Cell size", values: ["4 bytes"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["12", "45", "7", "99", "23", "8"], indexLabels: ["100", "104", "108", "112", "116", "120"]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Contiguous numbered addresses")),
                Curriculum.step(2, badge: "ADDRESS", title: "Jumping by arithmetic",
                    paragraphs: ["To find item 3, the CPU does not walk past 0, 1, and 2. It computes `100 + 3 × 4 = 112` and lands straight on cell 112."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Address math", rows: [MetricRow(label: "Formula", values: ["100 + 3×4"], highlighted: true), MetricRow(label: "Result", values: ["112 → 99"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["12", "45", "7", "99", "23", "8"], active: [3], indexLabels: ["100", "104", "108", "112", "116", "120"]), pointers: [IsoPointer("addr 112", at: 3, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "O(1) direct jump")),
                Curriculum.step(3, badge: "POINTER", title: "A cell holding an address",
                    paragraphs: ["A **pointer** is just a number stored in one cell that happens to be the address of another cell.", "Following a pointer means reading that number and jumping there."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Pointer", rows: [MetricRow(label: "p holds", values: ["116"], highlighted: true), MetricRow(label: "memory[116]", values: ["23"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["116", "45", "7", "99", "23", "8"], active: [0, 4], indexLabels: ["100", "104", "108", "112", "116", "120"]), pointers: [IsoPointer("p", at: 0, above: false, accent: true), IsoPointer("*p = 23", at: 4, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Cell 100 points to Cell 116")),
                Curriculum.step(4, badge: "INDIRECTION", title: "Two ways to organize data",
                    paragraphs: ["Put items side-by-side and you get **arrays**: instant indexing and cache-friendly sweeps.", "Scatter items anywhere and wire them with pointers and you get **linked structures** and **trees**."],
                    lines: [2, 6],
                    cards: [Curriculum.kvCard("Trade-off", rows: [MetricRow(label: "Contiguous", values: ["Fast index"]), MetricRow(label: "Linked", values: ["Flexible shape"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("12", state: .normal), IsoChainNode("45", state: .active), IsoChainNode("99", state: .normal), IsoChainNode("23", state: .normal)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("head", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(5, badge: "MUTATION", title: "Changing a pointer rewires cheaply",
                    paragraphs: ["Instead of sliding thousands of boxes down a shelf, changing a single pointer redirects the whole chain in O(1) time."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Rewire cost", rows: [MetricRow(label: "Pointer writes", values: ["1"], highlighted: true), MetricRow(label: "Items moved", values: ["0"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("12"), IsoChainNode("45", state: .dimmed), IsoChainNode("99", state: .active), IsoChainNode("23")], links: [IsoChainLink(0, 2, active: true, curved: true), IsoChainLink(2, 3)], pointers: [IsoPointer("skip 45", at: 2, above: true, accent: true)], doubly: false)),
                Curriculum.step(6, badge: "CACHE", title: "Neighbors are faster to read",
                    paragraphs: ["Modern CPUs fetch memory in chunks called **cache lines**. Reading adjacent cells rides along for free; chasing random pointers stalls while waiting for RAM."],
                    callout: StepCallout(label: "NOTICE", text: "Two O(n) algorithms can differ by 10× in practice depending on whether they walk contiguous memory."),
                    lines: [2],
                    cards: [Curriculum.kvCard("Locality", rows: [MetricRow(label: "Sequential scan", values: ["Cache hit"], highlighted: true), MetricRow(label: "Pointer chase", values: ["Cache miss"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["12", "45", "7", "99", "23", "8"], active: [0, 1, 2, 3]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "Loaded together in one cache line")),
                Curriculum.step(7, badge: "SUMMARY", title: "Every data structure is memory layout",
                    paragraphs: ["Every structure in this course — arrays, hash tables, heaps, trees, graphs — is simply a pattern of cells and pointers chosen to make certain operations cheap."],
                    lines: [1, 2, 5, 6],
                    cards: [Curriculum.kvCard("Takeaway", rows: [MetricRow(label: "Direct index", values: ["O(1)"]), MetricRow(label: "Follow pointer", values: ["O(1)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "D", "E", "F"], done: [0, 1, 2, 3, 4, 5]), pointers: [IsoPointer("base", at: 0, above: false, accent: true)], windowStart: 0, windowEnd: 5, target: nil, caption: "Foundation of all data structures"))
            ]
        )
    }

    private static var recursionLesson: Lesson {
        let code = [
            "factorial(n):",
            "    if n ≤ 1:",
            "        return 1",
            "    return n × factorial(n - 1)"
        ]
        return Curriculum.makeLesson(
            id: "recursion", chapterId: "01", index: 3, total: 4,
            title: "Recursion",
            subtitle: "A function that calls itself",
            pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A function that calls itself",
                    paragraphs: ["A recursive function solves a problem by reducing it to a **smaller copy** of the exact same problem.", "To compute `factorial(4)`, we pause and ask for `factorial(3)`."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Call stack", rows: [MetricRow(label: "factorial(4)", values: ["waiting"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("fact(4)", badge: "4×?", state: .active)], floatingItem: nil, topLabel: "ACTIVE", bottomLabel: "CALL STACK")),
                Curriculum.step(2, badge: "PUSH", title: "Stacking unfinished frames",
                    paragraphs: ["Each recursive call gets its own **stack frame** remembering its local `n` and where to return.", "`fact(4)` calls `fact(3)`, which calls `fact(2)`."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Call stack", rows: [MetricRow(label: "Depth", values: ["3 frames"], highlighted: true), MetricRow(label: "Top frame", values: ["fact(2)"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("fact(4)"), IsoBlockItem("fact(3)"), IsoBlockItem("fact(2)", state: .active)], floatingItem: nil, topLabel: "TOP", bottomLabel: "CALL STACK")),
                Curriculum.step(3, badge: "BASE CASE", title: "Hitting the floor",
                    paragraphs: ["Without a stopping condition, recursion runs forever until the stack overflows.", "At `n = 1`, the **base case** answers immediately without making another call: return `1`."],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Always check two things: a clear base case, and every call moves strictly closer to it."),
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Call stack", rows: [MetricRow(label: "fact(1)", values: ["returns 1"], highlighted: true), MetricRow(label: "Max depth", values: ["4 frames"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("fact(4)"), IsoBlockItem("fact(3)"), IsoBlockItem("fact(2)"), IsoBlockItem("fact(1)", badge: "= 1", state: .active)], floatingItem: nil, topLabel: "BASE", bottomLabel: "CALL STACK")),
                Curriculum.step(4, badge: "UNWIND", title: "Returning back up",
                    paragraphs: ["`fact(1)` pops off and hands `1` to `fact(2)`. Now `fact(2)` finishes `2 × 1 = 2` and hands it down."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Unwinding", rows: [MetricRow(label: "fact(2)", values: ["2 × 1 = 2"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("fact(4)"), IsoBlockItem("fact(3)"), IsoBlockItem("fact(2)", badge: "= 2", state: .active)], floatingItem: "1", topLabel: "POP", bottomLabel: "CALL STACK")),
                Curriculum.step(5, badge: "UNWIND", title: "Multiplying on the way down",
                    paragraphs: ["`fact(3)` receives `2`, multiplies `3 × 2 = 6`, and pops off the stack."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Unwinding", rows: [MetricRow(label: "fact(3)", values: ["3 × 2 = 6"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("fact(4)"), IsoBlockItem("fact(3)", badge: "= 6", state: .active)], floatingItem: "2", topLabel: "POP", bottomLabel: "CALL STACK")),
                Curriculum.step(6, badge: "RESULT", title: "Final answer emerges",
                    paragraphs: ["Finally `fact(4)` computes `4 × 6 = 24`. The stack is empty again."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "factorial(4)", values: ["24"], highlighted: true), MetricRow(label: "Stack space", values: ["O(n)"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("fact(4)", badge: "= 24", state: .active)], floatingItem: "6", topLabel: "DONE", bottomLabel: "CALL STACK")),
                Curriculum.step(7, badge: "BRANCHING", title: "Recursion as a tree",
                    paragraphs: ["When a function calls itself **twice** (like Fibonacci or merge sort), the calls form a tree instead of a single chain. Understanding that call tree reveals the time complexity."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Cost", rows: [MetricRow(label: "Linear recursion", values: ["O(n) time"]), MetricRow(label: "2-branch tree", values: ["up to O(2ⁿ)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("f4", label: "f(4)", level: 0, slot: 0.5, state: .active), IsoTreeNode("f3", label: "f(3)", level: 1, slot: 0.28), IsoTreeNode("f2a", label: "f(2)", level: 1, slot: 0.72), IsoTreeNode("f2b", label: "f(2)", level: 2, slot: 0.16), IsoTreeNode("f1a", label: "f(1)", level: 2, slot: 0.40), IsoTreeNode("f1b", label: "f(1)", level: 2, slot: 0.62), IsoTreeNode("f0", label: "f(0)", level: 2, slot: 0.84)], edges: [IsoTreeEdge("f4", "f3", active: true), IsoTreeEdge("f4", "f2a"), IsoTreeEdge("f3", "f2b"), IsoTreeEdge("f3", "f1a"), IsoTreeEdge("f2a", "f1b"), IsoTreeEdge("f2a", "f0")], callout: "Branching call tree"))
            ]
        )
    }

    private static var divideAndConquerLesson: Lesson {
        let code = [
            "solve(problem):",
            "    if problem is tiny:",
            "        return direct_answer(problem)",
            "    left, right ← split(problem)",
            "    a ← solve(left)",
            "    b ← solve(right)",
            "    return combine(a, b)"
        ]
        return Curriculum.makeLesson(
            id: "divide-and-conquer", chapterId: "01", index: 4, total: 4,
            title: "Divide & Conquer",
            subtitle: "Too big to do at once",
            pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Too big to do at once",
                    paragraphs: ["When a problem of size *n* feels unwieldy, cut it cleanly into independent halves.", "This three-part rhythm — **divide, conquer, combine** — powers merge sort, quicksort, and fast multiplication."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Three phases", rows: [MetricRow(label: "1. Divide", values: ["split in half"], highlighted: true), MetricRow(label: "2. Conquer", values: ["solve halves"]), MetricRow(label: "3. Combine", values: ["merge results"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("root", label: "8 items", level: 0, slot: 0.5, state: .active)], edges: [], callout: "Start with full input")),
                Curriculum.step(2, badge: "DIVIDE", title: "Split down the middle",
                    paragraphs: ["Halving an input of size 8 produces two size-4 subproblems. Because they do not overlap, each can be solved completely independently."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Depth 1", rows: [MetricRow(label: "Subproblems", values: ["2"]), MetricRow(label: "Size each", values: ["n / 2"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "8", level: 0, slot: 0.5, state: .done), IsoTreeNode("l", label: "4", level: 1, slot: 0.28, state: .active), IsoTreeNode("ri", label: "4", level: 1, slot: 0.72, state: .active)], edges: [IsoTreeEdge("r", "l", active: true), IsoTreeEdge("r", "ri", active: true)], callout: "Split into two equal halves")),
                Curriculum.step(3, badge: "DIVIDE", title: "Keep splitting until trivial",
                    paragraphs: ["Halving again yields four size-2 pieces, then eight size-1 leaves. How many levels deep? Only `log₂(n)` levels!"],
                    callout: StepCallout(label: "NOTICE", text: "Even a million items only splits 20 times before hitting single elements."),
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Tree depth", rows: [MetricRow(label: "Levels", values: ["log₂(8) = 3"], highlighted: true), MetricRow(label: "Leaf size", values: ["1 item"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "8", level: 0, slot: 0.5), IsoTreeNode("l", label: "4", level: 1, slot: 0.25), IsoTreeNode("ri", label: "4", level: 1, slot: 0.75), IsoTreeNode("ll", label: "2", level: 2, slot: 0.14, state: .active), IsoTreeNode("lr", label: "2", level: 2, slot: 0.36, state: .active), IsoTreeNode("rl", label: "2", level: 2, slot: 0.64, state: .active), IsoTreeNode("rr", label: "2", level: 2, slot: 0.86, state: .active)], edges: [IsoTreeEdge("r", "l"), IsoTreeEdge("r", "ri"), IsoTreeEdge("l", "ll", active: true), IsoTreeEdge("l", "lr", active: true), IsoTreeEdge("ri", "rl", active: true), IsoTreeEdge("ri", "rr", active: true)], callout: "Only log₂(n) levels deep")),
                Curriculum.step(4, badge: "CONQUER", title: "Base cases solve themselves",
                    paragraphs: ["A single item is already sorted, already its own maximum, already its own sum. Zero comparisons needed."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Leaf work", rows: [MetricRow(label: "Base case", values: ["O(1) each"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["7", "2", "9", "4", "1", "8", "3", "5"], active: [0, 1, 2, 3, 4, 5, 6, 7]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "8 trivial size-1 answers")),
                Curriculum.step(5, badge: "COMBINE", title: "Merge pairs back up",
                    paragraphs: ["Now climb back up the tree. Each level combines pairs of solved subproblems into larger solved answers."],
                    lines: [5, 6, 7],
                    cards: [Curriculum.kvCard("Combine step", rows: [MetricRow(label: "Work per level", values: ["O(n)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "7", "4", "9", "1", "8", "3", "5"], active: [0, 1, 2, 3], done: [4, 5, 6, 7]), pointers: [IsoPointer("merge", at: 1, above: true, accent: true)], windowStart: 0, windowEnd: 3, target: nil, caption: "Combining pairs bottom-up")),
                Curriculum.step(6, badge: "ANALYSIS", title: "Why n log n appears everywhere",
                    paragraphs: ["If combining across every level costs *n* work, and there are `log n` levels, total work is simply **levels × work per level = O(n log n)**."],
                    callout: StepCallout(label: "READ IT AS", text: "Divide into halves (log n layers) × linear combine (n work) = O(n log n)."),
                    lines: [7],
                    cards: [Curriculum.kvCard("Total cost", rows: [MetricRow(label: "Levels", values: ["log n"]), MetricRow(label: "Per level", values: ["n"]), MetricRow(label: "Total", values: ["O(n log n)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 24], highlightedIndex: 2)),
                Curriculum.step(7, badge: "DONE", title: "Solved as one whole",
                    paragraphs: ["The final combine returns the full answer. Whenever you can split cleanly and recombine cheaply, divide & conquer turns quadratic brute force into logarithmic speed."],
                    lines: [1, 7],
                    cards: [Curriculum.kvCard("Recurrence", rows: [MetricRow(label: "T(n)", values: ["2T(n/2) + O(n)"], highlighted: true), MetricRow(label: "Solution", values: ["O(n log n)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "3", "4", "5", "7", "8", "9"], done: [0, 1, 2, 3, 4, 5, 6, 7]), pointers: [], windowStart: 0, windowEnd: 7, target: nil, caption: "Complete combined result"))
            ]
        )
    }

    // MARK: - 02 · Arrays & Strings (10 lessons)

    static let arraysAndStrings: [Lesson] = [
        arraysLesson,
        dynamicArraysLesson,
        twoPointersLesson,
        slidingWindowLesson,
        prefixSumsLesson,
        maxSubarrayLesson,
        mergeIntervalsLesson,
        patternMatchingLesson,
        kmpLesson,
        matricesLesson
    ]

    private static var arraysLesson: Lesson {
        let code = [
            "get(a, i): return a[i]          // O(1)",
            "insert(a, i, val):",
            "    shift a[i..end] one slot right",
            "    a[i] ← val                  // O(n)"
        ]
        return Curriculum.makeLesson(
            id: "arrays", chapterId: "02", index: 1, total: 10,
            title: "Arrays", subtitle: "Cells in a row", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Cells in a row",
                    paragraphs: ["An **array** places equal-sized items shoulder to shoulder in contiguous memory.", "Because every slot has the same width, knowing index `i` gives the exact address immediately."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Operations", rows: [MetricRow(label: "Read a[i]", values: ["O(1)"], highlighted: true), MetricRow(label: "Insert middle", values: ["O(n)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["14", "27", "8", "53", "19", "41"]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "6 contiguous cells")),
                Curriculum.step(2, badge: "ACCESS", title: "Instant random access",
                    paragraphs: ["Asking for `a[3]` jumps directly to `53` without touching `14`, `27`, or `8`."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Lookup", rows: [MetricRow(label: "a[3]", values: ["53"], highlighted: true), MetricRow(label: "Steps", values: ["1"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["14", "27", "8", "53", "19", "41"], active: [3]), pointers: [IsoPointer("a[3]", at: 3, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Direct O(1) read")),
                Curriculum.step(3, badge: "INSERT", title: "The cost of squeezing in",
                    paragraphs: ["Want to insert `99` at index 2? Because cells are tightly packed, everything from index 2 onward must **slide right** to open a gap."],
                    callout: StepCallout(label: "NOTICE", text: "Shifting items is why inserting near the front of an array takes O(n) work."),
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Shifting", rows: [MetricRow(label: "Insert at", values: ["index 2"]), MetricRow(label: "Items shifted", values: ["4"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["14", "27", "", "8", "53", "19", "41"], active: [3, 4, 5, 6], empty: [2]), pointers: [IsoPointer("gap", at: 2, above: true, accent: true)], windowStart: 3, windowEnd: 6, target: "99", caption: "Shift right to make space")),
                Curriculum.step(4, badge: "WRITE", title: "Drop the value in",
                    paragraphs: ["Once the gap is open, writing `a[2] ← 99` is a single step."],
                    lines: [4],
                    cards: [Curriculum.kvCard("After insert", rows: [MetricRow(label: "a[2]", values: ["99"], highlighted: true), MetricRow(label: "Length", values: ["7"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["14", "27", "99", "8", "53", "19", "41"], active: [2]), pointers: [IsoPointer("written", at: 2, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "99 placed at index 2")),
                Curriculum.step(5, badge: "DELETE", title: "Deleting leaves a hole to close",
                    paragraphs: ["Removing an item in the middle reverses the dance: every item to its right shifts one slot left to keep the row unbroken."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Delete cost", rows: [MetricRow(label: "Middle", values: ["O(n)"], highlighted: true), MetricRow(label: "End", values: ["O(1)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["14", "27", "8", "53", "19", "41"], active: [2, 3, 4, 5]), pointers: [IsoPointer("shift ←", at: 2, above: false, accent: true)], windowStart: 2, windowEnd: 5, target: nil, caption: "Close gap after deletion")),
                Curriculum.step(6, badge: "SUMMARY", title: "Know the array contract",
                    paragraphs: ["Arrays shine at fast indexed reads, end appends, and linear sweeps. Avoid frequent inserts or deletes at the front."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Index / Append", values: ["O(1)"], highlighted: true), MetricRow(label: "Insert / Delete", values: ["O(n)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["14", "27", "8", "53", "19", "41"], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Fast reads, tight memory"))
            ]
        )
    }

    private static var dynamicArraysLesson: Lesson {
        let code = [
            "append(a, x):",
            "    if size == capacity:",
            "        allocate new array of size 2 × capacity",
            "        copy old items over",
            "    a[size] ← x",
            "    size ← size + 1"
        ]
        return Curriculum.makeLesson(
            id: "dynamic-arrays", chapterId: "02", index: 2, total: 10,
            title: "Dynamic Arrays", subtitle: "A fixed number of cells", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A fixed number of cells",
                    paragraphs: ["Raw arrays have a fixed capacity set at allocation. Dynamic arrays (`Array`, `vector`, `list`) hide that limit by allocating **spare room** at the end."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Buffer state", rows: [MetricRow(label: "Size", values: ["2"]), MetricRow(label: "Capacity", values: ["4"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "", ""], empty: [2, 3]), pointers: [IsoPointer("size=2", at: 2, above: false, accent: true)], windowStart: 0, windowEnd: 1, target: nil, caption: "2 used, 2 spare slots")),
                Curriculum.step(2, badge: "APPEND", title: "Cheap appends while room lasts",
                    paragraphs: ["Appending `C` and `D` drops straight into the spare slots in O(1) time. No shifting, no copying."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Buffer state", rows: [MetricRow(label: "Size", values: ["4"]), MetricRow(label: "Capacity", values: ["4"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "D"], active: [2, 3]), pointers: [IsoPointer("FULL", at: 3, above: true, accent: true)], windowStart: 0, windowEnd: 3, target: nil, caption: "Capacity reached")),
                Curriculum.step(3, badge: "OVERFLOW", title: "Out of room!",
                    paragraphs: ["Now `E` arrives, and the shelf is full. Adjacent memory might already belong to something else, so we cannot just extend in place."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Trigger", rows: [MetricRow(label: "size == capacity", values: ["true"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "D"], dimmed: [0, 1, 2, 3]), pointers: [], windowStart: nil, windowEnd: nil, target: "E", caption: "Need a bigger shelf")),
                Curriculum.step(4, badge: "GROW", title: "Double the capacity",
                    paragraphs: ["We allocate a brand-new array of **twice** the size (capacity 8) and copy `A, B, C, D` into it."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Resize", rows: [MetricRow(label: "New capacity", values: ["8"], highlighted: true), MetricRow(label: "Items copied", values: ["4"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "D", "", "", "", ""], active: [0, 1, 2, 3], empty: [4, 5, 6, 7]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "Copied into 2× buffer")),
                Curriculum.step(5, badge: "APPEND", title: "Write the new item",
                    paragraphs: ["Now `E` lands cleanly at index 4, with three brand-new free slots waiting behind it."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Buffer state", rows: [MetricRow(label: "Size", values: ["5"]), MetricRow(label: "Capacity", values: ["8"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "D", "E", "", "", ""], active: [4], empty: [5, 6, 7]), pointers: [IsoPointer("E", at: 4, above: true, accent: true)], windowStart: 0, windowEnd: 4, target: nil, caption: "3 spare slots remain")),
                Curriculum.step(6, badge: "AMORTIZED", title: "Why doubling averages O(1)",
                    paragraphs: ["Copying 4 items bought 4 cheap appends; copying 8 buys 8 more. Across *n* appends, total copies are `1 + 2 + 4 + ... + n < 2n`."],
                    callout: StepCallout(label: "NOTICE", text: "Growing by +1 each time would cost O(n²). Multiplying by 2 keeps average append at O(1)!"),
                    lines: [3],
                    cards: [Curriculum.kvCard("Amortized math", rows: [MetricRow(label: "Copies over n appends", values: ["< 2n"]), MetricRow(label: "Average append", values: ["O(1)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 2, 8, 64], highlightedIndex: 0)),
                Curriculum.step(7, badge: "DONE", title: "Best of both worlds",
                    paragraphs: ["Dynamic arrays give O(1) indexed access AND amortized O(1) appends — the default workhorse collection in almost every language."],
                    lines: [1, 5, 6],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Index", values: ["O(1)"]), MetricRow(label: "Append", values: ["O(1) amortized"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "D", "E", "F", "G", ""], done: [0, 1, 2, 3, 4, 5, 6], empty: [7]), pointers: [], windowStart: 0, windowEnd: 6, target: nil, caption: "Ready to scale"))
            ]
        )
    }

    private static var twoPointersLesson: Lesson {
        let code = [
            "two_sum_sorted(a, target):",
            "    L ← 0, R ← length(a) - 1",
            "    while L < R:",
            "        sum ← a[L] + a[R]",
            "        if sum == target: return (L, R)",
            "        if sum < target: L ← L + 1",
            "        else:            R ← R - 1"
        ]
        return Curriculum.makeLesson(
            id: "two-pointers", chapterId: "02", index: 3, total: 10,
            title: "Two Pointers", subtitle: "A sorted row", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A sorted row",
                    paragraphs: ["Find two numbers in a sorted array that sum to `16`. Checking every pair takes O(n²). Because the row is **sorted**, we can place one finger at each end."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Target sum: 16", rows: [MetricRow(label: "L + R", values: ["2 + 19 = 21"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "7", "9", "12", "19"], active: [0, 5]), pointers: [IsoPointer("L", at: 0, above: false, accent: true), IsoPointer("R", at: 5, above: false, accent: true)], windowStart: 0, windowEnd: 5, target: "16", caption: "2 + 19 = 21 (too big)")),
                Curriculum.step(2, badge: "STEP", title: "Too big? Shrink from the right",
                    paragraphs: ["`2 + 19 = 21` is already larger than `16`. Pairing `19` with anything larger than `2` will only be bigger — so `19` is eliminated in one step!"],
                    lines: [4, 7],
                    cards: [Curriculum.kvCard("Move R ←", rows: [MetricRow(label: "2 + 12", values: ["14 < 16"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "7", "9", "12", "19"], active: [0, 4], dimmed: [5]), pointers: [IsoPointer("L", at: 0, above: false, accent: true), IsoPointer("R", at: 4, above: false, accent: true)], windowStart: 0, windowEnd: 4, target: "16", caption: "2 + 12 = 14 (too small)")),
                Curriculum.step(3, badge: "STEP", title: "Too small? Grow from the left",
                    paragraphs: ["`2 + 12 = 14` is too small. Pairing `2` with anything left of `12` will be even smaller. Eliminate `2` by nudging `L` right."],
                    lines: [4, 6],
                    cards: [Curriculum.kvCard("Move L →", rows: [MetricRow(label: "4 + 12", values: ["16 == 16"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "7", "9", "12", "19"], active: [1, 4], dimmed: [0, 5]), pointers: [IsoPointer("L", at: 1, above: false, accent: true), IsoPointer("R", at: 4, above: false, accent: true)], windowStart: 1, windowEnd: 4, target: "16", caption: "4 + 12 = 16 — Match!")),
                Curriculum.step(4, badge: "FOUND", title: "Pair found in 3 checks",
                    paragraphs: ["`a[1] + a[4] = 4 + 12 = 16`. We never re-checked a single discarded element."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "Indices", values: ["(1, 4)"], highlighted: true), MetricRow(label: "Checks", values: ["3 of 15 pairs"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "7", "9", "12", "19"], active: [1, 4], dimmed: [0, 2, 3, 5]), pointers: [IsoPointer("4", at: 1, above: true, accent: true), IsoPointer("12", at: 4, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: "16", caption: "4 + 12 = 16")),
                Curriculum.step(5, badge: "INVARIANT", title: "Why we never miss the answer",
                    paragraphs: ["Each pointer move discards an entire row or column of the pair table that is mathematically guaranteed not to contain the target."],
                    callout: StepCallout(label: "NOTICE", text: "Because L only moves right and R only moves left, they cross in at most n steps."),
                    lines: [3, 6, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n)"], highlighted: true), MetricRow(label: "Extra space", values: ["O(1)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "7", "9", "12", "19"], dimmed: [0, 5], done: [1, 4]), pointers: [IsoPointer("L →", at: 1, above: false, accent: false), IsoPointer("← R", at: 4, above: false, accent: false)], windowStart: 1, windowEnd: 4, target: nil, caption: "Converging inward")),
                Curriculum.step(6, badge: "PATTERN", title: "Where else two pointers shine",
                    paragraphs: ["Palindrome checks, container with most water, removing duplicates in-place, and partitioning arrays all use this same O(n) pointer dance."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Speedup", rows: [MetricRow(label: "Brute force", values: ["O(n²)"]), MetricRow(label: "Two pointers", values: ["O(n)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "7", "9", "12", "19"], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Linear time, zero extra memory"))
            ]
        )
    }

    private static var slidingWindowLesson: Lesson {
        let code = [
            "max_window(a, k):",
            "    sum ← sum of first k items",
            "    best ← sum",
            "    for i from k to length(a) - 1:",
            "        sum ← sum - a[i - k] + a[i]",
            "        best ← max(best, sum)",
            "    return best"
        ]
        return Curriculum.makeLesson(
            id: "sliding-window", chapterId: "02", index: 4, total: 10,
            title: "Sliding Window", subtitle: "Best run of three", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Best run of three",
                    paragraphs: ["Find the largest sum of any **3 adjacent numbers**. Re-adding all 3 numbers at every start position wastes work on overlapping items."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Window sum", rows: [MetricRow(label: "Current [4, 2, 7]", values: ["13"], highlighted: true), MetricRow(label: "Best so far", values: ["13"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "1", "8", "3"]), pointers: [], windowStart: 0, windowEnd: 2, target: nil, caption: "4 + 2 + 7 = 13")),
                Curriculum.step(2, badge: "OVERLAP", title: "Notice what stays inside",
                    paragraphs: ["When the window shifts one step right, `2` and `7` stay inside. Only `4` leaves the back and `1` enters the front."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Window delta", rows: [MetricRow(label: "Leaves", values: ["- 4"]), MetricRow(label: "Enters", values: ["+ 1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "1", "8", "3"], active: [1, 2, 3], dimmed: [0]), pointers: [IsoPointer("-4", at: 0, above: true, accent: false), IsoPointer("+1", at: 3, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: nil, caption: "2 and 7 overlap")),
                Curriculum.step(3, badge: "SLIDE", title: "Subtract the tail, add the head",
                    paragraphs: ["Instead of summing from scratch, compute `13 − 4 + 1 = 10` in just two arithmetic ops — no matter whether the window is width 3 or width 30,000!"],
                    callout: StepCallout(label: "NOTICE", text: "Each slide costs O(1) regardless of window size k."),
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Window sum", rows: [MetricRow(label: "13 − 4 + 1", values: ["10"], highlighted: true), MetricRow(label: "Best so far", values: ["13"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "1", "8", "3"], active: [1, 2, 3], dimmed: [0]), pointers: [], windowStart: 1, windowEnd: 3, target: nil, caption: "Window sum = 10")),
                Curriculum.step(4, badge: "SLIDE", title: "Slide to a new best",
                    paragraphs: ["Slide right again: drop `2`, bring in `8`. `10 − 2 + 8 = 16`, beating our previous best of `13`!"],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Window sum", rows: [MetricRow(label: "10 − 2 + 8", values: ["16"], highlighted: true), MetricRow(label: "Best so far", values: ["16"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "1", "8", "3"], active: [2, 3, 4], dimmed: [0, 1]), pointers: [IsoPointer("NEW BEST", at: 3, above: true, accent: true)], windowStart: 2, windowEnd: 4, target: nil, caption: "7 + 1 + 8 = 16")),
                Curriculum.step(5, badge: "SLIDE", title: "Last window",
                    paragraphs: ["Drop `7`, add `3`: `16 − 7 + 3 = 12`. Still smaller than `16`, so `best` stays `16`."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Window sum", rows: [MetricRow(label: "16 − 7 + 3", values: ["12"]), MetricRow(label: "Best so far", values: ["16"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "1", "8", "3"], active: [3, 4, 5], dimmed: [0, 1, 2]), pointers: [], windowStart: 3, windowEnd: 5, target: nil, caption: "1 + 8 + 3 = 12")),
                Curriculum.step(6, badge: "DONE", title: "O(n × k) collapses to O(n)",
                    paragraphs: ["Every element enters the window once and leaves once. Fixed and variable-size sliding windows solve dozens of substring and subarray problems in linear time."],
                    lines: [7],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "Best run of 3", values: ["16"], highlighted: true), MetricRow(label: "Total time", values: ["O(n)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "1", "8", "3"], active: [2, 3, 4], dimmed: [0, 1, 5]), pointers: [], windowStart: 2, windowEnd: 4, target: nil, caption: "Winner: [7, 1, 8] = 16"))
            ]
        )
    }

    private static var prefixSumsLesson: Lesson {
        let code = [
            "build_prefix(a):",
            "    P[0] ← 0",
            "    for i from 0 to n - 1:",
            "        P[i + 1] ← P[i] + a[i]",
            "",
            "range_sum(L, R):",
            "    return P[R + 1] - P[L]"
        ]
        return Curriculum.makeLesson(
            id: "prefix-sums", chapterId: "02", index: 5, total: 10,
            title: "Prefix Sums", subtitle: "Adding up a stretch", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Adding up a stretch",
                    paragraphs: ["Suppose you need to answer thousands of range sum queries like `sum(2..4)` on a fixed array. Adding elements each time takes O(n) per query."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Input array", rows: [MetricRow(label: "Query sum(2..4)", values: ["?"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "4", "2", "5"]), pointers: [], windowStart: 2, windowEnd: 4, target: nil, caption: "Want sum of indices 2..4")),
                Curriculum.step(2, badge: "PRECOMPUTE", title: "Keep a running total",
                    paragraphs: ["Walk the array once and store the cumulative total up to every boundary in `P`: `[0, 3, 4, 8, 10, 15]`."],
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Prefix array P", rows: [MetricRow(label: "Build cost", values: ["O(n)"], highlighted: true), MetricRow(label: "P", values: ["0, 3, 4, 8, 10, 15"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "3", "4", "8", "10", "15"], active: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Running totals P[0..5]")),
                Curriculum.step(3, badge: "QUERY", title: "Take the whole prefix up to R",
                    paragraphs: ["`P[5] = 15` is the sum of indices `0..4`. That includes our target `2..4` plus an unwanted head `0..1`."],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Query sum(2..4)", rows: [MetricRow(label: "P[5]", values: ["15"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "3", "4", "8", "10", "15"], active: [5]), pointers: [IsoPointer("P[5]=15", at: 5, above: true, accent: true)], windowStart: 0, windowEnd: 5, target: nil, caption: "Everything up to index 4")),
                Curriculum.step(4, badge: "SUBTRACT", title: "Chop off the unwanted head",
                    paragraphs: ["`P[2] = 4` is the exact sum of the unwanted head `0..1`. Subtracting leaves only the stretch `2..4`!"],
                    callout: StepCallout(label: "READ IT AS", text: "sum(L..R) = P[R + 1] − P[L]. One subtraction answers any range!"),
                    lines: [7],
                    cards: [Curriculum.kvCard("One subtraction", rows: [MetricRow(label: "P[5] − P[2]", values: ["15 − 4 = 11"], highlighted: true), MetricRow(label: "Check 4+2+5", values: ["11"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "3", "4", "8", "10", "15"], active: [2, 5], dimmed: [0, 1]), pointers: [IsoPointer("P[2]=4", at: 2, above: true, accent: false), IsoPointer("P[5]=15", at: 5, above: true, accent: true)], windowStart: 2, windowEnd: 5, target: nil, caption: "15 − 4 = 11")),
                Curriculum.step(5, badge: "SPEED", title: "O(1) queries forever",
                    paragraphs: ["Whether the range spans 3 items or 3 million items, answering takes a single subtraction."],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Build", values: ["O(n)"]), MetricRow(label: "Each query", values: ["O(1)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "1", "4", "2", "5"], active: [2, 3, 4], dimmed: [0, 1]), pointers: [], windowStart: 2, windowEnd: 4, target: nil, caption: "Answered in 1 step")),
                Curriculum.step(6, badge: "TRADE-OFF", title: "When values change",
                    paragraphs: ["Prefix sums assume the array is static. If entries update frequently, **Segment Trees** (Chapter 06) give O(log n) updates and queries."],
                    lines: [4, 7],
                    cards: [Curriculum.kvCard("Best for", rows: [MetricRow(label: "Static ranges", values: ["Prefix Sums"], highlighted: true), MetricRow(label: "Mutable ranges", values: ["Segment Trees"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "3", "4", "8", "10", "15"], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Precompute once, query in O(1)"))
            ]
        )
    }

    private static var maxSubarrayLesson: Lesson {
        let code = [
            "kadane(a):",
            "    cur ← a[0], best ← a[0]",
            "    for x in a[1..]:",
            "        cur ← max(x, cur + x)",
            "        best ← max(best, cur)",
            "    return best"
        ]
        return Curriculum.makeLesson(
            id: "maximum-subarray", chapterId: "02", index: 6, total: 10,
            title: "Maximum Subarray", subtitle: "The best stretch", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "The best stretch",
                    paragraphs: ["Given positive and negative numbers, find the contiguous stretch with the **largest sum** (Kadane’s algorithm)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Kadane state", rows: [MetricRow(label: "Current sum", values: ["-2"]), MetricRow(label: "Best sum", values: ["-2"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["-2", "3", "-1", "5", "-4", "2"], active: [0]), pointers: [IsoPointer("cur=-2", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 0, target: nil, caption: "Start at -2")),
                Curriculum.step(2, badge: "RESET", title: "Drop negative baggage",
                    paragraphs: ["At `3`, extending `-2 + 3 = 1` is worse than starting fresh at `3`. Whenever the running total is negative, **throw it away**!"],
                    callout: StepCallout(label: "NOTICE", text: "A negative prefix can never help anything that comes after it."),
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Kadane state", rows: [MetricRow(label: "max(3, -2+3)", values: ["3"], highlighted: true), MetricRow(label: "Best sum", values: ["3"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["-2", "3", "-1", "5", "-4", "2"], active: [1], dimmed: [0]), pointers: [IsoPointer("fresh!", at: 1, above: true, accent: true)], windowStart: 1, windowEnd: 1, target: nil, caption: "Restart at 3")),
                Curriculum.step(3, badge: "EXTEND", title: "Dip, but stay positive",
                    paragraphs: ["At `-1`, `3 + (-1) = 2`. That is still positive, so keep the stretch alive in case a big number follows."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Kadane state", rows: [MetricRow(label: "Current sum", values: ["2"]), MetricRow(label: "Best sum", values: ["3"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["-2", "3", "-1", "5", "-4", "2"], active: [1, 2], dimmed: [0]), pointers: [IsoPointer("cur=2", at: 2, above: true, accent: false)], windowStart: 1, windowEnd: 2, target: nil, caption: "3 + (-1) = 2")),
                Curriculum.step(4, badge: "PEAK", title: "Patience pays off",
                    paragraphs: ["`5` arrives! Adding it to our surviving `2` yields `7` — a brand-new peak!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Kadane state", rows: [MetricRow(label: "Current sum", values: ["7"], highlighted: true), MetricRow(label: "Best sum", values: ["7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["-2", "3", "-1", "5", "-4", "2"], active: [1, 2, 3], dimmed: [0]), pointers: [IsoPointer("BEST 7", at: 3, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: nil, caption: "[3, -1, 5] = 7")),
                Curriculum.step(5, badge: "CONTINUE", title: "Finish the scan",
                    paragraphs: ["`-4` drops `cur` to `3`, and `2` lifts it to `5`. Neither beats `7`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Kadane state", rows: [MetricRow(label: "Current sum", values: ["5"]), MetricRow(label: "Best sum", values: ["7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["-2", "3", "-1", "5", "-4", "2"], active: [5], dimmed: [0], done: [1, 2, 3]), pointers: [], windowStart: 1, windowEnd: 5, target: nil, caption: "Scan complete")),
                Curriculum.step(6, badge: "DONE", title: "One pass, two variables",
                    paragraphs: ["Kadane’s algorithm finds the optimal subarray in **O(n)** time and **O(1)** space."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "Best subarray", values: ["[3, -1, 5]"]), MetricRow(label: "Sum", values: ["7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["-2", "3", "-1", "5", "-4", "2"], active: [1, 2, 3], dimmed: [0, 4, 5]), pointers: [], windowStart: 1, windowEnd: 3, target: nil, caption: "Maximum sum = 7"))
            ]
        )
    }

    private static var mergeIntervalsLesson: Lesson {
        let code = [
            "merge(intervals):",
            "    sort intervals by start time",
            "    out ← [intervals[0]]",
            "    for [s, e] in intervals[1..]:",
            "        if s ≤ out.last.end:",
            "            out.last.end ← max(out.last.end, e)",
            "        else: out.append([s, e])"
        ]
        return Curriculum.makeLesson(
            id: "merge-intervals", chapterId: "02", index: 7, total: 10,
            title: "Merge Intervals", subtitle: "Overlapping stretches", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Overlapping stretches",
                    paragraphs: ["Given busy time blocks in arbitrary order, collapse any overlapping stretches into clean disjoint ranges."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Input", rows: [MetricRow(label: "Intervals", values: ["[6,8]", "[1,4]", "[3,6]", "[9,11]"])])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "6–8", start: 6, end: 8, lane: 0, state: .normal), IsoIntervalBar(label: "1–4", start: 1, end: 4, lane: 1, state: .normal), IsoIntervalBar(label: "3–6", start: 3, end: 6, lane: 2, state: .normal), IsoIntervalBar(label: "9–11", start: 9, end: 11, lane: 3, state: .normal)], maxTick: 12, sweepX: nil)),
                Curriculum.step(2, badge: "SORT", title: "Sort by start time",
                    paragraphs: ["Sorting by start time puts every potential overlap **right next to** the interval it can touch."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Sorted order", rows: [MetricRow(label: "Order", values: ["[1,4], [3,6], [6,8], [9,11]"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "1–4", start: 1, end: 4, lane: 0, state: .active), IsoIntervalBar(label: "3–6", start: 3, end: 6, lane: 1, state: .normal), IsoIntervalBar(label: "6–8", start: 6, end: 8, lane: 2, state: .normal), IsoIntervalBar(label: "9–11", start: 9, end: 11, lane: 3, state: .normal)], maxTick: 12, sweepX: 1)),
                Curriculum.step(3, badge: "MERGE", title: "Overlap detected: [1,4] + [3,6]",
                    paragraphs: ["`3 ≤ 4`, so `[3,6]` overlaps `[1,4]`. Extend the active block’s end to `max(4, 6) = 6`."],
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("Output", rows: [MetricRow(label: "Merged", values: ["[1, 6]"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "1–6", start: 1, end: 6, lane: 0, state: .active), IsoIntervalBar(label: "6–8", start: 6, end: 8, lane: 1, state: .normal), IsoIntervalBar(label: "9–11", start: 9, end: 11, lane: 2, state: .normal)], maxTick: 12, sweepX: 4)),
                Curriculum.step(4, badge: "MERGE", title: "Touching edges merge too",
                    paragraphs: ["`[6,8]` starts at `6 ≤ 6`, so it fuses right onto `[1,6]` to form `[1,8]`."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Output", rows: [MetricRow(label: "Merged", values: ["[1, 8]"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "1–8", start: 1, end: 8, lane: 0, state: .active), IsoIntervalBar(label: "9–11", start: 9, end: 11, lane: 1, state: .normal)], maxTick: 12, sweepX: 6)),
                Curriculum.step(5, badge: "GAP", title: "A gap starts a new block",
                    paragraphs: ["`9 > 8`, so `[9,11]` does not touch `[1,8]`. Commit `[1,8]` and start a fresh block `[9,11]`."],
                    lines: [7],
                    cards: [Curriculum.kvCard("Output", rows: [MetricRow(label: "Result", values: ["[1, 8]", "[9, 11]"], highlighted: true)])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "1–8", start: 1, end: 8, lane: 0, state: .done), IsoIntervalBar(label: "9–11", start: 9, end: 11, lane: 1, state: .active)], maxTick: 12, sweepX: 9)),
                Curriculum.step(6, badge: "DONE", title: "Sorting does the heavy lifting",
                    paragraphs: ["Sorting takes **O(n log n)**; the merge sweep itself is a single **O(n)** pass."],
                    lines: [2, 5, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Sort", values: ["O(n log n)"], highlighted: true), MetricRow(label: "Sweep", values: ["O(n)"])])],
                    scene: .intervalTimeline(intervals: [IsoIntervalBar(label: "1–8", start: 1, end: 8, lane: 0, state: .active), IsoIntervalBar(label: "9–11", start: 9, end: 11, lane: 0, state: .active)], maxTick: 12, sweepX: nil))
            ]
        )
    }

    private static var patternMatchingLesson: Lesson {
        let code = [
            "find(text, pat):",
            "    for i from 0 to n - m:",
            "        for j from 0 to m - 1:",
            "            if text[i + j] ≠ pat[j]: break",
            "        if all m matched: return i"
        ]
        return Curriculum.makeLesson(
            id: "pattern-matching", chapterId: "02", index: 8, total: 10,
            title: "Pattern Matching", subtitle: "Find one string in another", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Find one string in another",
                    paragraphs: ["We want to locate pattern `\"ABA\"` inside `\"AABABA\"`. The simplest approach slides the pattern one character at a time and compares left-to-right."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Search", rows: [MetricRow(label: "Pattern", values: ["A B A"], highlighted: true), MetricRow(label: "Offset i", values: ["0"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "A", "B", "A", "B", "A"], active: [0, 1]), pointers: [IsoPointer("i=0", at: 0, above: false, accent: true)], windowStart: 0, windowEnd: 2, target: "ABA", caption: "Compare AAB vs ABA")),
                Curriculum.step(2, badge: "MISMATCH", title: "Mismatch at index 1",
                    paragraphs: ["`text[0] == 'A'` matches, but `text[1] == 'A' ≠ 'B'`. Break out early and slide to `i = 1`."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Offset i = 0", rows: [MetricRow(label: "Status", values: ["Mismatch at j=1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "A", "B", "A", "B", "A"], active: [1], done: [0]), pointers: [IsoPointer("A≠B", at: 1, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: "ABA", caption: "Slide pattern right by 1")),
                Curriculum.step(3, badge: "STEP", title: "Try offset i = 1",
                    paragraphs: ["At `i = 1`, we compare `\"ABA\"` against `text[1..3] = \"ABA\"`: first `'A'` matches!"],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Offset i = 1", rows: [MetricRow(label: "Matched", values: ["1 / 3"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "A", "B", "A", "B", "A"], active: [1], dimmed: [0]), pointers: [IsoPointer("i=1", at: 1, above: false, accent: true)], windowStart: 1, windowEnd: 3, target: "ABA", caption: "j=0: A == A")),
                Curriculum.step(4, badge: "STEP", title: "All characters line up",
                    paragraphs: ["`j = 1`: `'B' == 'B'`. `j = 2`: `'A' == 'A'`. Every character matched!"],
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Match found", rows: [MetricRow(label: "Index", values: ["1"], highlighted: true), MetricRow(label: "Matched", values: ["3 / 3"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "A", "B", "A", "B", "A"], active: [1, 2, 3], dimmed: [0]), pointers: [IsoPointer("FOUND", at: 1, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: "ABA", caption: "Found ABA at index 1")),
                Curriculum.step(5, badge: "WORST CASE", title: "The repetitive trap",
                    paragraphs: ["Searching `\"AAAAB\"` in `\"AAAAAAAAAB\"` matches 4 characters every time before failing on the 5th, sliding back again and again — **O(n × m)** work."],
                    callout: StepCallout(label: "NOTICE", text: "We keep re-reading characters we already know! KMP fixes this in the next lesson."),
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Worst case", values: ["O(n · m)"], highlighted: true), MetricRow(label: "Space", values: ["O(1)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "A", "A", "A", "A", "B"], active: [0, 1, 2, 3]), pointers: [IsoPointer("re-read!", at: 1, above: true, accent: true)], windowStart: 0, windowEnd: 4, target: "AAAAB", caption: "Redundant backtracking")),
                Curriculum.step(6, badge: "NEXT", title: "Remember what you already saw",
                    paragraphs: ["If we precompute how the pattern overlaps with itself, we never have to step backward in the text."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Next step", rows: [MetricRow(label: "Naive", values: ["O(n · m)"]), MetricRow(label: "KMP", values: ["O(n + m)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "A", "B", "A", "B", "A"], done: [1, 2, 3]), pointers: [], windowStart: 1, windowEnd: 3, target: nil, caption: "Ready for KMP"))
            ]
        )
    }

    private static var kmpLesson: Lesson {
        let code = [
            "kmp(text, pat):",
            "    lps ← longest_prefix_suffix(pat)",
            "    i ← 0, j ← 0",
            "    while i < n:",
            "        if text[i] == pat[j]: i++, j++",
            "        else if j > 0: j ← lps[j - 1]",
            "        else:          i ← i + 1"
        ]
        return Curriculum.makeLesson(
            id: "kmp", chapterId: "02", index: 9, total: 10,
            title: "KMP Search", subtitle: "Never look twice", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Never look twice",
                    paragraphs: ["Knuth–Morris–Pratt (KMP) scans the text with a pointer `i` that **never moves backward**. On a mismatch, it uses a tiny fallback table `lps` to jump `j` smartly."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("LPS table for ABABC", rows: [MetricRow(label: "Pattern", values: ["A B A B C"]), MetricRow(label: "lps", values: ["0 0 1 2 0"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "A", "B", "C"], active: [2, 3]), pointers: [IsoPointer("lps=2", at: 3, above: true, accent: true)], windowStart: 0, windowEnd: 3, target: nil, caption: "Prefix 'AB' = Suffix 'AB'")),
                Curriculum.step(2, badge: "MATCH", title: "Advance together",
                    paragraphs: ["Matching `ABAB` in `ABABABAC`: both `i` and `j` walk forward cleanly through four characters."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Pointers", rows: [MetricRow(label: "i (text)", values: ["4"]), MetricRow(label: "j (pattern)", values: ["4"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "A", "B", "A", "B", "C"], active: [0, 1, 2, 3]), pointers: [IsoPointer("i=4", at: 4, above: false, accent: true)], windowStart: 0, windowEnd: 3, target: "ABABC", caption: "Matched ABAB so far")),
                Curriculum.step(3, badge: "FALLBACK", title: "Mismatch — jump j, not i!",
                    paragraphs: ["`text[4] = 'A'` does not match `pat[4] = 'C'`. Instead of resetting `i` to 1, `lps[3] = 2` tells us the last two chars `\"AB\"` already match the start of the pattern!"],
                    callout: StepCallout(label: "NOTICE", text: "We jump j from 4 directly to 2 while i stays right at 4."),
                    lines: [6],
                    cards: [Curriculum.kvCard("Smart jump", rows: [MetricRow(label: "j ← lps[3]", values: ["4 → 2"], highlighted: true), MetricRow(label: "i moves back?", values: ["Never!"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "A", "B", "A", "B", "C"], active: [2, 3, 4], dimmed: [0, 1]), pointers: [IsoPointer("reuse AB", at: 2, above: true, accent: true), IsoPointer("i=4", at: 4, above: false, accent: true)], windowStart: 2, windowEnd: 4, target: "ABABC", caption: "Keep 'AB' overlap")),
                Curriculum.step(4, badge: "MATCH", title: "Keep rolling forward",
                    paragraphs: ["Now `text[4] == 'A' == pat[2]`! Then `'B' == 'B'`, then `'C' == 'C'`."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Progress", rows: [MetricRow(label: "Matched", values: ["A B A B C"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "A", "B", "A", "B", "C"], active: [2, 3, 4, 5, 6], dimmed: [0, 1]), pointers: [IsoPointer("FOUND", at: 2, above: true, accent: true)], windowStart: 2, windowEnd: 6, target: "ABABC", caption: "Match at index 2")),
                Curriculum.step(5, badge: "AMORTIZED", title: "Why total work is O(n + m)",
                    paragraphs: ["`i` increments at most *n* times, and `j` can only fall back as many times as it climbed. Total comparisons are strictly linear."],
                    lines: [4, 5, 6, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Build lps", values: ["O(m)"]), MetricRow(label: "Search", values: ["O(n)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 2)),
                Curriculum.step(6, badge: "DONE", title: "Zero wasted glances",
                    paragraphs: ["KMP guarantees linear-time string search even on adversarial inputs like `\"AAAAA...B\"`."],
                    lines: [1, 5, 6],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Time", values: ["O(n + m)"], highlighted: true), MetricRow(label: "Space", values: ["O(m)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "A", "B", "A", "B", "C"], dimmed: [0, 1], done: [2, 3, 4, 5, 6]), pointers: [], windowStart: 2, windowEnd: 6, target: nil, caption: "Linear time guaranteed"))
            ]
        )
    }

    private static var matricesLesson: Lesson {
        let code = [
            "for r from 0 to rows - 1:",
            "    for c from 0 to cols - 1:",
            "        visit(grid[r][c])",
            "// flat index = r × cols + c"
        ]
        return Curriculum.makeLesson(
            id: "matrices", chapterId: "02", index: 10, total: 10,
            title: "2D Arrays", subtitle: "Rows and columns", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Rows and columns",
                    paragraphs: ["A 2D array (matrix) arranges values in a grid indexed by `(row, col)`. Images, game boards, and DP tables are all 2D arrays."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Dimensions", rows: [MetricRow(label: "Rows × Cols", values: ["3 × 4"]), MetricRow(label: "Total cells", values: ["12"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 4, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "1"), IsoGridCell(row: 0, col: 1, label: "2"), IsoGridCell(row: 0, col: 2, label: "3"), IsoGridCell(row: 0, col: 3, label: "4"), IsoGridCell(row: 1, col: 0, label: "5"), IsoGridCell(row: 1, col: 1, label: "6", state: .active), IsoGridCell(row: 1, col: 2, label: "7"), IsoGridCell(row: 1, col: 3, label: "8")], highlightRow: 1)),
                Curriculum.step(2, badge: "LAYOUT", title: "Stored flat in memory",
                    paragraphs: ["Memory is still 1D! Row-major layout packs row 0, then row 1, then row 2 back-to-back. Cell `(r, c)` sits at `r × cols + c`."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Row-major math", rows: [MetricRow(label: "grid[1][2]", values: ["1×4 + 2 = 6"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "2", "3", "4", "5", "6", "7", "8"], active: [4, 5, 6, 7]), pointers: [IsoPointer("row 1", at: 4, above: true, accent: true)], windowStart: 4, windowEnd: 7, target: nil, caption: "Row 0 followed by Row 1")),
                Curriculum.step(3, badge: "NEIGHBORS", title: "Four directions from any cell",
                    paragraphs: ["Grid algorithms explore neighbors via offset pairs: `(-1, 0)`, `(1, 0)`, `(0, -1)`, `(0, 1)` — always checking bounds first."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Neighbors of (1,1)", rows: [MetricRow(label: "Up / Down", values: ["(0,1)", "(2,1)"]), MetricRow(label: "Left / Right", values: ["(1,0)", "(1,2)"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2"], cells: [IsoGridCell(row: 1, col: 1, label: "★", state: .active, height: 1.1), IsoGridCell(row: 0, col: 1, label: "↑", state: .done), IsoGridCell(row: 2, col: 1, label: "↓", state: .done), IsoGridCell(row: 1, col: 0, label: "←", state: .done), IsoGridCell(row: 1, col: 2, label: "→", state: .done)], highlightRow: nil)),
                Curriculum.step(4, badge: "CACHE", title: "Walk row by row, not column by column",
                    paragraphs: ["Iterating `c` in the inner loop walks adjacent memory cells. Swapping the loops jumps `cols` slots every step and can be noticeably slower on big matrices."],
                    callout: StepCallout(label: "NOTICE", text: "Row-by-row traversal aligns with CPU cache lines."),
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Traversal", rows: [MetricRow(label: "Row-major", values: ["Cache-friendly"], highlighted: true), MetricRow(label: "Time", values: ["O(R · C)"])])],
                    scene: .gridBoard(rows: 3, cols: 4, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "1", state: .done), IsoGridCell(row: 0, col: 1, label: "2", state: .done), IsoGridCell(row: 0, col: 2, label: "3", state: .done), IsoGridCell(row: 0, col: 3, label: "4", state: .done), IsoGridCell(row: 1, col: 0, label: "5", state: .active), IsoGridCell(row: 1, col: 1, label: "6", state: .active)], highlightRow: 1)),
                Curriculum.step(5, badge: "DONE", title: "Grids are implicit graphs",
                    paragraphs: ["Every 2D grid is secretly a graph where cells are nodes and shared borders are edges — unlocking BFS, DFS, and DP directly on grids."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Index (r, c)", values: ["O(1)"]), MetricRow(label: "Full scan", values: ["O(R · C)"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 4, rowLabels: ["r0", "r1", "r2"], colLabels: ["c0", "c1", "c2", "c3"], cells: [IsoGridCell(row: 0, col: 0, label: "S", state: .active), IsoGridCell(row: 0, col: 1, label: "·", state: .done), IsoGridCell(row: 1, col: 1, label: "·", state: .done), IsoGridCell(row: 1, col: 2, label: "·", state: .done), IsoGridCell(row: 2, col: 2, label: "·", state: .done), IsoGridCell(row: 2, col: 3, label: "E", state: .active)], highlightRow: nil))
            ]
        )
    }

    // MARK: - 03 · Linked Lists (6 lessons)

    static let linkedLists: [Lesson] = [
        singlyLinkedLesson,
        doublyLinkedLesson,
        fastSlowLesson,
        reversingListLesson,
        mergeSortedListsLesson,
        lruCacheLesson
    ]

    private static var singlyLinkedLesson: Lesson {
        let code = [
            "node = { value, next }",
            "insert_after(node, x):",
            "    new ← Node(x, node.next)",
            "    node.next ← new"
        ]
        return Curriculum.makeLesson(
            id: "linked-lists", chapterId: "03", index: 1, total: 6,
            title: "Singly Linked Lists", subtitle: "A chain of nodes", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A chain of nodes",
                    paragraphs: ["Instead of sitting side-by-side in memory, each **node** holds a value plus a pointer (`next`) to wherever the following node lives."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Chain", rows: [MetricRow(label: "Nodes", values: ["4"]), MetricRow(label: "Head", values: ["10"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("10", state: .active), IsoChainNode("20"), IsoChainNode("30"), IsoChainNode("40")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("head", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(2, badge: "WALK", title: "No jumping — you must walk",
                    paragraphs: ["Because nodes can live anywhere in RAM, reaching the 4th item requires hopping `head → next → next → next`: **O(n)** access."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Traversal", rows: [MetricRow(label: "Hops to 30", values: ["2"], highlighted: true), MetricRow(label: "Index cost", values: ["O(n)"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("10", state: .done), IsoChainNode("20", state: .done), IsoChainNode("30", state: .active), IsoChainNode("40")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3)], pointers: [IsoPointer("curr", at: 2, above: true, accent: true)], doubly: false)),
                Curriculum.step(3, badge: "INSERT", title: "Splice in O(1)",
                    paragraphs: ["To insert `25` after `20`, point `25.next` to `30`, then redirect `20.next` to `25`. Zero shifting!"],
                    callout: StepCallout(label: "NOTICE", text: "Wire the new node's next pointer FIRST so you do not lose the rest of the list."),
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Splice", rows: [MetricRow(label: "Pointers updated", values: ["2"], highlighted: true), MetricRow(label: "Items shifted", values: ["0"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("10"), IsoChainNode("20", state: .done), IsoChainNode("25", state: .active), IsoChainNode("30"), IsoChainNode("40")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true), IsoChainLink(3, 4)], pointers: [IsoPointer("new", at: 2, above: true, accent: true)], doubly: false)),
                Curriculum.step(4, badge: "DELETE", title: "Bypass to remove",
                    paragraphs: ["Deleting `25` just re-wires `20.next` straight to `30` — one pointer write."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Remove", rows: [MetricRow(label: "Cost once positioned", values: ["O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("10"), IsoChainNode("20", state: .active), IsoChainNode("25", state: .dimmed), IsoChainNode("30", state: .active), IsoChainNode("40")], links: [IsoChainLink(0, 1), IsoChainLink(1, 3, active: true, curved: true), IsoChainLink(3, 4)], pointers: [], doubly: false)),
                Curriculum.step(5, badge: "HEAD", title: "Prepending is instant",
                    paragraphs: ["Adding or removing at `head` never even needs a walk — strictly O(1), making singly linked lists ideal for stacks."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Prepend", rows: [MetricRow(label: "Insert at head", values: ["O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("5", state: .active), IsoChainNode("10"), IsoChainNode("20"), IsoChainNode("30")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("head", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(6, badge: "END", title: "Terminated by null",
                    paragraphs: ["The final node points to `null` (nothing), signalling the end of the chain."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Tail", rows: [MetricRow(label: "tail.next", values: ["null"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("5"), IsoChainNode("10"), IsoChainNode("20"), IsoChainNode("30", sub: "→∅", state: .active)], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("null", at: 3, above: false, accent: true)], doubly: false)),
                Curriculum.step(7, badge: "COMPARE", title: "Arrays vs Linked Lists",
                    paragraphs: ["Arrays win on random indexing and cache speed; linked lists win on O(1) splicing once you hold a pointer to the node."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Trade-off", rows: [MetricRow(label: "Index i", values: ["Array O(1)", "List O(n)"]), MetricRow(label: "Splice at node", values: ["Array O(n)", "List O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("5", state: .done), IsoChainNode("10", state: .done), IsoChainNode("20", state: .done), IsoChainNode("30", state: .done)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true)], pointers: [], doubly: false))
            ]
        )
    }

    private static var doublyLinkedLesson: Lesson {
        let code = [
            "remove(node):",
            "    node.prev.next ← node.next",
            "    node.next.prev ← node.prev"
        ]
        return Curriculum.makeLesson(
            id: "doubly-linked-lists", chapterId: "03", index: 2, total: 6,
            title: "Doubly Linked Lists", subtitle: "A pointer each way", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A pointer each way",
                    paragraphs: ["A singly linked list can only walk forward. Give every node both `prev` and `next` pointers and you can step in either direction."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Per node", rows: [MetricRow(label: "Pointers", values: ["prev, next"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A"), IsoChainNode("B", state: .active), IsoChainNode("C"), IsoChainNode("D")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3)], pointers: [IsoPointer("prev ↔ next", at: 1, above: true, accent: true)], doubly: true)),
                Curriculum.step(2, badge: "REMOVE", title: "Delete yourself in O(1)",
                    paragraphs: ["With a `prev` pointer, given *only* a reference to node `B`, you can unlink `B` without searching from the head!"],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Unlink B", rows: [MetricRow(label: "A.next", values: ["→ C"], highlighted: true), MetricRow(label: "C.prev", values: ["→ A"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .active), IsoChainNode("B", state: .dimmed), IsoChainNode("C", state: .active), IsoChainNode("D")], links: [IsoChainLink(0, 2, active: true, curved: true), IsoChainLink(2, 3)], pointers: [IsoPointer("removed", at: 1, above: false, accent: false)], doubly: true)),
                Curriculum.step(3, badge: "TAIL", title: "O(1) at both ends",
                    paragraphs: ["Keeping both `head` and `tail` pointers lets you push and pop from either end in O(1) — perfect for deques and LRU caches."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Ends", rows: [MetricRow(label: "Push/Pop front", values: ["O(1)"]), MetricRow(label: "Push/Pop back", values: ["O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .active), IsoChainNode("C"), IsoChainNode("D", state: .active)], links: [IsoChainLink(0, 1), IsoChainLink(1, 2)], pointers: [IsoPointer("head", at: 0, above: true, accent: true), IsoPointer("tail", at: 2, above: true, accent: true)], doubly: true)),
                Curriculum.step(4, badge: "SENTINELS", title: "Dummy head & tail eliminate edge cases",
                    paragraphs: ["Adding invisible sentinel nodes at both ends means every real node always has a non-null `prev` and `next` — zero null checks!"],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Sentinel nodes turn 4 special cases into 2 lines of clean pointer wiring."),
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Sentinels", rows: [MetricRow(label: "Null branches", values: ["0"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("H", state: .dimmed), IsoChainNode("A"), IsoChainNode("C"), IsoChainNode("T", state: .dimmed)], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("dummy", at: 0, above: false, accent: false), IsoPointer("dummy", at: 3, above: false, accent: false)], doubly: true)),
                Curriculum.step(5, badge: "COST", title: "The memory trade-off",
                    paragraphs: ["Each node stores one extra pointer (8 bytes on 64-bit machines) and updates twice as many links during edits."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Overhead", rows: [MetricRow(label: "Extra per node", values: ["1 pointer"]), MetricRow(label: "Reward", values: ["O(1) unlink"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A"), IsoChainNode("C", state: .active), IsoChainNode("D")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true)], pointers: [], doubly: true)),
                Curriculum.step(6, badge: "DONE", title: "Backbone of LRU Cache",
                    paragraphs: ["Pair a doubly linked list with a hash map and you get an **LRU Cache** with O(1) lookup, promotion, and eviction."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Used in", rows: [MetricRow(label: "Deques", values: ["O(1) both ends"]), MetricRow(label: "LRU Cache", values: ["O(1) move-to-front"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .done), IsoChainNode("C", state: .done), IsoChainNode("D", state: .done)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true)], pointers: [], doubly: true))
            ]
        )
    }

    private static var fastSlowLesson: Lesson {
        let code = [
            "has_cycle(head):",
            "    slow ← head, fast ← head",
            "    while fast and fast.next:",
            "        slow ← slow.next",
            "        fast ← fast.next.next",
            "        if slow == fast: return true",
            "    return false"
        ]
        return Curriculum.makeLesson(
            id: "fast-slow", chapterId: "03", index: 3, total: 6,
            title: "Fast & Slow Pointers", subtitle: "Two cursors, two speeds", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Two cursors, two speeds",
                    paragraphs: ["Start two cursors at `head`: `slow` advances 1 step per turn while `fast` leaps 2 steps per turn.", "This single trick finds both the **middle** of a list and whether it contains a **cycle** in O(1) space."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Cursors", rows: [MetricRow(label: "slow", values: ["node 1"]), MetricRow(label: "fast", values: ["node 1"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1", state: .active), IsoChainNode("2"), IsoChainNode("3"), IsoChainNode("4"), IsoChainNode("5")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3), IsoChainLink(3, 4), IsoChainLink(4, 1, curved: true)], pointers: [IsoPointer("slow, fast", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(2, badge: "STEP", title: "Fast pulls ahead",
                    paragraphs: ["After 1 turn: `slow` is at `2`, `fast` is at `3`. Fast covers ground at twice the speed."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Turn 1", rows: [MetricRow(label: "slow", values: ["2"]), MetricRow(label: "fast", values: ["3"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1"), IsoChainNode("2", state: .active), IsoChainNode("3", state: .active), IsoChainNode("4"), IsoChainNode("5")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3), IsoChainLink(3, 4), IsoChainLink(4, 1, curved: true)], pointers: [IsoPointer("slow", at: 1, above: false, accent: false), IsoPointer("fast", at: 2, above: true, accent: true)], doubly: false)),
                Curriculum.step(3, badge: "MIDDLE", title: "Finding the middle for free",
                    paragraphs: ["If there were no cycle, the moment `fast` reaches the end (`5`), `slow` is standing squarely at the middle (`3`)!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Turn 2", rows: [MetricRow(label: "slow", values: ["3 (middle)"]), MetricRow(label: "fast", values: ["5"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1"), IsoChainNode("2"), IsoChainNode("3", state: .active), IsoChainNode("4"), IsoChainNode("5", state: .active)], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3), IsoChainLink(3, 4), IsoChainLink(4, 1, active: true, curved: true)], pointers: [IsoPointer("slow", at: 2, above: false, accent: false), IsoPointer("fast", at: 4, above: true, accent: true)], doubly: false)),
                Curriculum.step(4, badge: "LOOP", title: "Fast enters the loop",
                    paragraphs: ["Because `5` loops back to `2`, `fast` wraps around to `3` while `slow` steps to `4`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Turn 3", rows: [MetricRow(label: "slow", values: ["4"]), MetricRow(label: "fast", values: ["3 (lapped!)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1"), IsoChainNode("2"), IsoChainNode("3", state: .active), IsoChainNode("4", state: .active), IsoChainNode("5")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3), IsoChainLink(3, 4), IsoChainLink(4, 1, active: true, curved: true)], pointers: [IsoPointer("fast", at: 2, above: true, accent: true), IsoPointer("slow", at: 3, above: false, accent: false)], doubly: false)),
                Curriculum.step(5, badge: "COLLIDE", title: "Fast catches slow!",
                    paragraphs: ["Next turn: `slow` moves `4 → 5`, and `fast` leaps `3 → 4 → 5`. They collide on `5` — proving a cycle exists!"],
                    callout: StepCallout(label: "NOTICE", text: "Inside a loop, fast closes the gap by 1 node every single turn — it can never jump over slow."),
                    lines: [6],
                    cards: [Curriculum.kvCard("Collision!", rows: [MetricRow(label: "slow == fast", values: ["node 5"], highlighted: true), MetricRow(label: "Cycle?", values: ["true"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("1"), IsoChainNode("2"), IsoChainNode("3"), IsoChainNode("4"), IsoChainNode("5", state: .active)], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3), IsoChainLink(3, 4, active: true), IsoChainLink(4, 1, active: true, curved: true)], pointers: [IsoPointer("MEET!", at: 4, above: true, accent: true)], doubly: false)),
                Curriculum.step(6, badge: "PROOF", title: "Zero extra memory",
                    paragraphs: ["A hash set of visited nodes would take O(n) memory. Floyd’s tortoise-and-hare needs just **two pointers** — O(1) space!"],
                    lines: [2, 6],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n)"]), MetricRow(label: "Space", values: ["O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1"), IsoChainNode("2", state: .done), IsoChainNode("3", state: .done), IsoChainNode("4", state: .done), IsoChainNode("5", state: .active)], links: [IsoChainLink(0, 1), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true), IsoChainLink(3, 4, active: true), IsoChainLink(4, 1, active: true, curved: true)], pointers: [], doubly: false)),
                Curriculum.step(7, badge: "DONE", title: "A classic interview & systems tool",
                    paragraphs: ["Once they collide, resetting one pointer to `head` and walking both 1 step at a time even locates the exact cycle entry node."],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Applications", rows: [MetricRow(label: "Find middle", values: ["O(n) / O(1)"]), MetricRow(label: "Detect cycle", values: ["O(n) / O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1"), IsoChainNode("2", state: .active), IsoChainNode("3"), IsoChainNode("4"), IsoChainNode("5")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true), IsoChainLink(3, 4, active: true), IsoChainLink(4, 1, active: true, curved: true)], pointers: [IsoPointer("entry", at: 1, above: true, accent: true)], doubly: false))
            ]
        )
    }

    private static var reversingListLesson: Lesson {
        let code = [
            "reverse(head):",
            "    prev ← null, curr ← head",
            "    while curr ≠ null:",
            "        nxt ← curr.next",
            "        curr.next ← prev",
            "        prev ← curr",
            "        curr ← nxt",
            "    return prev"
        ]
        return Curriculum.makeLesson(
            id: "reversing-a-list", chapterId: "03", index: 4, total: 6,
            title: "Reversing a List", subtitle: "Turn every pointer round", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "SETUP", title: "Turn every pointer round",
                    paragraphs: ["We want `A → B → C → D` to become `A ← B ← C ← D` in-place using only three pointers: `prev`, `curr`, and `nxt`."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Pointers", rows: [MetricRow(label: "prev", values: ["null"]), MetricRow(label: "curr", values: ["A"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .active), IsoChainNode("B"), IsoChainNode("C"), IsoChainNode("D")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("curr", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(2, badge: "SAVE", title: "Save next before flipping",
                    paragraphs: ["First grab `nxt ← curr.next` (`B`). If we overwrite `A.next` before saving `B`, the rest of the list is lost forever."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Pointers", rows: [MetricRow(label: "curr", values: ["A"]), MetricRow(label: "nxt", values: ["B"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .active), IsoChainNode("B", state: .active), IsoChainNode("C"), IsoChainNode("D")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("curr", at: 0, above: false, accent: false), IsoPointer("nxt", at: 1, above: true, accent: true)], doubly: false)),
                Curriculum.step(3, badge: "FLIP", title: "Flip A’s pointer to null",
                    paragraphs: ["`A.next ← prev (null)`. `A` is now the tail of the reversed half."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Reversed", rows: [MetricRow(label: "Done", values: ["null ← A"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", sub: "→∅", state: .done), IsoChainNode("B", state: .active), IsoChainNode("C"), IsoChainNode("D")], links: [IsoChainLink(1, 2), IsoChainLink(2, 3)], pointers: [IsoPointer("prev", at: 0, above: false, accent: false), IsoPointer("curr", at: 1, above: true, accent: true)], doubly: false)),
                Curriculum.step(4, badge: "FLIP", title: "Flip B → A",
                    paragraphs: ["Save `C`, point `B.next ← A`, then slide `prev` and `curr` one step right."],
                    lines: [4, 5, 6, 7],
                    cards: [Curriculum.kvCard("Reversed", rows: [MetricRow(label: "Done", values: ["A ← B"], highlighted: true), MetricRow(label: "Remaining", values: ["C → D"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .done), IsoChainNode("B", state: .done), IsoChainNode("C", state: .active), IsoChainNode("D")], links: [IsoChainLink(1, 0, active: true, reversed: true), IsoChainLink(2, 3)], pointers: [IsoPointer("prev", at: 1, above: false, accent: false), IsoPointer("curr", at: 2, above: true, accent: true)], doubly: false)),
                Curriculum.step(5, badge: "FLIP", title: "Flip C → B",
                    paragraphs: ["Same four lines again: save `D`, wire `C.next ← B`, advance both cursors."],
                    lines: [4, 5, 6, 7],
                    cards: [Curriculum.kvCard("Reversed", rows: [MetricRow(label: "Done", values: ["A ← B ← C"], highlighted: true), MetricRow(label: "Remaining", values: ["D"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .done), IsoChainNode("B", state: .done), IsoChainNode("C", state: .done), IsoChainNode("D", state: .active)], links: [IsoChainLink(1, 0, active: true, reversed: true), IsoChainLink(2, 1, active: true, reversed: true)], pointers: [IsoPointer("prev", at: 2, above: false, accent: false), IsoPointer("curr", at: 3, above: true, accent: true)], doubly: false)),
                Curriculum.step(6, badge: "FLIP", title: "Flip D → C",
                    paragraphs: ["`nxt` is `null`. Wire `D.next ← C`, advance `prev` to `D`, and `curr` becomes `null`."],
                    lines: [5, 6, 7],
                    cards: [Curriculum.kvCard("Reversed", rows: [MetricRow(label: "prev", values: ["D"], highlighted: true), MetricRow(label: "curr", values: ["null"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .done), IsoChainNode("B", state: .done), IsoChainNode("C", state: .done), IsoChainNode("D", state: .active)], links: [IsoChainLink(1, 0, active: true, reversed: true), IsoChainLink(2, 1, active: true, reversed: true), IsoChainLink(3, 2, active: true, reversed: true)], pointers: [IsoPointer("new head", at: 3, above: true, accent: true)], doubly: false)),
                Curriculum.step(7, badge: "RETURN", title: "Return prev as the new head",
                    paragraphs: ["The loop ends when `curr == null`, leaving `prev` pointing straight at `D` — the brand-new head."],
                    lines: [8],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "New order", values: ["D → C → B → A"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("D", state: .active), IsoChainNode("C", state: .done), IsoChainNode("B", state: .done), IsoChainNode("A", state: .done)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true)], pointers: [IsoPointer("head", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(8, badge: "DONE", title: "O(n) time, O(1) space",
                    paragraphs: ["Not a single node was copied or reallocated — only four arrows changed direction."],
                    lines: [2, 5, 8],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n)"]), MetricRow(label: "Space", values: ["O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("D", state: .done), IsoChainNode("C", state: .done), IsoChainNode("B", state: .done), IsoChainNode("A", state: .done)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true)], pointers: [], doubly: false))
            ]
        )
    }

    private static var mergeSortedListsLesson: Lesson {
        let code = [
            "merge(a, b):",
            "    tail ← dummy",
            "    while a and b:",
            "        if a.val ≤ b.val: tail.next ← a; a ← a.next",
            "        else:             tail.next ← b; b ← b.next",
            "        tail ← tail.next",
            "    tail.next ← a or b"
        ]
        return Curriculum.makeLesson(
            id: "merge-sorted-lists", chapterId: "03", index: 5, total: 6,
            title: "Merging Sorted Lists", subtitle: "Two lists into one", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Two lists into one",
                    paragraphs: ["We have two sorted lists: `[1, 4, 7]` and `[2, 5, 6]`. Compare only their **front nodes** and stitch the smaller one onto `tail`."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Fronts", rows: [MetricRow(label: "List A", values: ["1", "4", "7"], highlighted: true), MetricRow(label: "List B", values: ["2", "5", "6"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("1", state: .active), IsoChainNode("2"), IsoChainNode("4"), IsoChainNode("5"), IsoChainNode("6"), IsoChainNode("7")], links: [IsoChainLink(0, 2), IsoChainLink(2, 5), IsoChainLink(1, 3), IsoChainLink(3, 4)], pointers: [IsoPointer("1 ≤ 2", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(2, badge: "PICK", title: "Take 1 from List A",
                    paragraphs: ["`1 ≤ 2`, so `1` attaches first and pointer `a` moves to `4`."],
                    lines: [3, 4, 6],
                    cards: [Curriculum.kvCard("Merged", rows: [MetricRow(label: "Output", values: ["1"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1", state: .done), IsoChainNode("2", state: .active), IsoChainNode("4", state: .active), IsoChainNode("5"), IsoChainNode("6"), IsoChainNode("7")], links: [IsoChainLink(0, 1, active: true)], pointers: [IsoPointer("b=2", at: 1, above: true, accent: true), IsoPointer("a=4", at: 2, above: false, accent: false)], doubly: false)),
                Curriculum.step(3, badge: "PICK", title: "Take 2 from List B",
                    paragraphs: ["`2 < 4`, so `2` stitches behind `1`, and `b` advances to `5`."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Merged", rows: [MetricRow(label: "Output", values: ["1 → 2"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1", state: .done), IsoChainNode("2", state: .done), IsoChainNode("4", state: .active), IsoChainNode("5", state: .active), IsoChainNode("6"), IsoChainNode("7")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true)], pointers: [IsoPointer("a=4", at: 2, above: true, accent: true)], doubly: false)),
                Curriculum.step(4, badge: "PICK", title: "Zip 4, then 5, then 6",
                    paragraphs: ["Like zipping a jacket: `4 < 5` takes `4`, then `5 < 7` takes `5`, then `6 < 7` takes `6`."],
                    lines: [3, 4, 5, 6],
                    cards: [Curriculum.kvCard("Merged", rows: [MetricRow(label: "Output", values: ["1 → 2 → 4 → 5 → 6"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1", state: .done), IsoChainNode("2", state: .done), IsoChainNode("4", state: .done), IsoChainNode("5", state: .done), IsoChainNode("6", state: .active), IsoChainNode("7")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true), IsoChainLink(3, 4, active: true)], pointers: [IsoPointer("tail", at: 4, above: true, accent: true)], doubly: false)),
                Curriculum.step(5, badge: "ATTACH", title: "Attach the leftover tail in O(1)",
                    paragraphs: ["List B is empty! Everything still in List A (`7`) is already sorted and larger than `tail` — splice the whole remainder in one pointer write."],
                    lines: [7],
                    cards: [Curriculum.kvCard("Leftover", rows: [MetricRow(label: "tail.next", values: ["→ 7"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("1", state: .done), IsoChainNode("2", state: .done), IsoChainNode("4", state: .done), IsoChainNode("5", state: .done), IsoChainNode("6", state: .done), IsoChainNode("7", state: .active)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true), IsoChainLink(3, 4, active: true), IsoChainLink(4, 5, active: true)], pointers: [], doubly: false)),
                Curriculum.step(6, badge: "DONE", title: "O(n + m) time, zero new nodes",
                    paragraphs: ["Every node is wired once without allocating copies. This exact merge step also drives **Merge Sort**."],
                    lines: [1, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n + m)"], highlighted: true), MetricRow(label: "Extra space", values: ["O(1)"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("1", state: .done), IsoChainNode("2", state: .done), IsoChainNode("4", state: .done), IsoChainNode("5", state: .done), IsoChainNode("6", state: .done), IsoChainNode("7", state: .done)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true), IsoChainLink(2, 3, active: true), IsoChainLink(3, 4, active: true), IsoChainLink(4, 5, active: true)], pointers: [], doubly: false))
            ]
        )
    }

    private static var lruCacheLesson: Lesson {
        let code = [
            "get(key):",
            "    node ← map[key]",
            "    move_to_front(list, node)",
            "    return node.value",
            "put(key, val):",
            "    if full: evict(list.tail); delete map[tail.key]",
            "    insert_front(list, node); map[key] ← node"
        ]
        return Curriculum.makeLesson(
            id: "lru-cache", chapterId: "03", index: 6, total: 6,
            title: "LRU Cache", subtitle: "A cache with a limit", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A cache with a limit",
                    paragraphs: ["An **LRU (Least Recently Used)** cache holds at most `cap` items. When full, it evicts whichever item has gone untouched the longest."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Cache (cap = 3)", rows: [MetricRow(label: "Order (MRU→LRU)", values: ["C", "B", "A"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("C", state: .active), IsoChainNode("B"), IsoChainNode("A")], links: [IsoChainLink(0, 1), IsoChainLink(1, 2)], pointers: [IsoPointer("MRU", at: 0, above: true, accent: true), IsoPointer("LRU", at: 2, above: false, accent: false)], doubly: true)),
                Curriculum.step(2, badge: "DESIGN", title: "Two structures working together",
                    paragraphs: ["A **Hash Map** finds any node by key in O(1). A **Doubly Linked List** keeps nodes ordered by recency so promoting or evicting also takes O(1)."],
                    callout: StepCallout(label: "NOTICE", text: "Neither structure alone can do both: maps lack order, lists lack O(1) lookup."),
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Combination", rows: [MetricRow(label: "Hash Map", values: ["O(1) find"]), MetricRow(label: "Doubly List", values: ["O(1) promote/evict"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "A", targetBucket: 0, active: false), IsoHashKey(label: "B", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["→ Node A"], state: .normal), IsoHashBucket(index: 1, entries: ["→ Node B"], state: .active), IsoHashBucket(index: 2, entries: ["→ Node C"], state: .normal)], functionLabel: "map")),
                Curriculum.step(3, badge: "HIT", title: "get(A) promotes A to the front",
                    paragraphs: ["`get(A)` finds `A` via the map, unlinks it from the tail, and places it at the front. `B` becomes the new LRU victim!"],
                    lines: [1, 2, 3, 4],
                    cards: [Curriculum.kvCard("Cache (cap = 3)", rows: [MetricRow(label: "Order", values: ["A", "C", "B"], highlighted: true), MetricRow(label: "Next to evict", values: ["B"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("A", state: .active), IsoChainNode("C"), IsoChainNode("B", state: .warning)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2)], pointers: [IsoPointer("MRU", at: 0, above: true, accent: true), IsoPointer("LRU", at: 2, above: false, accent: false)], doubly: true)),
                Curriculum.step(4, badge: "EVICT", title: "put(D) evicts the tail",
                    paragraphs: ["The cache is full (`3/3`), so `put(D)` drops the tail `B` from both the list and the hash map in O(1)."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Eviction", rows: [MetricRow(label: "Evicted", values: ["B"], highlighted: true), MetricRow(label: "Remaining", values: ["A, C"])])],
                    scene: .linkedChain(nodes: [IsoChainNode("A"), IsoChainNode("C"), IsoChainNode("B", state: .dimmed)], links: [IsoChainLink(0, 1)], pointers: [IsoPointer("EVICT B", at: 2, above: true, accent: true)], doubly: true)),
                Curriculum.step(5, badge: "INSERT", title: "Insert D at the front",
                    paragraphs: ["`D` is inserted at the head and recorded in the map. Cache order is now `D → A → C`."],
                    lines: [7],
                    cards: [Curriculum.kvCard("Cache (cap = 3)", rows: [MetricRow(label: "Order", values: ["D", "A", "C"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("D", state: .active), IsoChainNode("A"), IsoChainNode("C")], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2)], pointers: [IsoPointer("MRU", at: 0, above: true, accent: true), IsoPointer("LRU", at: 2, above: false, accent: false)], doubly: true)),
                Curriculum.step(6, badge: "DONE", title: "Strict O(1) for every operation",
                    paragraphs: ["Both `get` and `put` run in guaranteed O(1) time — powering CPU caches, browser caches, and databases everywhere."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "get(k)", values: ["O(1)"], highlighted: true), MetricRow(label: "put(k, v)", values: ["O(1)"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("D", state: .done), IsoChainNode("A", state: .done), IsoChainNode("C", state: .done)], links: [IsoChainLink(0, 1, active: true), IsoChainLink(1, 2, active: true)], pointers: [], doubly: true))
            ]
        )
    }

    // MARK: - 04 · Stacks & Queues (7 lessons)

    static let stacksAndQueues: [Lesson] = [
        stacksLesson,
        balancedBracketsLesson,
        queuesLesson,
        circularBufferLesson,
        dequesLesson,
        monotonicStackLesson,
        monotonicQueueLesson
    ]

    private static var stacksLesson: Lesson {
        let code = [
            "push(x): add x to top          // O(1)",
            "pop():   remove & return top   // O(1)",
            "peek():  inspect top           // O(1)"
        ]
        return Curriculum.makeLesson(
            id: "stacks", chapterId: "04", index: 1, total: 7,
            title: "Stacks", subtitle: "What is a stack?", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "What is a stack?",
                    paragraphs: ["A **stack** is a pile where you can only touch the **top** item — Last In, First Out (**LIFO**).", "Think of a stack of plates or browser Undo history."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Stack", rows: [MetricRow(label: "Rule", values: ["LIFO"], highlighted: true), MetricRow(label: "Size", values: ["2"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("A"), IsoBlockItem("B", state: .active)], floatingItem: nil, topLabel: "TOP", bottomLabel: "STACK")),
                Curriculum.step(2, badge: "PUSH", title: "Push lands on top",
                    paragraphs: ["`push(C)` drops `C` directly onto the top of the pile in O(1) time."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Stack", rows: [MetricRow(label: "Pushing", values: ["C"], highlighted: true), MetricRow(label: "Size", values: ["3"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("A"), IsoBlockItem("B")], floatingItem: "C", topLabel: "PUSH", bottomLabel: "STACK")),
                Curriculum.step(3, badge: "PEEK", title: "Peek inspects without removing",
                    paragraphs: ["`peek()` reads `C` at the top while leaving the pile untouched."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Stack", rows: [MetricRow(label: "Top item", values: ["C"], highlighted: true), MetricRow(label: "Size", values: ["3"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("A"), IsoBlockItem("B"), IsoBlockItem("C", state: .active)], floatingItem: nil, topLabel: "TOP = C", bottomLabel: "STACK")),
                Curriculum.step(4, badge: "POP", title: "Pop removes the newest item",
                    paragraphs: ["`pop()` lifts `C` off the top. `B` is exposed underneath."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Stack", rows: [MetricRow(label: "Popped", values: ["C"], highlighted: true), MetricRow(label: "New top", values: ["B"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("A"), IsoBlockItem("B", state: .active)], floatingItem: "C", topLabel: "POP", bottomLabel: "STACK")),
                Curriculum.step(5, badge: "ORDER", title: "Stacks reverse order",
                    paragraphs: ["Push `A, B, C` and pop them all: they come out `C, B, A`. That reversal property powers expression parsing, DFS, and function call stacks."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Order", rows: [MetricRow(label: "In", values: ["A, B, C"]), MetricRow(label: "Out", values: ["C, B, A"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("A", state: .done), IsoBlockItem("B", state: .done), IsoBlockItem("C", state: .active)], floatingItem: nil, topLabel: "FIRST OUT", bottomLabel: "STACK")),
                Curriculum.step(6, badge: "DONE", title: "Every operation is O(1)",
                    paragraphs: ["Backed by a dynamic array or linked list, `push`, `pop`, and `peek` all run in constant time."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "push / pop / peek", values: ["O(1)"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("A", state: .done), IsoBlockItem("B", state: .done)], floatingItem: nil, topLabel: "O(1)", bottomLabel: "STACK"))
            ]
        )
    }

    private static var balancedBracketsLesson: Lesson {
        let code = [
            "balanced(s):",
            "    stack ← []",
            "    for ch in s:",
            "        if ch is opener: stack.push(ch)",
            "        else if stack.pop() matches ch: continue",
            "        else: return false",
            "    return stack is empty"
        ]
        return Curriculum.makeLesson(
            id: "balanced-brackets", chapterId: "04", index: 2, total: 7,
            title: "Balanced Brackets", subtitle: "Does every bracket close?", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Does every bracket close?",
                    paragraphs: ["In `\"{ [ ( ) ] }\"`, the **most recently opened** bracket must close first — an exact match for a stack’s LIFO rule."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Input", rows: [MetricRow(label: "String", values: ["{ [ ( ) ] }"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("{", state: .active)], floatingItem: nil, topLabel: "OPEN", bottomLabel: "STACK")),
                Curriculum.step(2, badge: "PUSH", title: "Push openers as they arrive",
                    paragraphs: ["Read `{`, `[`, `(` — each opener goes onto the stack waiting for its matching closer."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Stack", rows: [MetricRow(label: "Waiting", values: ["{", "[", "("], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("{"), IsoBlockItem("["), IsoBlockItem("(", state: .active)], floatingItem: nil, topLabel: "TOP (", bottomLabel: "STACK")),
                Curriculum.step(3, badge: "MATCH", title: "`)` matches top `(`",
                    paragraphs: ["When `)` arrives, pop the top `(`. They match! Now `[` sits on top waiting for `]`."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Check", rows: [MetricRow(label: "Pair", values: ["( ) ✓"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("{"), IsoBlockItem("[", state: .active)], floatingItem: "( )", topLabel: "MATCH!", bottomLabel: "STACK")),
                Curriculum.step(4, badge: "MATCH", title: "`]` and `}` unwind the rest",
                    paragraphs: ["`]` pops `[`, then `}` pops `{`. Every closer matched the newest open bracket."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Check", rows: [MetricRow(label: "Pairs", values: ["[ ] ✓", "{ } ✓"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("{", state: .active)], floatingItem: "[ ]", topLabel: "MATCH!", bottomLabel: "STACK")),
                Curriculum.step(5, badge: "TRAP", title: "Check that the stack ends empty",
                    paragraphs: ["What about `\"( [ ]\"`? Every closer matched, yet `(` was left stranded on the stack! Always verify `stack is empty` at the end."],
                    callout: StepCallout(label: "NOTICE", text: "Two failure modes: a mismatched closer, or unclosed openers left on the stack."),
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Edge cases", rows: [MetricRow(label: "Unmatched closer", values: ["false"]), MetricRow(label: "Leftover opener", values: ["false"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("(", state: .warning)], floatingItem: nil, topLabel: "STRANDED!", bottomLabel: "STACK")),
                Curriculum.step(6, badge: "DONE", title: "O(n) single pass",
                    paragraphs: ["Each bracket is pushed at most once and popped at most once — linear time and linear worst-case space."],
                    lines: [7],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "Balanced", values: ["true"], highlighted: true), MetricRow(label: "Time", values: ["O(n)"])])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("EMPTY ✓", state: .done)], floatingItem: nil, topLabel: "VALID", bottomLabel: "STACK"))
            ]
        )
    }

    private static var queuesLesson: Lesson {
        let code = [
            "enqueue(x): add x to back         // O(1)",
            "dequeue():  remove & return front // O(1)"
        ]
        return Curriculum.makeLesson(
            id: "queues", chapterId: "04", index: 3, total: 7,
            title: "Queues", subtitle: "What is a queue?", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "What is a queue?",
                    paragraphs: ["A **queue** is a fair waiting line — First In, First Out (**FIFO**). Newcomers join the **back**; service happens at the **front**."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Queue", rows: [MetricRow(label: "Rule", values: ["FIFO"], highlighted: true), MetricRow(label: "Front", values: ["A"])])],
                    scene: .stackQueue(mode: .queue, items: [IsoBlockItem("A", state: .active), IsoBlockItem("B"), IsoBlockItem("C")], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(2, badge: "ENQUEUE", title: "Join at the back",
                    paragraphs: ["`enqueue(D)` places `D` behind `C`. Nobody cuts the line."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Queue", rows: [MetricRow(label: "Enqueued", values: ["D"], highlighted: true), MetricRow(label: "Line", values: ["A, B, C, D"])])],
                    scene: .stackQueue(mode: .queue, items: [IsoBlockItem("A"), IsoBlockItem("B"), IsoBlockItem("C"), IsoBlockItem("D", state: .active)], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(3, badge: "DEQUEUE", title: "Serve from the front",
                    paragraphs: ["`dequeue()` removes `A` — the item that has waited the longest. `B` moves to the front."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Queue", rows: [MetricRow(label: "Served", values: ["A"], highlighted: true), MetricRow(label: "Next up", values: ["B"])])],
                    scene: .stackQueue(mode: .queue, items: [IsoBlockItem("B", state: .active), IsoBlockItem("C"), IsoBlockItem("D")], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(4, badge: "WHY NOT ARRAY?", title: "Shifting an array is slow",
                    paragraphs: ["If you use a plain array and remove index 0, every remaining item has to slide left — O(n)! Use a linked list or **Circular Buffer** for true O(1) dequeue."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Implementations", rows: [MetricRow(label: "Naive array shift", values: ["O(n)"]), MetricRow(label: "Ring buffer / List", values: ["O(1)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "B", "C", "D"], active: [1], empty: [0]), pointers: [IsoPointer("head++", at: 1, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: nil, caption: "Move head index instead of shifting")),
                Curriculum.step(5, badge: "WHERE USED", title: "Queues keep breadth-first order",
                    paragraphs: ["Print spools, task schedulers, network packets, and **Breadth-First Search** all rely on queues to process things in exact arrival order."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Key property", rows: [MetricRow(label: "Arrival order", values: ["Preserved"], highlighted: true)])],
                    scene: .stackQueue(mode: .queue, items: [IsoBlockItem("C", state: .active), IsoBlockItem("D"), IsoBlockItem("E")], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(6, badge: "DONE", title: "Stack vs Queue",
                    paragraphs: ["Same two operations, opposite ends: stacks pull the newest (depth-first), queues pull the oldest (breadth-first)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Compare", rows: [MetricRow(label: "Stack", values: ["LIFO → DFS"]), MetricRow(label: "Queue", values: ["FIFO → BFS"], highlighted: true)])],
                    scene: .stackQueue(mode: .queue, items: [IsoBlockItem("B", state: .done), IsoBlockItem("C", state: .done), IsoBlockItem("D", state: .done)], floatingItem: nil, topLabel: "O(1)", bottomLabel: "O(1)"))
            ]
        )
    }

    private static var circularBufferLesson: Lesson {
        let code = [
            "enqueue(x):",
            "    buf[tail] ← x",
            "    tail ← (tail + 1) mod cap",
            "dequeue():",
            "    x ← buf[head]",
            "    head ← (head + 1) mod cap"
        ]
        return Curriculum.makeLesson(
            id: "circular-buffer", chapterId: "04", index: 4, total: 7,
            title: "Circular Buffer", subtitle: "A queue in an array", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A queue in an array",
                    paragraphs: ["Track two indices `head` and `tail` inside a fixed array. When either index walks off the right edge, `% cap` wraps it right back to index `0`."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Ring (cap = 5)", rows: [MetricRow(label: "head", values: ["0"]), MetricRow(label: "tail", values: ["3"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "", ""], active: [0, 1, 2], empty: [3, 4]), pointers: [IsoPointer("head", at: 0, above: false, accent: false), IsoPointer("tail", at: 3, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "3 items in 5-slot ring")),
                Curriculum.step(2, badge: "DEQUEUE", title: "Dequeue advances head",
                    paragraphs: ["Dequeue `A` and `B`: we simply bump `head` to `2` without shifting `C`! Slots 0 and 1 are now free to reuse."],
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("Ring (cap = 5)", rows: [MetricRow(label: "head", values: ["2"], highlighted: true), MetricRow(label: "tail", values: ["3"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "", "C", "", ""], active: [2], empty: [0, 1, 3, 4]), pointers: [IsoPointer("head", at: 2, above: false, accent: true), IsoPointer("tail", at: 3, above: true, accent: false)], windowStart: 2, windowEnd: 2, target: nil, caption: "Slots 0 & 1 freed")),
                Curriculum.step(3, badge: "WRAP", title: "Wrap around with modulo",
                    paragraphs: ["Enqueue `D` at 3, `E` at 4 — now `(4 + 1) mod 5 = 0`! `tail` wraps seamlessly back to the front of the array."],
                    callout: StepCallout(label: "READ IT AS", text: "(index + 1) mod cap bends a straight array into a seamless circle."),
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Wrap around", rows: [MetricRow(label: "(4 + 1) mod 5", values: ["0"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "", "C", "D", "E"], active: [3, 4], empty: [0, 1]), pointers: [IsoPointer("tail→0", at: 0, above: true, accent: true), IsoPointer("head", at: 2, above: false, accent: false)], windowStart: 2, windowEnd: 4, target: nil, caption: "tail wraps to index 0")),
                Curriculum.step(4, badge: "REUSE", title: "Fill the recycled slots",
                    paragraphs: ["Enqueue `F` at index `0`! Logical order is `C, D, E, F` even though `F` physically sits before `C`."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Logical order", rows: [MetricRow(label: "Queue", values: ["C, D, E, F"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "", "C", "D", "E"], active: [0], empty: [1]), pointers: [IsoPointer("F wrapped!", at: 0, above: true, accent: true), IsoPointer("head", at: 2, above: false, accent: false)], windowStart: nil, windowEnd: nil, target: nil, caption: "Zero allocations, zero shifts")),
                Curriculum.step(5, badge: "COUNT", title: "Full vs Empty",
                    paragraphs: ["When `head == tail`, is the ring full or empty? Track an integer `size` (or keep 1 sentinel slot empty) to disambiguate cleanly."],
                    lines: [3, 6],
                    cards: [Curriculum.kvCard("State", rows: [MetricRow(label: "size == 0", values: ["empty"]), MetricRow(label: "size == cap", values: ["full"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "G", "C", "D", "E"], active: [1]), pointers: [IsoPointer("FULL", at: 1, above: true, accent: true)], windowStart: 0, windowEnd: 4, target: nil, caption: "size = 5 == cap")),
                Curriculum.step(6, badge: "DONE", title: "Cache-friendly O(1) queues",
                    paragraphs: ["Audio streams, kernel I/O rings, and `ArrayDeque` all use circular buffers for fast, contiguous, O(1) queueing."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "enqueue / dequeue", values: ["O(1)"], highlighted: true), MetricRow(label: "Cache locality", values: ["Excellent"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["F", "G", "C", "D", "E"], done: [0, 1, 2, 3, 4]), pointers: [], windowStart: 0, windowEnd: 4, target: nil, caption: "Contiguous ring buffer"))
            ]
        )
    }

    private static var dequesLesson: Lesson {
        let code = [
            "push_front(x) / pop_front()  // O(1)",
            "push_back(x)  / pop_back()   // O(1)"
        ]
        return Curriculum.makeLesson(
            id: "deques", chapterId: "04", index: 5, total: 7,
            title: "Deques", subtitle: "Open at both ends", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Open at both ends",
                    paragraphs: ["A **deque** (double-ended queue, pronounced *deck*) lets you push and pop from **both** the front and the back in O(1)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Deque", rows: [MetricRow(label: "Items", values: ["B", "C", "D"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("B"), IsoBlockItem("C"), IsoBlockItem("D")], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(2, badge: "PUSH FRONT", title: "Add at the front",
                    paragraphs: ["`push_front(A)` inserts `A` ahead of `B` in O(1) — something a standard queue forbids."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Deque", rows: [MetricRow(label: "push_front", values: ["A"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("A", state: .active), IsoBlockItem("B"), IsoBlockItem("C"), IsoBlockItem("D")], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(3, badge: "PUSH BACK", title: "Add at the back",
                    paragraphs: ["`push_back(E)` appends `E` behind `D` in O(1)."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Deque", rows: [MetricRow(label: "push_back", values: ["E"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("A"), IsoBlockItem("B"), IsoBlockItem("C"), IsoBlockItem("D"), IsoBlockItem("E", state: .active)], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(4, badge: "POP BACK", title: "Pop from the back",
                    paragraphs: ["`pop_back()` removes `E`, acting just like a stack."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Deque", rows: [MetricRow(label: "pop_back", values: ["E"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("A"), IsoBlockItem("B"), IsoBlockItem("C"), IsoBlockItem("D", state: .active)], floatingItem: "E", topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(5, badge: "POP FRONT", title: "Pop from the front",
                    paragraphs: ["`pop_front()` removes `A`, acting just like a queue."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Deque", rows: [MetricRow(label: "pop_front", values: ["A"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("B", state: .active), IsoBlockItem("C"), IsoBlockItem("D")], floatingItem: nil, topLabel: "FRONT", bottomLabel: "BACK")),
                Curriculum.step(6, badge: "IMPLEMENT", title: "Ring buffer under the hood",
                    paragraphs: ["Backed by a resizable circular buffer, stepping `head` backward uses `(head - 1 + cap) mod cap`."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Memory", rows: [MetricRow(label: "Backing", values: ["Circular array"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "B", "C", "D", ""], active: [1, 3], empty: [0, 4]), pointers: [IsoPointer("← front", at: 1, above: false, accent: true), IsoPointer("back →", at: 3, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: nil, caption: "Expand in either direction")),
                Curriculum.step(7, badge: "SUPERPOWER", title: "Unlocks 0-1 BFS & Monotonic Queues",
                    paragraphs: ["Being able to evict stale items from the front AND smaller items from the back makes sliding-window maximum possible in O(n)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Applications", rows: [MetricRow(label: "Monotonic Queue", values: ["O(n) window max"], highlighted: true), MetricRow(label: "0-1 BFS", values: ["Shortest path"])])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("8", state: .active), IsoBlockItem("5"), IsoBlockItem("2")], floatingItem: nil, topLabel: "MAX", bottomLabel: "IN")),
                Curriculum.step(8, badge: "DONE", title: "One structure, both disciplines",
                    paragraphs: ["A deque cleanly subsumes both stacks and queues with O(1) work at either end."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "All 4 end ops", values: ["O(1)"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("B", state: .done), IsoBlockItem("C", state: .done), IsoBlockItem("D", state: .done)], floatingItem: nil, topLabel: "O(1)", bottomLabel: "O(1)"))
            ]
        )
    }

    private static var monotonicStackLesson: Lesson {
        let code = [
            "next_greater(a):",
            "    stack ← []   // decreasing values",
            "    for i, x in enumerate(a):",
            "        while stack not empty and a[stack.top] < x:",
            "            ans[stack.pop()] ← x",
            "        stack.push(i)"
        ]
        return Curriculum.makeLesson(
            id: "monotonic-stack", chapterId: "04", index: 6, total: 7,
            title: "Monotonic Stack", subtitle: "Next greater", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Next greater",
                    paragraphs: ["For each bar in `[5, 2, 3, 7]`, find the first taller bar to its right. A **monotonic stack** keeps waiting indices sorted from tallest to shortest."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Waiting stack", rows: [MetricRow(label: "Stack", values: ["5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["5", "2", "3", "7"], active: [0], heights: [1.1, 0.5, 0.7, 1.5]), pointers: [IsoPointer("push 5", at: 0, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "5 waits for something taller")),
                Curriculum.step(2, badge: "PUSH", title: "Smaller bar stacks on top",
                    paragraphs: ["`2 < 5`, so `2` cannot answer `5`. Push `2` on top — the stack `[5, 2]` stays strictly decreasing."],
                    lines: [3, 6],
                    cards: [Curriculum.kvCard("Waiting stack", rows: [MetricRow(label: "Stack", values: ["5", "2"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["5", "2", "3", "7"], active: [0, 1], heights: [1.1, 0.5, 0.7, 1.5]), pointers: [IsoPointer("push 2", at: 1, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Stack stays decreasing: [5, 2]")),
                Curriculum.step(3, badge: "POP", title: "3 is taller than 2!",
                    paragraphs: ["`3 > 2`! So `3` is the **next greater** element for `2`. Pop `2` and record `ans[1] = 3`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Resolved", rows: [MetricRow(label: "Next greater of 2", values: ["3"], highlighted: true), MetricRow(label: "Stack", values: ["5"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["5", "2", "3", "7"], active: [2], done: [1], heights: [1.1, 0.5, 0.7, 1.5]), pointers: [IsoPointer("answers 2!", at: 2, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Pop 2 → answer is 3")),
                Curriculum.step(4, badge: "PUSH", title: "Push 3 below 5",
                    paragraphs: ["`3 < 5`, so `5` still waits. Push `3` onto the stack: `[5, 3]`."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Waiting stack", rows: [MetricRow(label: "Stack", values: ["5", "3"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["5", "2", "3", "7"], active: [0, 2], done: [1], heights: [1.1, 0.5, 0.7, 1.5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Stack: [5, 3]")),
                Curriculum.step(5, badge: "SWEEP", title: "7 pops 3 AND 5!",
                    paragraphs: ["`7 > 3` pops `3` (`ans = 7`). Then `7 > 5` pops `5` (`ans = 7`)! One tall element resolves every shorter waiter at once."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Resolved", rows: [MetricRow(label: "Next greater of 3", values: ["7"], highlighted: true), MetricRow(label: "Next greater of 5", values: ["7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["5", "2", "3", "7"], active: [3], done: [0, 1, 2], heights: [1.1, 0.5, 0.7, 1.5]), pointers: [IsoPointer("pops 3 & 5!", at: 3, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "7 resolves both 3 and 5")),
                Curriculum.step(6, badge: "PUSH", title: "7 enters alone",
                    paragraphs: ["Nothing remains on the stack for `7` to pop, so `7` pushes on. End of array leaves `7` with answer `-1` (none)."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Answers", rows: [MetricRow(label: "Output", values: ["7, 3, 7, -1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["7", "3", "7", "-1"], done: [0, 1, 2, 3]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "Next greater for every element")),
                Curriculum.step(7, badge: "AMORTIZED", title: "Why the inner while loop is still O(n)",
                    paragraphs: ["Even though there is a `while` inside a `for`, every item is pushed **once** and popped **at most once** — at most `2n` stack operations total!"],
                    callout: StepCallout(label: "NOTICE", text: "Each element can only be popped once in its entire lifetime → O(n) total."),
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Total ops", rows: [MetricRow(label: "Pushes", values: ["n"]), MetricRow(label: "Pops", values: ["≤ n"]), MetricRow(label: "Total", values: ["O(n)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 2)),
                Curriculum.step(8, badge: "DONE", title: "Histograms, temperatures & spans",
                    paragraphs: ["Daily temperatures, stock span, trapping rainwater, and largest rectangle in a histogram all fall to a monotonic stack."],
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n)"], highlighted: true), MetricRow(label: "Space", values: ["O(n)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["5", "2", "3", "7"], done: [0, 1, 2, 3], heights: [1.1, 0.5, 0.7, 1.5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Linear time via monotonic invariant"))
            ]
        )
    }

    private static var monotonicQueueLesson: Lesson {
        let code = [
            "window_max(a, k):",
            "    dq ← deque()",
            "    for i, x in enumerate(a):",
            "        if dq.front ≤ i - k: dq.pop_front()",
            "        while dq not empty and a[dq.back] ≤ x: dq.pop_back()",
            "        dq.push_back(i)",
            "        if i ≥ k - 1: output a[dq.front]"
        ]
        return Curriculum.makeLesson(
            id: "monotonic-queue", chapterId: "04", index: 7, total: 7,
            title: "Monotonic Queue", subtitle: "The biggest in every window", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "The biggest in every window",
                    paragraphs: ["As a window of width 3 slides across `[4, 2, 7, 5, 1]`, we want the **maximum** at every position in O(1) amortized per step."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Deque", rows: [MetricRow(label: "Front = max", values: ["4"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "5", "1"], active: [0]), pointers: [], windowStart: 0, windowEnd: 2, target: nil, caption: "Window of width 3")),
                Curriculum.step(2, badge: "PUSH", title: "Keep contenders in decreasing order",
                    paragraphs: ["`2 < 4`, so `2` stays behind `4` in the deque — once `4` ages out of the window, `2` might become the max."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Deque", rows: [MetricRow(label: "Values", values: ["4", "2"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("4", state: .active), IsoBlockItem("2")], floatingItem: nil, topLabel: "MAX", bottomLabel: "BACK")),
                Curriculum.step(3, badge: "DOMINATE", title: "7 evicts smaller, older items",
                    paragraphs: ["`7` is bigger AND newer than both `2` and `4` — neither can EVER be the window max again! Pop both from the back and push `7`."],
                    callout: StepCallout(label: "NOTICE", text: "A newer, larger element permanently dominates everything smaller behind it."),
                    lines: [5, 6, 7],
                    cards: [Curriculum.kvCard("Window [4,2,7]", rows: [MetricRow(label: "Deque", values: ["7"]), MetricRow(label: "Window max", values: ["7"], highlighted: true)])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("7", state: .active)], floatingItem: nil, topLabel: "MAX = 7", bottomLabel: "BACK")),
                Curriculum.step(4, badge: "SLIDE", title: "Slide to [2, 7, 5]",
                    paragraphs: ["`5 < 7`, so `5` sits behind `7`. Front is still `7` → window max is `7`."],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Window [2,7,5]", rows: [MetricRow(label: "Deque", values: ["7", "5"]), MetricRow(label: "Window max", values: ["7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "5", "1"], active: [2], dimmed: [0]), pointers: [IsoPointer("max=7", at: 2, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: nil, caption: "Deque: [7, 5]")),
                Curriculum.step(5, badge: "EXPIRE", title: "Old front ages out",
                    paragraphs: ["Slide to `[7, 5, 1]`: `7` is still inside (`max = 7`). On the very next slide, `7` leaves the window and pops off the **front** in O(1), exposing `5`!"],
                    lines: [4, 7],
                    cards: [Curriculum.kvCard("Window [7,5,1]", rows: [MetricRow(label: "Deque", values: ["7", "5", "1"]), MetricRow(label: "Window max", values: ["7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "7", "5", "1"], active: [2], dimmed: [0, 1]), pointers: [IsoPointer("max=7", at: 2, above: true, accent: true)], windowStart: 2, windowEnd: 4, target: nil, caption: "Outputs: [7, 7, 7]")),
                Curriculum.step(6, badge: "DONE", title: "Every element enters and leaves once",
                    paragraphs: ["Total deque ops across the entire array ≤ `2n`, turning O(n · k) into crisp **O(n)**."],
                    lines: [4, 5, 6, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n)"], highlighted: true), MetricRow(label: "Space", values: ["O(k)"])])],
                    scene: .stackQueue(mode: .deque, items: [IsoBlockItem("7", state: .done), IsoBlockItem("5"), IsoBlockItem("1")], floatingItem: nil, topLabel: "EXPIRE", bottomLabel: "EVICT"))
            ]
        )
    }
}
