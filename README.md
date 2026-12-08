<p align="center">
  <img src="docs/screenshots/icon.png" width="112" height="112" alt="Tessera App Icon" />
</p>

<h1 align="center">Tessera</h1>

<p align="center">
  <strong>Algorithms &amp; Data Structures in 3D — Built 100% in Native Swift for macOS.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B-0D9488?style=flat-square" alt="macOS 14+" />
  <img src="https://img.shields.io/badge/Swift-5.9%2B%20%7C%20SwiftUI-4F46E5?style=flat-square" alt="Swift & SwiftUI" />
  <img src="https://img.shields.io/badge/dependencies-zero-14B8A6?style=flat-square" alt="Zero Dependencies" />
  <img src="https://img.shields.io/badge/curriculum-14%20chapters%20%C2%B7%2086%20lessons%20%C2%B7%20529%20steps-0284C7?style=flat-square" alt="Curriculum" />
  <img src="https://img.shields.io/badge/license-MIT-334155?style=flat-square" alt="MIT License" />
</p>

<p align="center">
  <img src="docs/screenshots/dark-binary-search.png" alt="Tessera — Binary Search in Obsidian Studio Dark Mode" width="100%" />
</p>

---

**Tessera** is a native macOS desktop learning studio that turns classic computer science concepts into interactive, step-by-step **2.5D isometric architectural visualizations**. Every diagram, transition, theme, and UI component is rendered directly with **SwiftUI** and **SwiftUI `Canvas`** — no WebView, no Electron, and zero external dependencies.

---

## Screenshots

### Obsidian Studio (Dark Mode) & Nordic Frost (Light Mode)

| Big-O Notation (Dark Mode) | Breadth-First Search (Light Mode) |
| :---: | :---: |
| ![Big-O Notation in Dark Mode](docs/screenshots/dark-big-o.png) | ![Breadth-First Search in Light Mode](docs/screenshots/light-bfs.png) |

### 3D Dynamic Programming & Spotlight Quick Search (`⌘K`)

| 0/1 Knapsack DP Table | Quick Search Modal (`⌘K`) |
| :---: | :---: |
| ![0/1 Knapsack 3D DP Table](docs/screenshots/dark-knapsack.png) | ![Quick Search Modal](docs/screenshots/search-modal.png) |

---

## Key Features

- **100% Native Swift & SwiftUI**: Compiles directly to an Apple Silicon / macOS binary with instant launch and buttery-smooth native rendering.
- **Complete 14-Chapter Curriculum**: **86 interactive lessons** and **529 visual steps**, progressing from Big-O Notation and Memory & Pointers all the way to Dynamic Programming, Bit Manipulation, and P vs NP.
- **Custom 2.5D Isometric Vector Engine**: 10 specialized animated scene renderers drawn on a blueprint dot-matrix canvas with vertical fluted shading and top-edge specular glints:
  - Stepped Big-O complexity stacks
  - Array tracks with floating targets, sliding windows, and pointers
  - Weighted & directed graph networks with distance badges
  - 2D isometric grids, chessboards (N-Queens), mazes, and DP tables (Knapsack, Edit Distance, LCS)
  - Trees, tries, segment trees, and binary heaps
  - Singly & doubly linked pointer chains
  - LIFO stack towers & FIFO/deque channels
  - Hash prisms & bucket tables
  - Interval scheduling timelines
  - Binary bit-switch rows
- **Step-Synchronized Inspector**:
  - Concise narrative cards with highlighted callouts (`NOTICE`, `READ IT AS`, `RULE OF THUMB`, `PICTURE IT`)
  - Syntax-highlighted **Pseudocode** with step-synchronized active lines and operator highlighting (`←`, `≤`, `≥`, `≠`)
  - Live **State & Metrics** cards (`Steps taken`, `Search space`, `How far it stretches`, `Waiting their turn`, `Best known distance`, `The search`, `The items`, and more)
- **Dual Themes**: **Obsidian Studio** (deep midnight slate-navy with electric teal & indigo) and **Nordic Frost** (cool architectural alabaster with crisp white cards), switchable live via `⌘⇧L`.
- **Companion Learning Modes**: Built-in **Practice** drills, **Reference** Big-O & Data Structure complexity tables, **Challenges**, and a **Progress** mastery dashboard with persistent `UserDefaults` tracking.
- **Keyboard-First macOS Workflow**: Slide-over **Curriculum** sidebar (`⌘\`), Spotlight-style **Quick Search** (`⌘K`) with recent lessons, and instant step navigation (`←` / `→`).

---

## Curriculum Overview (14 Chapters · 86 Lessons · 529 Steps)

| # | Chapter | Lessons | Topics Covered |
|---:|---|---:|---|
| `01` | **Foundations** | 4 | Big-O Notation, Memory & Pointers, Recursion, Divide & Conquer |
| `02` | **Arrays & Strings** | 10 | Arrays, Dynamic Arrays, Two Pointers, Sliding Window, Prefix Sums, Maximum Subarray, Merge Intervals, Pattern Matching, KMP Search, 2D Arrays |
| `03` | **Linked Lists** | 6 | Singly Linked Lists, Doubly Linked Lists, Fast & Slow Pointers, Reversing a List, Merging Sorted Lists, LRU Cache |
| `04` | **Stacks & Queues** | 7 | Stacks, Balanced Brackets, Queues, Circular Buffer, Deques, Monotonic Stack, Monotonic Queue |
| `05` | **Hashing** | 5 | Hash Tables, Collision Handling, Resizing & Rehashing, Sets & Maps, Bloom Filters |
| `06` | **Trees** | 8 | Binary Trees, Tree Traversals, Lowest Common Ancestor, Binary Search Trees, BST Deletion, Balanced Trees, Tries, Segment Trees |
| `07` | **Heaps** | 6 | Binary Heaps, Building a Heap, Priority Queues, Top-K Problems, Median of a Stream, Heap Sort |
| `08` | **Graphs** | 13 | Graph Representation, BFS, DFS, Connected Components, Cycle Detection, Topological Sort, SCC, Shortest Paths (Dijkstra), Bellman–Ford, Floyd–Warshall, Union-Find, MST (Kruskal), Prim's Algorithm |
| `09` | **Sorting & Searching** | 8 | Binary Search, Binary Search on the Answer, Simple Sorts, Merge Sort, Quick Sort, Quickselect, Counting & Radix Sort, Stability & the Sorting Limit |
| `10` | **Greedy Algorithms** | 3 | Interval Scheduling, Huffman Coding, When Greedy Fails |
| `11` | **Backtracking** | 4 | Subsets, Permutations, N-Queens, Solving a Maze |
| `12` | **Dynamic Programming** | 8 | Memoization, Tabulation, Grid Paths, Knapsack, Coin Change, Longest Increasing Subsequence, Sequences (LCS), Edit Distance |
| `13` | **Bit Manipulation** | 3 | Bits & Masks, Bit Tricks, Bitsets |
| `14` | **Hard Problems** | 1 | P vs NP |

---

## Requirements

- **macOS 14.0 (Sonoma)** or later
- **Xcode 15+** (Swift 5.9+) to build from source

---

## Quick Start

### Build & Launch `Tessera.app`
The included build script compiles a release binary, programmatically renders the multi-resolution 3D faceted cube `AppIcon.icns`, and packages a signed `Tessera.app` bundle:

```bash
./Scripts/build_app.sh
open Tessera.app
```

### Open in Xcode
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
├── docs/
│   └── screenshots/                     # App icon & Retina UI showcase screenshots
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
