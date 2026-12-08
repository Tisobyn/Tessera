# Tessera

**Algorithms & Data Structures in 3D — Built 100% in Native Swift for macOS.**

![Platform](https://img.shields.io/badge/platform-macOS%2014%2B-0D9488?style=flat-square)
![Language](https://img.shields.io/badge/Swift-5.9%2B%20%7C%20SwiftUI-4F46E5?style=flat-square)
![Dependencies](https://img.shields.io/badge/dependencies-zero-14B8A6?style=flat-square)
![Curriculum](https://img.shields.io/badge/curriculum-14%20chapters%20%C2%B7%2086%20lessons%20%C2%B7%20529%20steps-0284C7?style=flat-square)

**Tessera** is a native macOS desktop learning studio that turns classic computer science concepts into step-by-step **2.5D isometric architectural visualizations**. Every diagram, animation, theme, and UI component is rendered directly with **SwiftUI** and **SwiftUI `Canvas`** — no WebView, no Electron, and zero external dependencies.

---

## Key Features

- **100% Native Swift & SwiftUI**: Compiles directly to an Apple Silicon / macOS binary with instant launch and smooth native rendering.
- **Complete 14-Chapter Curriculum**: **86 interactive lessons** and **529 visual steps**, starting from Big-O Notation all the way to Dynamic Programming, Bit Manipulation, and P vs NP.
- **Custom 2.5D Isometric Vector Engine**: 10 specialized animated scene renderers (Big-O stacks, array tracks, weighted/directed graphs, 2D grids & DP tables, trees & heaps, linked chains, stacks & queues, hash buckets, interval timelines, and binary bit switches) drawn on a blueprint dot-matrix canvas with vertical fluted shading and top-edge specular glints.
- **Step-Synchronized Inspector**:
  - Narrative explanations with highlighted callouts (`NOTICE`, `READ IT AS`, `RULE OF THUMB`, `PICTURE IT`)
  - Syntax-highlighted **Pseudocode** with step-synchronized active lines and operator highlighting (`←`, `≤`, `≥`, `≠`)
  - Live **State & Metrics** cards (`Steps taken`, `Search space`, `How far it stretches`, `Waiting their turn`, `Best known distance`, `The search`, `The items`, and more)
- **Obsidian Studio & Nordic Frost Themes**: Midnight slate-navy dark mode and architectural alabaster light mode, switchable live via `⌘⇧L`.
- **Companion Learning Modes**: Built-in **Practice** drills, **Reference** Big-O & Data Structure complexity tables, **Challenges**, and a **Progress** mastery dashboard with persistent `UserDefaults` tracking.
- **Fast macOS Navigation**: Slide-over **Curriculum** sidebar (`⌘\`), Spotlight-style **Quick Search** (`⌘K`) with recent lessons, and full keyboard stepping (`←` / `→`).

---

## Curriculum Overview (14 Chapters · 86 Lessons · 529 Steps)

| # | Chapter | Lessons | Highlights |
|---:|---|---:|---|
| `01` | **Foundations** | 4 | Big-O Notation, Memory & Pointers, Recursion, Divide & Conquer |
| `02` | **Arrays & Strings** | 10 | Dynamic Arrays, Two Pointers, Sliding Window, Prefix Sums, Kadane, KMP |
| `03` | **Linked Lists** | 6 | Singly & Doubly Linked Lists, Fast & Slow Pointers, Reversal, LRU Cache |
| `04` | **Stacks & Queues** | 7 | Balanced Brackets, Circular Buffer, Deques, Monotonic Stack & Queue |
| `05` | **Hashing** | 5 | Hash Tables, Collisions, Rehashing, Sets & Maps, Bloom Filters |
| `06` | **Trees** | 8 | Traversals, LCA, BST & Deletion, Balanced Trees (AVL/RB), Tries, Segment Trees |
| `07` | **Heaps** | 6 | Binary Heaps, O(n) Heapify, Priority Queues, Top-K, Stream Median, Heap Sort |
| `08` | **Graphs** | 13 | BFS, DFS, Topo Sort, SCC, Dijkstra, Bellman–Ford, Floyd–Warshall, Union-Find, MST |
| `09` | **Sorting & Searching** | 8 | Binary Search, Search on Answer, Merge/Quick Sort, Quickselect, Counting & Radix |
| `10` | **Greedy Algorithms** | 3 | Interval Scheduling, Huffman Coding, When Greedy Fails |
| `11` | **Backtracking** | 4 | Subsets, Permutations, N-Queens, Maze Solver |
| `12` | **Dynamic Programming** | 8 | Memoization, Tabulation, Grid Paths, 0/1 Knapsack, Coin Change, LIS, LCS, Edit Distance |
| `13` | **Bit Manipulation** | 3 | Bits & Masks, Bit Tricks, Bitsets |
| `14` | **Hard Problems** | 1 | P vs NP & NP-Completeness |

---

## Requirements

- **macOS 14.0 (Sonoma)** or later
- **Xcode 15+** (Swift 5.9+) to build from source

---

## Quick Start

### 1. Build & Package `Tessera.app`
Run the included packaging script to compile the release binary, generate the multi-resolution 3D faceted cube `AppIcon.icns`, and assemble a signed macOS app bundle:

```bash
./Scripts/build_app.sh
open Tessera.app
```

### 2. Run in Xcode
Open `Package.swift` directly in Xcode and press `⌘R`:

```bash
open Package.swift
```

---

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `→` | Next step (or advance to the next lesson on the final step) |
| `←` | Previous step |
| `⌘K` | Open Quick Search modal (`↑`/`↓` navigate, `↵` open, `Esc` close) |
| `⌘\` | Toggle Curriculum sidebar |
| `⌘⇧L` | Switch between Obsidian Studio (Dark) and Nordic Frost (Light) themes |
| `Esc` | Dismiss active sidebar or modal |

---

## Project Architecture

```text
Tessera/
├── Package.swift                        # SwiftPM manifest (macOS 14+, zero external deps)
├── Scripts/
│   └── build_app.sh                     # Release builder, CoreGraphics icon generator & .app packager
└── Sources/
    └── Tessera/
        ├── TesseraApp.swift             # @main SwiftUI App & native macOS menu commands
        ├── Theme/
        │   └── Theme.swift              # Obsidian Studio (dark) & Nordic Frost (light) design tokens
        ├── Models/
        │   ├── CourseModels.swift       # Chapters, lessons, steps, state cards & 10 isometric scene specs
        │   └── AppState.swift           # @Observable state, navigation & UserDefaults persistence
        ├── Data/
        │   ├── Curriculum.swift         # Master 14-chapter registry & lesson factory helpers
        │   ├── LessonsPart1_Foundations.swift   # Chapters 01–04 (27 lessons)
        │   ├── LessonsPart2_Structures.swift    # Chapters 05–08 (32 lessons)
        │   └── LessonsPart3_Algorithms.swift    # Chapters 09–14 (27 lessons)
        ├── Engine/
        │   ├── IsometricPrimitives.swift # 30° projection, fluted 3D boxes, blueprint grid & emblems
        │   └── IsometricSceneView.swift  # SwiftUI Canvas renderers for all 10 scene archetypes
        └── Views/
            ├── MainWorkspaceView.swift  # Root layout, overlays, toasts & keyboard bindings
            ├── TopBarView.swift         # Brand mark, segmented nav pills, search & theme toggle
            ├── LessonStageView.swift    # Lesson header, isometric canvas & step timeline bar
            ├── InspectorColumnView.swift # Narrative card, syntax-highlighted pseudocode & state cards
            ├── CourseDrawerView.swift   # Slide-over curriculum accordion & progress meter
            ├── SearchModalView.swift    # ⌘K search modal with recent lessons & chapter groups
            └── ExtraTabsView.swift      # Practice drills, Reference tables, Challenges & Progress
```

---

## License

MIT License — feel free to learn from, customize, and extend **Tessera**.
