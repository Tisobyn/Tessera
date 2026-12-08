import Foundation

// MARK: - Course Hierarchy

enum ChapterEmblemKind: String, Hashable {
    case stairs
    case arrayRail
    case linkedBlocks
    case stackTower
    case hashPrism
    case treeNodes
    case heapPyramid
    case graphBridge
    case sortSlope
    case intervalBars
    case chessGrid
    case dpTable
    case bitRow
    case hardCube
}

struct Chapter: Identifiable, Hashable {
    let id: String
    let number: String
    let title: String
    let emblem: ChapterEmblemKind
    let lessons: [Lesson]
}

struct Lesson: Identifiable, Hashable {
    let id: String
    let chapterId: String
    let indexInChapter: Int
    let totalInChapter: Int
    let title: String
    let subtitle: String
    let pseudocode: [String]
    let steps: [LessonStep]
}

struct StepCallout: Hashable {
    let label: String
    let text: String
}

struct LessonStep: Identifiable, Hashable {
    let id: Int
    let badge: String
    let title: String
    let paragraphs: [String]
    let callout: StepCallout?
    let highlightedLines: Set<Int>
    let stateCards: [StateCard]
    let scene: IsometricSceneSpec
}

// MARK: - Live State & Metrics Cards

struct StateCard: Identifiable, Hashable {
    let id: String
    let title: String
    let badge: String?
    let footer: String?
    let content: StateCardContent

    init(
        title: String,
        badge: String? = nil,
        footer: String? = nil,
        content: StateCardContent
    ) {
        self.id = title + (badge ?? "")
        self.title = title
        self.badge = badge
        self.footer = footer
        self.content = content
    }
}

enum StateCardContent: Hashable {
    case keyValues([MetricRow])
    case searchSpace(items: [SearchSpaceItem], summaryBold: String, summaryRest: String, trail: [String])
    case bars(subtitle: String?, rows: [BarMetricRow])
    case badgeGroups([BadgeGroupRow])
}

struct MetricRow: Identifiable, Hashable {
    let id: String
    let label: String
    let subtitle: String?
    let values: [String]
    let progress: Double?
    let highlighted: Bool

    init(
        label: String,
        subtitle: String? = nil,
        values: [String],
        progress: Double? = nil,
        highlighted: Bool = false
    ) {
        self.id = label + (subtitle ?? "")
        self.label = label
        self.subtitle = subtitle
        self.values = values
        self.progress = progress
        self.highlighted = highlighted
    }
}

enum SearchItemState: Hashable {
    case eliminated
    case candidate
    case mid
    case found
}

struct SearchSpaceItem: Identifiable, Hashable {
    let id: Int
    let label: String
    let state: SearchItemState
}

struct BarMetricRow: Identifiable, Hashable {
    let id: String
    let boldPrefix: String
    let mutedSuffix: String
    let ratio: Double
    let valueLabel: String

    init(boldPrefix: String, mutedSuffix: String, ratio: Double, valueLabel: String) {
        self.id = boldPrefix + valueLabel
        self.boldPrefix = boldPrefix
        self.mutedSuffix = mutedSuffix
        self.ratio = ratio
        self.valueLabel = valueLabel
    }
}

struct BadgeChip: Identifiable, Hashable {
    let id: String
    let text: String
    let highlighted: Bool

    init(_ text: String, highlighted: Bool = false) {
        self.id = text + (highlighted ? "_h" : "")
        self.text = text
        self.highlighted = highlighted
    }
}

struct BadgeGroupRow: Identifiable, Hashable {
    let id: String
    let label: String
    let subtitle: String?
    let chips: [BadgeChip]
    let highlighted: Bool

    init(label: String, subtitle: String? = nil, chips: [BadgeChip], highlighted: Bool = false) {
        self.id = label
        self.label = label
        self.subtitle = subtitle
        self.chips = chips
        self.highlighted = highlighted
    }
}

// MARK: - 2.5D Isometric Scene Specifications

enum IsoBlockState: Hashable {
    case normal
    case active
    case dimmed
    case done
    case empty
    case warning
}

struct IsoArrayCell: Hashable {
    let value: String
    let indexLabel: String?
    let state: IsoBlockState
    let heightScale: Double

    init(_ value: String, index: String? = nil, state: IsoBlockState = .normal, height: Double = 1.0) {
        self.value = value
        self.indexLabel = index
        self.state = state
        self.heightScale = height
    }
}

struct IsoPointer: Hashable {
    let label: String
    let index: Int
    let above: Bool
    let accent: Bool

    init(_ label: String, at index: Int, above: Bool = false, accent: Bool = false) {
        self.label = label
        self.index = index
        self.above = above
        self.accent = accent
    }
}

struct IsoGraphNode: Hashable {
    let id: String
    let gx: Double
    let gy: Double
    let badge: String?
    let state: IsoBlockState
    let hasDot: Bool

    init(_ id: String, x: Double, y: Double, badge: String? = nil, state: IsoBlockState = .normal, hasDot: Bool = false) {
        self.id = id
        self.gx = x
        self.gy = y
        self.badge = badge
        self.state = state
        self.hasDot = hasDot
    }
}

struct IsoGraphEdge: Hashable {
    let from: String
    let to: String
    let weight: String?
    let active: Bool
    let dimmed: Bool

    init(_ from: String, _ to: String, weight: String? = nil, active: Bool = false, dimmed: Bool = false) {
        self.from = from
        self.to = to
        self.weight = weight
        self.active = active
        self.dimmed = dimmed
    }
}

struct IsoGridCell: Hashable {
    let row: Int
    let col: Int
    let label: String
    let state: IsoBlockState
    let height: Double

    init(row: Int, col: Int, label: String = "", state: IsoBlockState = .normal, height: Double = 0.85) {
        self.row = row
        self.col = col
        self.label = label
        self.state = state
        self.height = height
    }
}

struct IsoTreeNode: Hashable {
    let id: String
    let label: String
    let level: Int
    let slot: Double   // 0.0 ... 1.0 horizontal position
    let badge: String?
    let state: IsoBlockState

    init(_ id: String, label: String? = nil, level: Int, slot: Double, badge: String? = nil, state: IsoBlockState = .normal) {
        self.id = id
        self.label = label ?? id
        self.level = level
        self.slot = slot
        self.badge = badge
        self.state = state
    }
}

struct IsoTreeEdge: Hashable {
    let from: String
    let to: String
    let active: Bool
    let label: String?

    init(_ from: String, _ to: String, active: Bool = false, label: String? = nil) {
        self.from = from
        self.to = to
        self.active = active
        self.label = label
    }
}

struct IsoChainNode: Hashable {
    let value: String
    let sublabel: String?
    let state: IsoBlockState

    init(_ value: String, sub: String? = nil, state: IsoBlockState = .normal) {
        self.value = value
        self.sublabel = sub
        self.state = state
    }
}

struct IsoChainLink: Hashable {
    let from: Int
    let to: Int
    let active: Bool
    let reversed: Bool
    let curved: Bool

    init(_ from: Int, _ to: Int, active: Bool = false, reversed: Bool = false, curved: Bool = false) {
        self.from = from
        self.to = to
        self.active = active
        self.reversed = reversed
        self.curved = curved
    }
}

enum StackQueueMode: Hashable {
    case stack
    case queue
    case deque
}

struct IsoBlockItem: Hashable {
    let label: String
    let badge: String?
    let state: IsoBlockState

    init(_ label: String, badge: String? = nil, state: IsoBlockState = .normal) {
        self.label = label
        self.badge = badge
        self.state = state
    }
}

struct IsoHashKey: Hashable {
    let label: String
    let targetBucket: Int
    let active: Bool
}

struct IsoHashBucket: Hashable {
    let index: Int
    let entries: [String]
    let state: IsoBlockState
}

struct IsoIntervalBar: Hashable {
    let label: String
    let start: Double
    let end: Double
    let lane: Int
    let state: IsoBlockState
}

struct IsoBitRow: Hashable {
    let title: String
    let bits: [Int]
    let highlightMask: [Bool]

    init(title: String, bits: [Int], highlightMask: [Bool]? = nil) {
        self.title = title
        self.bits = bits
        self.highlightMask = highlightMask ?? Array(repeating: false, count: bits.count)
    }
}

enum IsometricSceneSpec: Hashable {
    case bigOStacks(n: Int, counts: [Int], highlightedIndex: Int?)
    case arrayTrack(cells: [IsoArrayCell], pointers: [IsoPointer], windowStart: Int?, windowEnd: Int?, target: String?, caption: String?)
    case graphNetwork(nodes: [IsoGraphNode], edges: [IsoGraphEdge], directed: Bool)
    case gridBoard(rows: Int, cols: Int, rowLabels: [String], colLabels: [String], cells: [IsoGridCell], highlightRow: Int?)
    case treeHierarchy(nodes: [IsoTreeNode], edges: [IsoTreeEdge], callout: String?)
    case linkedChain(nodes: [IsoChainNode], links: [IsoChainLink], pointers: [IsoPointer], doubly: Bool)
    case stackQueue(mode: StackQueueMode, items: [IsoBlockItem], floatingItem: String?, topLabel: String?, bottomLabel: String?)
    case hashBuckets(keys: [IsoHashKey], buckets: [IsoHashBucket], functionLabel: String)
    case intervalTimeline(intervals: [IsoIntervalBar], maxTick: Int, sweepX: Double?)
    case bitSwitches(rows: [IsoBitRow], opLabel: String?, resultLabel: String?)
}
