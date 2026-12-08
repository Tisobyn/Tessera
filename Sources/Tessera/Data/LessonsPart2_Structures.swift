import Foundation

enum LessonsPart2 {

    // MARK: - 05 · Hashing (5 lessons)

    static let hashing: [Lesson] = [
        hashTablesLesson,
        collisionHandlingLesson,
        resizingLesson,
        setsAndMapsLesson,
        bloomFiltersLesson
    ]

    private static var hashTablesLesson: Lesson {
        let code = [
            "put(key, val):",
            "    idx ← hash(key) mod buckets.length",
            "    buckets[idx] ← (key, val)",
            "get(key):",
            "    idx ← hash(key) mod buckets.length",
            "    return buckets[idx]"
        ]
        return Curriculum.makeLesson(
            id: "hash-tables", chapterId: "05", index: 1, total: 5,
            title: "Hash Tables", subtitle: "Find without searching", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Find without searching",
                    paragraphs: ["Arrays give O(1) lookup by **number**. A **hash table** turns any key (`\"cat\"`, `\"ada\"`) into a bucket index via a deterministic **hash function**."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Hash lookup", rows: [MetricRow(label: "hash(\"cat\") mod 4", values: ["bucket 2"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "cat", targetBucket: 2, active: true)], buckets: [IsoHashBucket(index: 0, entries: [], state: .empty), IsoHashBucket(index: 1, entries: [], state: .empty), IsoHashBucket(index: 2, entries: ["cat:9"], state: .active), IsoHashBucket(index: 3, entries: [], state: .empty)], functionLabel: "hash")),
                Curriculum.step(2, badge: "INSERT", title: "Spread keys across buckets",
                    paragraphs: ["A good hash function scrambles keys uniformly so `\"dog\"`, `\"cat\"`, and `\"fox\"` land in different buckets."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Buckets", rows: [MetricRow(label: "Occupied", values: ["3 / 4"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "dog", targetBucket: 0, active: false), IsoHashKey(label: "cat", targetBucket: 2, active: false), IsoHashKey(label: "fox", targetBucket: 3, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["dog:4"], state: .normal), IsoHashBucket(index: 1, entries: [], state: .empty), IsoHashBucket(index: 2, entries: ["cat:9"], state: .normal), IsoHashBucket(index: 3, entries: ["fox:7"], state: .active)], functionLabel: "hash")),
                Curriculum.step(3, badge: "LOOKUP", title: "Direct jump on get()",
                    paragraphs: ["To look up `\"cat\"`, run the exact same `hash(\"cat\") mod 4 = 2` and jump straight to bucket 2 in **O(1)**."],
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("get(\"cat\")", rows: [MetricRow(label: "Bucket", values: ["2"]), MetricRow(label: "Value", values: ["9"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "cat?", targetBucket: 2, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["dog:4"], state: .dimmed), IsoHashBucket(index: 1, entries: [], state: .empty), IsoHashBucket(index: 2, entries: ["cat:9"], state: .active), IsoHashBucket(index: 3, entries: ["fox:7"], state: .dimmed)], functionLabel: "hash")),
                Curriculum.step(4, badge: "DETERMINISM", title: "Same key must always give same bucket",
                    paragraphs: ["A hash function must be **deterministic** and fast. If you mutate a key after inserting it, its hash changes and it vanishes inside the table."],
                    callout: StepCallout(label: "NOTICE", text: "That is why hash map keys should always be immutable values."),
                    lines: [2, 5],
                    cards: [Curriculum.kvCard("Requirements", rows: [MetricRow(label: "Deterministic", values: ["Always"]), MetricRow(label: "Uniform spread", values: ["Low collisions"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "cat", targetBucket: 2, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["dog:4"], state: .normal), IsoHashBucket(index: 1, entries: ["owl:2"], state: .normal), IsoHashBucket(index: 2, entries: ["cat:9"], state: .active), IsoHashBucket(index: 3, entries: ["fox:7"], state: .normal)], functionLabel: "hash")),
                Curriculum.step(5, badge: "COST", title: "Average O(1), worst O(n)",
                    paragraphs: ["With well-spread hashes and enough buckets, insert, lookup, and delete all average **O(1)**. Only collisions can slow them down."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Average", values: ["O(1)"], highlighted: true), MetricRow(label: "All collide", values: ["O(n)"])])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "owl", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["dog:4"], state: .done), IsoHashBucket(index: 1, entries: ["owl:2"], state: .active), IsoHashBucket(index: 2, entries: ["cat:9"], state: .done), IsoHashBucket(index: 3, entries: ["fox:7"], state: .done)], functionLabel: "O(1)")),
                Curriculum.step(6, badge: "DONE", title: "The workhorse of modern software",
                    paragraphs: ["Dictionaries, objects, caches, indexes, and frequency counters all rest on hash tables."],
                    lines: [1, 6],
                    cards: [Curriculum.kvCard("Next", rows: [MetricRow(label: "What if two keys share a bucket?", values: ["Collision Handling"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "key", targetBucket: 2, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["dog"], state: .done), IsoHashBucket(index: 1, entries: ["owl"], state: .done), IsoHashBucket(index: 2, entries: ["cat"], state: .active), IsoHashBucket(index: 3, entries: ["fox"], state: .done)], functionLabel: "hash"))
            ]
        )
    }

    private static var collisionHandlingLesson: Lesson {
        let code = [
            "// Strategy 1: Separate Chaining",
            "buckets[idx].append((key, val))",
            "// Strategy 2: Linear Probing",
            "while buckets[idx] is occupied:",
            "    idx ← (idx + 1) mod cap"
        ]
        return Curriculum.makeLesson(
            id: "collision-handling", chapterId: "05", index: 2, total: 5,
            title: "Collision Handling", subtitle: "Two keys, one bucket", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Two keys, one bucket",
                    paragraphs: ["There are far more possible keys than buckets, so eventually two different keys hash to the **same bucket** — a collision."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Collision!", rows: [MetricRow(label: "hash(\"ant\")", values: ["bucket 1"]), MetricRow(label: "hash(\"bee\")", values: ["bucket 1"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "ant", targetBucket: 1, active: false), IsoHashKey(label: "bee", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: [], state: .empty), IsoHashBucket(index: 1, entries: ["ant"], state: .warning), IsoHashBucket(index: 2, entries: ["cat"], state: .normal), IsoHashBucket(index: 3, entries: [], state: .empty)], functionLabel: "hash")),
                Curriculum.step(2, badge: "CHAINING", title: "Separate chaining: keep a mini-list",
                    paragraphs: ["Each bucket holds a tiny linked list or array of entries. `\"bee\"` simply joins `\"ant\"` inside bucket 1."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Chaining", rows: [MetricRow(label: "Bucket 1", values: ["ant → bee"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "bee", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: [], state: .empty), IsoHashBucket(index: 1, entries: ["ant", "bee"], state: .active), IsoHashBucket(index: 2, entries: ["cat"], state: .normal), IsoHashBucket(index: 3, entries: [], state: .empty)], functionLabel: "chain")),
                Curriculum.step(3, badge: "PROBING", title: "Open addressing: probe the next slot",
                    paragraphs: ["Instead of extra lists, **linear probing** stores everything directly in the table array. Bucket 1 is full, bucket 2 is full, so `\"bee\"` steps into bucket 3!"],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Linear probe", rows: [MetricRow(label: "Probe path", values: ["1 → 2 → 3"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "ant", "cat", "bee"], active: [3], done: [1, 2], empty: [0]), pointers: [IsoPointer("start 1", at: 1, above: false, accent: false), IsoPointer("lands at 3", at: 3, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: nil, caption: "Probe until empty slot")),
                Curriculum.step(4, badge: "TOMBSTONE", title: "Deleting in linear probing",
                    paragraphs: ["If you delete `\"cat\"` at index 2 and leave it blank, searching for `\"bee\"` would stop at 2 and think `\"bee\"` is missing! Mark deleted slots with a **tombstone**."],
                    callout: StepCallout(label: "NOTICE", text: "Tombstones tell probes to keep looking while letting inserts reuse the slot."),
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Tombstone", rows: [MetricRow(label: "Slot 2", values: ["† deleted"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "ant", "†", "bee"], active: [2, 3], empty: [0]), pointers: [IsoPointer("skip †", at: 2, above: true, accent: true)], windowStart: 1, windowEnd: 3, target: nil, caption: "Search crosses tombstone to find bee")),
                Curriculum.step(5, badge: "CLUSTERING", title: "Keep load factor low",
                    paragraphs: ["As a table fills up, probe chains clump together. Keeping load factor `n / cap ≤ 0.7` keeps average probes near 1–2."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Load factor α", rows: [MetricRow(label: "α = 0.5", values: ["~1.5 probes"]), MetricRow(label: "α = 0.95", values: ["~10+ probes"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["dog", "ant", "cat", "bee", ""], active: [0, 1, 2, 3], empty: [4]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "α = 4/5 = 0.80 (crowded)")),
                Curriculum.step(6, badge: "DONE", title: "Chaining vs Open Addressing",
                    paragraphs: ["Chaining handles high load factors gracefully; open addressing avoids pointer overhead and wins on CPU cache locality."],
                    lines: [2, 5],
                    cards: [Curriculum.kvCard("Compare", rows: [MetricRow(label: "Chaining", values: ["Simple deletes"]), MetricRow(label: "Probing", values: ["Cache-friendly"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "ok", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["dog"], state: .done), IsoHashBucket(index: 1, entries: ["ant", "bee"], state: .active), IsoHashBucket(index: 2, entries: ["cat"], state: .done), IsoHashBucket(index: 3, entries: ["fox"], state: .done)], functionLabel: "hash"))
            ]
        )
    }

    private static var resizingLesson: Lesson {
        let code = [
            "if size / capacity > 0.75:",
            "    new_table ← array of size 2 × capacity",
            "    for each (k, v) in old_table:",
            "        re-insert (k, v) using hash(k) mod new_cap"
        ]
        return Curriculum.makeLesson(
            id: "resizing", chapterId: "05", index: 3, total: 5,
            title: "Resizing & Rehashing", subtitle: "A table filling up", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A table filling up",
                    paragraphs: ["When a hash table gets crowded (`load > 0.75`), collisions spike. Just like dynamic arrays, we allocate a **2× larger** bucket array."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Load factor", rows: [MetricRow(label: "Items / Buckets", values: ["3 / 4 = 0.75"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", ""], active: [0, 1, 2], empty: [3]), pointers: [IsoPointer("75% full", at: 2, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "Threshold reached")),
                Curriculum.step(2, badge: "WHY REHASH?", title: "You cannot just copy buckets over",
                    paragraphs: ["Because bucket indices use `hash(k) mod capacity`, doubling `capacity` from 4 to 8 changes where keys belong! Every key must be **rehashed**."],
                    callout: StepCallout(label: "NOTICE", text: "A key with hash 6 sat at 6 mod 4 = 2, but now belongs at 6 mod 8 = 6."),
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Modulus changed", rows: [MetricRow(label: "6 mod 4", values: ["2"]), MetricRow(label: "6 mod 8", values: ["6"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "h=6", targetBucket: 3, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["h=8"], state: .normal), IsoHashBucket(index: 1, entries: [], state: .empty), IsoHashBucket(index: 2, entries: ["h=2"], state: .normal), IsoHashBucket(index: 3, entries: ["h=6"], state: .active)], functionLabel: "mod 8")),
                Curriculum.step(3, badge: "SPREAD", title: "Collisions vanish after rehashing",
                    paragraphs: ["Keys that previously collided now split cleanly across twice as many buckets, restoring crisp O(1) lookups."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("After resize", rows: [MetricRow(label: "Load factor", values: ["3 / 8 = 0.375"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "A", "", "B", "", "", "C", ""], active: [1, 3, 6], empty: [0, 2, 4, 5, 7]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Plenty of breathing room")),
                Curriculum.step(4, badge: "AMORTIZED", title: "Still O(1) amortized per insert",
                    paragraphs: ["Doubling means resizes happen exponentially less often, so the occasional O(n) rehash averages out to O(1) per insert."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Amortized", rows: [MetricRow(label: "Single rehash", values: ["O(n)"]), MetricRow(label: "Average insert", values: ["O(1)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 0)),
                Curriculum.step(5, badge: "DONE", title: "Pre-size when you know n",
                    paragraphs: ["If you already know you will insert 10,000 items, pre-allocating capacity avoids repeated rehashes entirely."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Pro tip", rows: [MetricRow(label: "Reserve capacity", values: ["0 rehashes"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["", "A", "", "B", "", "", "C", ""], done: [1, 3, 6], empty: [0, 2, 4, 5, 7]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Fast, sparse hash table"))
            ]
        )
    }

    private static var setsAndMapsLesson: Lesson {
        let code = [
            "seen ← Set()",
            "for x in items:",
            "    if x in seen: return duplicate",
            "    seen.add(x)",
            "freq[x] ← freq.get(x, 0) + 1"
        ]
        return Curriculum.makeLesson(
            id: "sets-and-maps", chapterId: "05", index: 4, total: 5,
            title: "Sets & Maps", subtitle: "A set", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A set",
                    paragraphs: ["A **Set** is a hash table storing keys with no duplicates. Membership checks (`x in seen`) take O(1) instead of scanning an array."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Set", rows: [MetricRow(label: "Contains?", values: ["O(1)"], highlighted: true), MetricRow(label: "Duplicates", values: ["Ignored"])])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "7", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["4"], state: .normal), IsoHashBucket(index: 1, entries: ["7"], state: .active), IsoHashBucket(index: 2, entries: ["2"], state: .normal)], functionLabel: "Set")),
                Curriculum.step(2, badge: "DUPLICATES", title: "Catching duplicates in one pass",
                    paragraphs: ["Instead of comparing every pair in O(n²), check `if x in seen` before adding `x`. One O(n) sweep catches the first repeat."],
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Input: 4, 7, 2, 7", rows: [MetricRow(label: "seen", values: ["{4, 7, 2}"]), MetricRow(label: "7 in seen?", values: ["YES!"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "7", "2", "7"], active: [1, 3], done: [0, 2]), pointers: [IsoPointer("duplicate!", at: 3, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Caught in O(n) total")),
                Curriculum.step(3, badge: "MAP", title: "A map pairs keys with values",
                    paragraphs: ["A **Map** (dictionary) attaches a payload to every key — like counting how often each word appears."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Frequency map", rows: [MetricRow(label: "a", values: ["3"], highlighted: true), MetricRow(label: "b", values: ["1"]), MetricRow(label: "c", values: ["2"])])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "a", targetBucket: 0, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["a → 3"], state: .active), IsoHashBucket(index: 1, entries: ["b → 1"], state: .normal), IsoHashBucket(index: 2, entries: ["c → 2"], state: .normal)], functionLabel: "Map")),
                Curriculum.step(4, badge: "TWO SUM", title: "Turning O(n²) Two-Sum into O(n)",
                    paragraphs: ["Need `a + b == 10`? As you scan `a`, check if `10 - a` is already in your map! A classic trade of O(n) memory for O(n) speed."],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Whenever an inner loop asks 'have I seen X before?', replace that loop with a Set or Map."),
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Target 10", rows: [MetricRow(label: "Saw 3", values: ["need 7"]), MetricRow(label: "Saw 7", values: ["3 in map! ✓"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "8", "1", "7"], active: [0, 3], dimmed: [1, 2]), pointers: [IsoPointer("stored", at: 0, above: false, accent: false), IsoPointer("10-7=3 ✓", at: 3, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: "10", caption: "O(n) Two-Sum")),
                Curriculum.step(5, badge: "SET OPS", title: "Union, intersection, difference",
                    paragraphs: ["Checking which users are in both list A and list B takes O(|A| + |B|) with a Set instead of O(|A| × |B|)."],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Set math", rows: [MetricRow(label: "Intersection", values: ["O(n + m)"], highlighted: true)])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "A ∩ B", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["1"], state: .dimmed), IsoHashBucket(index: 1, entries: ["3 ✓"], state: .active), IsoHashBucket(index: 2, entries: ["5"], state: .dimmed)], functionLabel: "∩")),
                Curriculum.step(6, badge: "DONE", title: "Space buys time",
                    paragraphs: ["Hash sets and maps are the single most common optimization tool in everyday engineering."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Lookup / Insert", values: ["O(1) avg"], highlighted: true), MetricRow(label: "Memory", values: ["O(n)"])])],
                    scene: .hashBuckets(keys: [IsoHashKey(label: "O(1)", targetBucket: 1, active: true)], buckets: [IsoHashBucket(index: 0, entries: ["k1:v1"], state: .done), IsoHashBucket(index: 1, entries: ["k2:v2"], state: .active), IsoHashBucket(index: 2, entries: ["k3:v3"], state: .done)], functionLabel: "Map"))
            ]
        )
    }

    private static var bloomFiltersLesson: Lesson {
        let code = [
            "add(x):",
            "    for h in [h1, h2, h3]:",
            "        bits[h(x) mod m] ← 1",
            "might_contain(x):",
            "    return all bits[h(x) mod m] == 1"
        ]
        return Curriculum.makeLesson(
            id: "bloom-filters", chapterId: "05", index: 5, total: 5,
            title: "Bloom Filters", subtitle: "A set that forgets the keys", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A set that forgets the keys",
                    paragraphs: ["What if storing a billion keys won’t fit in RAM? A **Bloom filter** keeps only a compact **bit array** — tiny memory, zero keys stored!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Bit array (8 bits)", rows: [MetricRow(label: "Memory", values: ["1 byte!"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "bits", bits: [0, 0, 0, 0, 0, 0, 0, 0])], opLabel: "EMPTY FILTER", resultLabel: "All bits start at 0")),
                Curriculum.step(2, badge: "ADD", title: "Flip k bits per item",
                    paragraphs: ["Adding `\"cat\"` runs two hashes (`h1 → 1`, `h2 → 5`) and flips both bits to `1`."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("add(\"cat\")", rows: [MetricRow(label: "h1(\"cat\")", values: ["bit 1"], highlighted: true), MetricRow(label: "h2(\"cat\")", values: ["bit 5"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "bits", bits: [0, 1, 0, 0, 0, 1, 0, 0], highlightMask: [false, true, false, false, false, true, false, false])], opLabel: "add(\"cat\")", resultLabel: "Flipped indices 1 and 5")),
                Curriculum.step(3, badge: "ADD", title: "Add another item",
                    paragraphs: ["Adding `\"dog\"` hashes to bits `3` and `5`. Bit `5` is already `1` — that’s fine, we leave it `1`."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("add(\"dog\")", rows: [MetricRow(label: "Set bits", values: ["1, 3, 5"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "bits", bits: [0, 1, 0, 1, 0, 1, 0, 0], highlightMask: [false, false, false, true, false, true, false, false])], opLabel: "add(\"dog\")", resultLabel: "Bits 1, 3, 5 are now 1")),
                Curriculum.step(4, badge: "DEFINITE NO", title: "A 0 bit guarantees absence",
                    paragraphs: ["Query `\"owl\"` → hashes to bits `1` and `6`. Bit `6` is `0`! Therefore `\"owl\"` is **100% definitely NOT** in the set."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Query \"owl\"", rows: [MetricRow(label: "Bits 1, 6", values: ["1, 0"]), MetricRow(label: "Answer", values: ["Definitely NO"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "bits", bits: [0, 1, 0, 1, 0, 1, 0, 0], highlightMask: [false, true, false, false, false, false, true, false])], opLabel: "owl → (1, 6)", resultLabel: "Bit 6 is 0 → guaranteed absent")),
                Curriculum.step(5, badge: "MAYBE", title: "False positives are possible",
                    paragraphs: ["Query `\"fox\"` → hashes to bits `1` and `3`. Both happen to be `1` (set by `cat` and `dog`)! The filter answers **\"Probably YES\"**."],
                    callout: StepCallout(label: "NOTICE", text: "Bloom filters NEVER have false negatives, only rare tunable false positives."),
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Query \"fox\"", rows: [MetricRow(label: "Bits 1, 3", values: ["1, 1"]), MetricRow(label: "Answer", values: ["Maybe (false +)"], highlighted: true)])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "bits", bits: [0, 1, 0, 1, 0, 1, 0, 0], highlightMask: [false, true, false, true, false, false, false, false])], opLabel: "fox → (1, 3)", resultLabel: "Both 1 → check disk to be sure")),
                Curriculum.step(6, badge: "DONE", title: "Guarding slow disk reads",
                    paragraphs: ["Databases (RocksDB, Cassandra) and browsers check a tiny Bloom filter in RAM before ever touching disk — skipping 99% of misses in O(k)."],
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "False negatives", values: ["0%"], highlighted: true), MetricRow(label: "Space", values: ["~10 bits/item"])])],
                    scene: .bitSwitches(rows: [IsoBitRow(title: "bits", bits: [0, 1, 0, 1, 0, 1, 0, 0])], opLabel: "O(k) TIME", resultLabel: "Massive memory savings"))
            ]
        )
    }

    // MARK: - 06 · Trees (8 lessons)

    static let trees: [Lesson] = [
        binaryTreesLesson,
        treeTraversalsLesson,
        lcaLesson,
        bstLesson,
        bstDeletionLesson,
        balancedTreesLesson,
        triesLesson,
        segmentTreesLesson
    ]

    private static var binaryTreesLesson: Lesson {
        let code = [
            "node = { val, left, right }",
            "height(node):",
            "    if node == null: return 0",
            "    return 1 + max(height(left), height(right))"
        ]
        return Curriculum.makeLesson(
            id: "binary-trees", chapterId: "06", index: 1, total: 8,
            title: "Binary Trees", subtitle: "One node, two children", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "One node, two children",
                    paragraphs: ["A **binary tree** starts at a single **root** node where every node branches to at most two children: `left` and `right`."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Anatomy", rows: [MetricRow(label: "Root", values: ["A"], highlighted: true), MetricRow(label: "Max children", values: ["2"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5, state: .active), IsoTreeNode("B", level: 1, slot: 0.28), IsoTreeNode("C", level: 1, slot: 0.72), IsoTreeNode("D", level: 2, slot: 0.16), IsoTreeNode("E", level: 2, slot: 0.40), IsoTreeNode("F", level: 2, slot: 0.84)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D"), IsoTreeEdge("B", "E"), IsoTreeEdge("C", "F")], callout: "Root at top, leaves at bottom")),
                Curriculum.step(2, badge: "LEAVES", title: "Leaves have no children",
                    paragraphs: ["Nodes `D`, `E`, and `F` have no children (`left = right = null`). They are the **leaves** where recursion stops."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Leaves", rows: [MetricRow(label: "Leaf nodes", values: ["D, E, F"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5), IsoTreeNode("B", level: 1, slot: 0.28), IsoTreeNode("C", level: 1, slot: 0.72), IsoTreeNode("D", level: 2, slot: 0.16, state: .active), IsoTreeNode("E", level: 2, slot: 0.40, state: .active), IsoTreeNode("F", level: 2, slot: 0.84, state: .active)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D"), IsoTreeEdge("B", "E"), IsoTreeEdge("C", "F")], callout: "Leaves terminate every path")),
                Curriculum.step(3, badge: "SUBTREE", title: "Every child is its own tree",
                    paragraphs: ["Cut off `B` and its descendants — that is a valid binary tree too! This self-similarity makes trees natural partners for **recursion**."],
                    lines: [2, 4],
                    cards: [Curriculum.kvCard("Subtree B", rows: [MetricRow(label: "Nodes", values: ["B, D, E"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5, state: .dimmed), IsoTreeNode("B", level: 1, slot: 0.28, state: .active), IsoTreeNode("C", level: 1, slot: 0.72, state: .dimmed), IsoTreeNode("D", level: 2, slot: 0.16, state: .active), IsoTreeNode("E", level: 2, slot: 0.40, state: .active), IsoTreeNode("F", level: 2, slot: 0.84, state: .dimmed)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D", active: true), IsoTreeEdge("B", "E", active: true), IsoTreeEdge("C", "F")], callout: "Left subtree of A")),
                Curriculum.step(4, badge: "HEIGHT", title: "Height grows logarithmically when balanced",
                    paragraphs: ["Each level doubles capacity: `1, 2, 4, 8, ...`. A balanced tree of 1,000,000 nodes has height only **20**!"],
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Height", rows: [MetricRow(label: "Balanced", values: ["O(log n)"], highlighted: true), MetricRow(label: "Chain (skewed)", values: ["O(n)"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5, badge: "h=3", state: .active), IsoTreeNode("B", level: 1, slot: 0.28, badge: "h=2"), IsoTreeNode("C", level: 1, slot: 0.72, badge: "h=2"), IsoTreeNode("D", level: 2, slot: 0.16, badge: "h=1"), IsoTreeNode("E", level: 2, slot: 0.40, badge: "h=1"), IsoTreeNode("F", level: 2, slot: 0.84, badge: "h=1")], edges: [IsoTreeEdge("A", "B", active: true), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D", active: true), IsoTreeEdge("B", "E"), IsoTreeEdge("C", "F")], callout: "Height = longest root-to-leaf path")),
                Curriculum.step(5, badge: "EDGES", title: "Always n − 1 edges",
                    paragraphs: ["Every node except the root has exactly one parent, so a tree with *n* nodes always has *n − 1* edges and **zero cycles**."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Invariant", rows: [MetricRow(label: "Nodes", values: ["6"]), MetricRow(label: "Edges", values: ["5 (n - 1)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5, state: .done), IsoTreeNode("B", level: 1, slot: 0.28, state: .done), IsoTreeNode("C", level: 1, slot: 0.72, state: .done), IsoTreeNode("D", level: 2, slot: 0.16, state: .done), IsoTreeNode("E", level: 2, slot: 0.40, state: .done), IsoTreeNode("F", level: 2, slot: 0.84, state: .done)], edges: [IsoTreeEdge("A", "B", active: true), IsoTreeEdge("A", "C", active: true), IsoTreeEdge("B", "D", active: true), IsoTreeEdge("B", "E", active: true), IsoTreeEdge("C", "F", active: true)], callout: "Unique path between any two nodes")),
                Curriculum.step(6, badge: "DONE", title: "Foundation of trees, heaps & tries",
                    paragraphs: ["Adding ordering rules turns binary trees into BSTs, Heaps, AVL trees, and Segment Trees."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Next", rows: [MetricRow(label: "Tree Traversals", values: ["Visit every node"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5, state: .active), IsoTreeNode("B", level: 1, slot: 0.28), IsoTreeNode("C", level: 1, slot: 0.72), IsoTreeNode("D", level: 2, slot: 0.16), IsoTreeNode("E", level: 2, slot: 0.40), IsoTreeNode("F", level: 2, slot: 0.84)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D"), IsoTreeEdge("B", "E"), IsoTreeEdge("C", "F")], callout: "Ready to traverse"))
            ]
        )
    }

    private static var treeTraversalsLesson: Lesson {
        let code = [
            "dfs(node):",
            "    if node == null: return",
            "    // Pre-order:  visit(node) here",
            "    dfs(node.left)",
            "    // In-order:   visit(node) here",
            "    dfs(node.right)",
            "    // Post-order: visit(node) here"
        ]
        return Curriculum.makeLesson(
            id: "tree-traversals", chapterId: "06", index: 2, total: 8,
            title: "Tree Traversals", subtitle: "Visit every node", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Visit every node",
                    paragraphs: ["Unlike a flat array, a tree has **four natural orders** to visit its nodes — three depth-first (`pre`, `in`, `post`) and one breadth-first (`level`)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Orders", rows: [MetricRow(label: "Time", values: ["O(n) each"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("1", level: 0, slot: 0.5, state: .active), IsoTreeNode("2", level: 1, slot: 0.28), IsoTreeNode("3", level: 1, slot: 0.72), IsoTreeNode("4", level: 2, slot: 0.16), IsoTreeNode("5", level: 2, slot: 0.40)], edges: [IsoTreeEdge("1", "2"), IsoTreeEdge("1", "3"), IsoTreeEdge("2", "4"), IsoTreeEdge("2", "5")], callout: "Four ways to walk the same tree")),
                Curriculum.step(2, badge: "PRE-ORDER", title: "Pre-order: Node → Left → Right",
                    paragraphs: ["Record the node **before** descending into its children: `1, 2, 4, 5, 3`. Great for copying or serializing a tree."],
                    lines: [3, 4, 6],
                    cards: [Curriculum.kvCard("Pre-order", rows: [MetricRow(label: "Order", values: ["1, 2, 4, 5, 3"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("1", level: 0, slot: 0.5, badge: "#1", state: .active), IsoTreeNode("2", level: 1, slot: 0.28, badge: "#2", state: .done), IsoTreeNode("3", level: 1, slot: 0.72, badge: "#5"), IsoTreeNode("4", level: 2, slot: 0.16, badge: "#3", state: .done), IsoTreeNode("5", level: 2, slot: 0.40, badge: "#4")], edges: [IsoTreeEdge("1", "2", active: true), IsoTreeEdge("1", "3"), IsoTreeEdge("2", "4", active: true), IsoTreeEdge("2", "5")], callout: "Root comes FIRST")),
                Curriculum.step(3, badge: "IN-ORDER", title: "In-order: Left → Node → Right",
                    paragraphs: ["Finish the left subtree, visit the node, then go right: `4, 2, 5, 1, 3`. On a Binary Search Tree, in-order yields values in **sorted order**!"],
                    lines: [4, 5, 6],
                    cards: [Curriculum.kvCard("In-order", rows: [MetricRow(label: "Order", values: ["4, 2, 5, 1, 3"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("1", level: 0, slot: 0.5, badge: "#4"), IsoTreeNode("2", level: 1, slot: 0.28, badge: "#2", state: .active), IsoTreeNode("3", level: 1, slot: 0.72, badge: "#5"), IsoTreeNode("4", level: 2, slot: 0.16, badge: "#1", state: .done), IsoTreeNode("5", level: 2, slot: 0.40, badge: "#3")], edges: [IsoTreeEdge("1", "2"), IsoTreeEdge("1", "3"), IsoTreeEdge("2", "4", active: true), IsoTreeEdge("2", "5", active: true)], callout: "Left, then parent, then right")),
                Curriculum.step(4, badge: "POST-ORDER", title: "Post-order: Left → Right → Node",
                    paragraphs: ["Children finish **before** their parent: `4, 5, 2, 3, 1`. Ideal for computing heights, subtree sums, or freeing memory bottom-up."],
                    lines: [4, 6, 7],
                    cards: [Curriculum.kvCard("Post-order", rows: [MetricRow(label: "Order", values: ["4, 5, 2, 3, 1"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("1", level: 0, slot: 0.5, badge: "#5", state: .active), IsoTreeNode("2", level: 1, slot: 0.28, badge: "#3", state: .done), IsoTreeNode("3", level: 1, slot: 0.72, badge: "#4", state: .done), IsoTreeNode("4", level: 2, slot: 0.16, badge: "#1", state: .done), IsoTreeNode("5", level: 2, slot: 0.40, badge: "#2", state: .done)], edges: [IsoTreeEdge("1", "2", active: true), IsoTreeEdge("1", "3", active: true), IsoTreeEdge("2", "4"), IsoTreeEdge("2", "5")], callout: "Root comes LAST")),
                Curriculum.step(5, badge: "LEVEL-ORDER", title: "Level-order: row by row (BFS)",
                    paragraphs: ["Using a **queue**, visit depth 0, then depth 1, then depth 2: `1, 2, 3, 4, 5`."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Level-order", rows: [MetricRow(label: "Order", values: ["1, 2, 3, 4, 5"], highlighted: true), MetricRow(label: "Structure", values: ["Queue"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("1", level: 0, slot: 0.5, badge: "L0", state: .done), IsoTreeNode("2", level: 1, slot: 0.28, badge: "L1", state: .active), IsoTreeNode("3", level: 1, slot: 0.72, badge: "L1", state: .active), IsoTreeNode("4", level: 2, slot: 0.16, badge: "L2"), IsoTreeNode("5", level: 2, slot: 0.40, badge: "L2")], edges: [IsoTreeEdge("1", "2", active: true), IsoTreeEdge("1", "3", active: true), IsoTreeEdge("2", "4"), IsoTreeEdge("2", "5")], callout: "Top to bottom, left to right"))
            ]
        )
    }

    private static var lcaLesson: Lesson {
        let code = [
            "lca(node, p, q):",
            "    if node is null or node == p or node == q: return node",
            "    L ← lca(node.left, p, q)",
            "    R ← lca(node.right, p, q)",
            "    if L and R: return node    // paths meet here!",
            "    return L or R"
        ]
        return Curriculum.makeLesson(
            id: "lowest-common-ancestor", chapterId: "06", index: 3, total: 8,
            title: "Lowest Common Ancestor", subtitle: "Where two paths join", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Where two paths join",
                    paragraphs: ["Given two nodes `D` and `E`, their **Lowest Common Ancestor (LCA)** is the deepest node that has both in its subtree."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Query", rows: [MetricRow(label: "Nodes", values: ["D and E"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5), IsoTreeNode("B", level: 1, slot: 0.30), IsoTreeNode("C", level: 1, slot: 0.72), IsoTreeNode("D", level: 2, slot: 0.16, state: .active), IsoTreeNode("E", level: 2, slot: 0.44, state: .active)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D"), IsoTreeEdge("B", "E")], callout: "Find deepest shared ancestor of D & E")),
                Curriculum.step(2, badge: "SIGNAL", title: "Search both subtrees post-order",
                    paragraphs: ["Each recursive call bubbles up whichever target (`D` or `E`) it finds below it, or `null` if neither is there."],
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Subtree signals", rows: [MetricRow(label: "From D", values: ["returns D"], highlighted: true), MetricRow(label: "From E", values: ["returns E"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5), IsoTreeNode("B", level: 1, slot: 0.30), IsoTreeNode("C", level: 1, slot: 0.72, badge: "null", state: .dimmed), IsoTreeNode("D", level: 2, slot: 0.16, badge: "↑ D", state: .active), IsoTreeNode("E", level: 2, slot: 0.44, badge: "↑ E", state: .active)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D", active: true), IsoTreeEdge("B", "E", active: true)], callout: "Both children signal up to B")),
                Curriculum.step(3, badge: "MEET", title: "Both sides non-null → split point!",
                    paragraphs: ["At node `B`, `L = D` and `R = E` are BOTH non-null! That means `D` is on the left and `E` is on the right — `B` is the LCA!"],
                    callout: StepCallout(label: "NOTICE", text: "Only one node in the entire tree receives non-null signals from both sides."),
                    lines: [5],
                    cards: [Curriculum.kvCard("Split point", rows: [MetricRow(label: "L & R non-null at", values: ["B"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5), IsoTreeNode("B", level: 1, slot: 0.30, badge: "LCA!", state: .active), IsoTreeNode("C", level: 1, slot: 0.72, state: .dimmed), IsoTreeNode("D", level: 2, slot: 0.16, state: .done), IsoTreeNode("E", level: 2, slot: 0.44, state: .done)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D", active: true), IsoTreeEdge("B", "E", active: true)], callout: "B is the Lowest Common Ancestor")),
                Curriculum.step(4, badge: "PROPAGATE", title: "Bubble the answer to the root",
                    paragraphs: ["At `A`, `L = B` and `R = null`. Line 6 returns `L` (`B`) straight out as the final result."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "lca(D, E)", values: ["B"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5, badge: "↑ B", state: .done), IsoTreeNode("B", level: 1, slot: 0.30, badge: "LCA", state: .active), IsoTreeNode("C", level: 1, slot: 0.72, state: .dimmed), IsoTreeNode("D", level: 2, slot: 0.16, state: .done), IsoTreeNode("E", level: 2, slot: 0.44, state: .done)], edges: [IsoTreeEdge("A", "B", active: true), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D"), IsoTreeEdge("B", "E")], callout: "B propagates up through A")),
                Curriculum.step(5, badge: "ANCESTOR CASE", title: "What if one node is above the other?",
                    paragraphs: ["For `lca(B, D)`, hitting `B` returns `B` immediately on line 2 — `B` is its own ancestor, so returning `B` is already right!"],
                    lines: [2],
                    cards: [Curriculum.kvCard("Case 2", rows: [MetricRow(label: "lca(B, D)", values: ["B"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5, state: .dimmed), IsoTreeNode("B", level: 1, slot: 0.30, badge: "LCA", state: .active), IsoTreeNode("C", level: 1, slot: 0.72, state: .dimmed), IsoTreeNode("D", level: 2, slot: 0.16, state: .done), IsoTreeNode("E", level: 2, slot: 0.44, state: .dimmed)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D", active: true), IsoTreeEdge("B", "E")], callout: "A node can be an ancestor of itself")),
                Curriculum.step(6, badge: "DONE", title: "Single O(n) pass",
                    paragraphs: ["Every node is visited at most once: **O(n)** time and **O(h)** recursion stack space."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n)"], highlighted: true), MetricRow(label: "Space", values: ["O(h)"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("A", level: 0, slot: 0.5), IsoTreeNode("B", level: 1, slot: 0.30, state: .active), IsoTreeNode("C", level: 1, slot: 0.72), IsoTreeNode("D", level: 2, slot: 0.16, state: .done), IsoTreeNode("E", level: 2, slot: 0.44, state: .done)], edges: [IsoTreeEdge("A", "B"), IsoTreeEdge("A", "C"), IsoTreeEdge("B", "D", active: true), IsoTreeEdge("B", "E", active: true)], callout: "Clean post-order solution"))
            ]
        )
    }

    private static var bstLesson: Lesson {
        let code = [
            "search(node, x):",
            "    if node == null: return not found",
            "    if x == node.val: return node",
            "    if x < node.val:  return search(node.left, x)",
            "    else:             return search(node.right, x)"
        ]
        return Curriculum.makeLesson(
            id: "binary-search-trees", chapterId: "06", index: 4, total: 8,
            title: "Binary Search Trees", subtitle: "Smaller left, bigger right", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Smaller left, bigger right",
                    paragraphs: ["A **Binary Search Tree (BST)** enforces one simple invariant at every node: everything in the **left** subtree is smaller; everything in the **right** subtree is larger."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Search for 14", rows: [MetricRow(label: "At root", values: ["20"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, state: .active), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72), IsoTreeNode("5", level: 2, slot: 0.16), IsoTreeNode("14", level: 2, slot: 0.40), IsoTreeNode("25", level: 2, slot: 0.62), IsoTreeNode("35", level: 2, slot: 0.84)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30"), IsoTreeEdge("10", "5"), IsoTreeEdge("10", "14"), IsoTreeEdge("30", "25"), IsoTreeEdge("30", "35")], callout: "Compare target 14 against root 20")),
                Curriculum.step(2, badge: "LEFT", title: "14 < 20 → discard the entire right half",
                    paragraphs: ["Because `14 < 20`, we go **left** to `10`. The whole right subtree (`30, 25, 35`) is skipped without looking!"],
                    lines: [4],
                    cards: [Curriculum.kvCard("Step 1", rows: [MetricRow(label: "14 < 20", values: ["go left → 10"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, state: .done), IsoTreeNode("10", level: 1, slot: 0.28, state: .active), IsoTreeNode("30", level: 1, slot: 0.72, state: .dimmed), IsoTreeNode("5", level: 2, slot: 0.16), IsoTreeNode("14", level: 2, slot: 0.40), IsoTreeNode("25", level: 2, slot: 0.62, state: .dimmed), IsoTreeNode("35", level: 2, slot: 0.84, state: .dimmed)], edges: [IsoTreeEdge("20", "10", active: true), IsoTreeEdge("20", "30"), IsoTreeEdge("10", "5"), IsoTreeEdge("10", "14"), IsoTreeEdge("30", "25"), IsoTreeEdge("30", "35")], callout: "Eliminated right half")),
                Curriculum.step(3, badge: "RIGHT", title: "14 > 10 → go right",
                    paragraphs: ["At `10`, `14 > 10` steers us **right** directly to `14`."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Step 2", rows: [MetricRow(label: "14 > 10", values: ["go right → 14"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, state: .done), IsoTreeNode("10", level: 1, slot: 0.28, state: .done), IsoTreeNode("30", level: 1, slot: 0.72, state: .dimmed), IsoTreeNode("5", level: 2, slot: 0.16, state: .dimmed), IsoTreeNode("14", level: 2, slot: 0.40, badge: "FOUND", state: .active), IsoTreeNode("25", level: 2, slot: 0.62, state: .dimmed), IsoTreeNode("35", level: 2, slot: 0.84, state: .dimmed)], edges: [IsoTreeEdge("20", "10", active: true), IsoTreeEdge("20", "30"), IsoTreeEdge("10", "5"), IsoTreeEdge("10", "14", active: true), IsoTreeEdge("30", "25"), IsoTreeEdge("30", "35")], callout: "Found 14 in 3 comparisons")),
                Curriculum.step(4, badge: "INSERT", title: "Insert follows the exact same path",
                    paragraphs: ["To insert `12`, search for `12` until you hit a `null` child pointer (left of `14`), and hang `12` right there."],
                    lines: [2, 4, 5],
                    cards: [Curriculum.kvCard("Insert 12", rows: [MetricRow(label: "Path", values: ["20 → 10 → 14 → left"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72), IsoTreeNode("14", level: 2, slot: 0.40, state: .done), IsoTreeNode("12", level: 3, slot: 0.32, badge: "NEW", state: .active)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30"), IsoTreeEdge("10", "14"), IsoTreeEdge("14", "12", active: true)], callout: "New leaves attach at the first null slot")),
                Curriculum.step(5, badge: "SORTED", title: "In-order walk reads sorted values",
                    paragraphs: ["Walking `left → node → right` visits `5, 10, 14, 20, 25, 30, 35` — already sorted!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("In-order", rows: [MetricRow(label: "Sorted", values: ["5, 10, 14, 20, 25, 30, 35"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["5", "10", "14", "20", "25", "30", "35"], done: [0, 1, 2, 3, 4, 5, 6]), pointers: [], windowStart: 0, windowEnd: 6, target: nil, caption: "In-order traversal = sorted array")),
                Curriculum.step(6, badge: "DONE", title: "Speed depends on height h",
                    paragraphs: ["Search and insert take **O(h)** — `O(log n)` when balanced, but `O(n)` if inserting sorted numbers creates a skinny chain."],
                    lines: [1, 3],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Balanced BST", values: ["O(log n)"], highlighted: true), MetricRow(label: "Skewed BST", values: ["O(n)"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, state: .done), IsoTreeNode("10", level: 1, slot: 0.28, state: .done), IsoTreeNode("30", level: 1, slot: 0.72, state: .done), IsoTreeNode("5", level: 2, slot: 0.16), IsoTreeNode("14", level: 2, slot: 0.40), IsoTreeNode("25", level: 2, slot: 0.62), IsoTreeNode("35", level: 2, slot: 0.84)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30"), IsoTreeEdge("10", "5"), IsoTreeEdge("10", "14"), IsoTreeEdge("30", "25"), IsoTreeEdge("30", "35")], callout: "Binary search with fast inserts"))
            ]
        )
    }

    private static var bstDeletionLesson: Lesson {
        let code = [
            "delete(node, x):",
            "    // Case 1 (0 children): simply remove leaf",
            "    // Case 2 (1 child):    bypass node to its child",
            "    // Case 3 (2 children):",
            "        succ ← smallest node in node.right",
            "        node.val ← succ.val",
            "        delete(node.right, succ.val)"
        ]
        return Curriculum.makeLesson(
            id: "bst-deletion", chapterId: "06", index: 5, total: 8,
            title: "BST Deletion", subtitle: "Three cases", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CASE 1", title: "Three cases — start with a leaf",
                    paragraphs: ["Deleting a **leaf** (0 children, like `5`) is trivial: simply detach it from its parent."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Case 1", rows: [MetricRow(label: "Children", values: ["0"]), MetricRow(label: "Action", values: ["Detach leaf"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72), IsoTreeNode("5", level: 2, slot: 0.16, badge: "DEL", state: .warning), IsoTreeNode("14", level: 2, slot: 0.40), IsoTreeNode("25", level: 2, slot: 0.62)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30"), IsoTreeEdge("10", "5"), IsoTreeEdge("10", "14"), IsoTreeEdge("30", "25")], callout: "Leaf 5 drops cleanly")),
                Curriculum.step(2, badge: "CASE 2", title: "One child: promote the child",
                    paragraphs: ["Deleting `30` (which has only one child `25`) simply connects `20.right` directly to `25`."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Case 2", rows: [MetricRow(label: "Children", values: ["1"]), MetricRow(label: "Action", values: ["Bypass to 25"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, state: .done), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72, state: .dimmed), IsoTreeNode("25", level: 2, slot: 0.62, badge: "UP", state: .active)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "25", active: true)], callout: "25 takes 30's place")),
                Curriculum.step(3, badge: "CASE 3", title: "Two children: who can replace 20?",
                    paragraphs: ["To delete `20` without breaking the BST invariant, its replacement must be **larger than everything left** and **smaller than everything right**."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Case 3", rows: [MetricRow(label: "Deleting", values: ["20 (2 children)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, badge: "DEL", state: .warning), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72), IsoTreeNode("25", level: 2, slot: 0.62), IsoTreeNode("35", level: 2, slot: 0.84)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30"), IsoTreeEdge("30", "25"), IsoTreeEdge("30", "35")], callout: "Who preserves smaller-left / bigger-right?")),
                Curriculum.step(4, badge: "SUCCESSOR", title: "Find the in-order successor",
                    paragraphs: ["Step right once (`30`), then left as far as possible (`25`). `25` is the **smallest value bigger than 20** — and it is guaranteed to have no left child!"],
                    callout: StepCallout(label: "NOTICE", text: "Because the successor is the leftmost node of the right subtree, deleting it is always Case 1 or Case 2."),
                    lines: [5],
                    cards: [Curriculum.kvCard("Successor", rows: [MetricRow(label: "Found", values: ["25"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, state: .warning), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72, state: .done), IsoTreeNode("25", level: 2, slot: 0.62, badge: "SUCC", state: .active), IsoTreeNode("35", level: 2, slot: 0.84)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30", active: true), IsoTreeEdge("30", "25", active: true), IsoTreeEdge("30", "35")], callout: "Right once, then all the way left")),
                Curriculum.step(5, badge: "SWAP", title: "Copy 25 up, delete old 25",
                    paragraphs: ["Overwrite `20` with `25`, then delete the duplicate leaf `25` from the right subtree."],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Updated root", rows: [MetricRow(label: "Root", values: ["25"], highlighted: true), MetricRow(label: "Invariant", values: ["Preserved ✓"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("25", level: 0, slot: 0.5, badge: "NEW", state: .active), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72), IsoTreeNode("35", level: 2, slot: 0.84)], edges: [IsoTreeEdge("25", "10"), IsoTreeEdge("25", "30"), IsoTreeEdge("30", "35")], callout: "10 < 25 < 30 < 35")),
                Curriculum.step(6, badge: "DONE", title: "All three cases run in O(h)",
                    paragraphs: ["Finding the node and finding its successor both walk downward only once: **O(h)** total."],
                    lines: [5, 6, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(h)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("25", level: 0, slot: 0.5, state: .done), IsoTreeNode("10", level: 1, slot: 0.28, state: .done), IsoTreeNode("30", level: 1, slot: 0.72, state: .done), IsoTreeNode("35", level: 2, slot: 0.84, state: .done)], edges: [IsoTreeEdge("25", "10", active: true), IsoTreeEdge("25", "30", active: true), IsoTreeEdge("30", "35", active: true)], callout: "Valid BST preserved"))
            ]
        )
    }

    private static var balancedTreesLesson: Lesson {
        let code = [
            "rotate_left(x):",
            "    y ← x.right",
            "    x.right ← y.left",
            "    y.left ← x",
            "    return y   // new subtree root"
        ]
        return Curriculum.makeLesson(
            id: "balanced-trees", chapterId: "06", index: 6, total: 8,
            title: "Balanced Trees", subtitle: "A lopsided tree", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "PROBLEM", title: "A lopsided tree",
                    paragraphs: ["Insert `10, 20, 30` into a plain BST and it degenerates into a right-leaning linked list — turning `O(log n)` search into `O(n)`!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Skewed BST", rows: [MetricRow(label: "Height", values: ["3 (worst case)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("10", level: 0, slot: 0.28, state: .warning), IsoTreeNode("20", level: 1, slot: 0.52, state: .warning), IsoTreeNode("30", level: 2, slot: 0.76, state: .warning)], edges: [IsoTreeEdge("10", "20", active: true), IsoTreeEdge("20", "30", active: true)], callout: "Height = n when sorted keys arrive")),
                Curriculum.step(2, badge: "ROTATE", title: "A rotation rebalances in O(1)",
                    paragraphs: ["A **left rotation** lifts `20` up to become the new root and lowers `10` to become `20`’s left child."],
                    lines: [1, 2, 3, 4, 5],
                    cards: [Curriculum.kvCard("Left Rotation", rows: [MetricRow(label: "Pointer writes", values: ["3"], highlighted: true), MetricRow(label: "New root", values: ["20"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, badge: "ROOT", state: .active), IsoTreeNode("10", level: 1, slot: 0.28, state: .done), IsoTreeNode("30", level: 1, slot: 0.72, state: .done)], edges: [IsoTreeEdge("20", "10", active: true), IsoTreeEdge("20", "30", active: true)], callout: "Same in-order (10, 20, 30), half the height!")),
                Curriculum.step(3, badge: "INVARIANT", title: "In-order never changes",
                    paragraphs: ["Notice `10 < 20 < 30` is untouched! Any middle subtree `y.left` cleanly swings from `y` over to `x.right`."],
                    callout: StepCallout(label: "NOTICE", text: "Rotations preserve BST ordering while shrinking height."),
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Height drop", rows: [MetricRow(label: "Before", values: ["3"]), MetricRow(label: "After", values: ["2"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, state: .active), IsoTreeNode("10", level: 1, slot: 0.28), IsoTreeNode("30", level: 1, slot: 0.72)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30")], callout: "Strictly balanced")),
                Curriculum.step(4, badge: "AVL", title: "AVL trees watch height balance",
                    paragraphs: ["An **AVL tree** keeps `|height(left) − height(right)| ≤ 1` at every node, rotating whenever an insert tips the scale to ±2."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("AVL rule", rows: [MetricRow(label: "Max diff", values: ["±1"], highlighted: true), MetricRow(label: "Search", values: ["Guaranteed O(log n)"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, badge: "0", state: .done), IsoTreeNode("10", level: 1, slot: 0.28, badge: "0"), IsoTreeNode("30", level: 1, slot: 0.72, badge: "0"), IsoTreeNode("5", level: 2, slot: 0.16), IsoTreeNode("15", level: 2, slot: 0.40), IsoTreeNode("25", level: 2, slot: 0.60), IsoTreeNode("35", level: 2, slot: 0.84)], edges: [IsoTreeEdge("20", "10"), IsoTreeEdge("20", "30"), IsoTreeEdge("10", "5"), IsoTreeEdge("10", "15"), IsoTreeEdge("30", "25"), IsoTreeEdge("30", "35")], callout: "Every balance factor ∈ {-1, 0, +1}")),
                Curriculum.step(5, badge: "RED-BLACK", title: "Red-Black trees trade strictness for fewer rotations",
                    paragraphs: ["**Red-Black trees** (used in C++ `std::map` and Java `TreeMap`) allow up to 2× height difference between paths so inserts need at most 2 rotations."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Families", rows: [MetricRow(label: "AVL", values: ["Faster reads"]), MetricRow(label: "Red-Black", values: ["Faster writes"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("20", level: 0, slot: 0.5, badge: "B"), IsoTreeNode("10", level: 1, slot: 0.28, badge: "R", state: .active), IsoTreeNode("30", level: 1, slot: 0.72, badge: "R", state: .active)], edges: [IsoTreeEdge("20", "10", active: true), IsoTreeEdge("20", "30", active: true)], callout: "Red-Black coloring keeps height ≤ 2 log₂(n)")),
                Curriculum.step(6, badge: "DONE", title: "Worst-case O(log n) locked in",
                    paragraphs: ["Self-balancing trees give sorted-order iteration AND worst-case O(log n) search, insert, and delete."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Guaranteed", rows: [MetricRow(label: "Search / Insert / Delete", values: ["O(log n)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 1))
            ]
        )
    }

    private static var triesLesson: Lesson {
        let code = [
            "insert(word):",
            "    cur ← root",
            "    for ch in word:",
            "        if ch not in cur.children: cur.children[ch] ← Node()",
            "        cur ← cur.children[ch]",
            "    cur.is_word ← true"
        ]
        return Curriculum.makeLesson(
            id: "tries", chapterId: "06", index: 7, total: 8,
            title: "Tries", subtitle: "One letter per node", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "One letter per node",
                    paragraphs: ["A **Trie** (prefix tree) stores strings character by character so words with the same prefix share the exact same path from the root."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Stored words", rows: [MetricRow(label: "Dictionary", values: ["cat, car, cup"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("root", label: "∅", level: 0, slot: 0.5), IsoTreeNode("c", level: 1, slot: 0.5, state: .active), IsoTreeNode("a", level: 2, slot: 0.34), IsoTreeNode("u", level: 2, slot: 0.68), IsoTreeNode("t", level: 3, slot: 0.24, badge: "✓"), IsoTreeNode("r", level: 3, slot: 0.44, badge: "✓"), IsoTreeNode("p", level: 3, slot: 0.68, badge: "✓")], edges: [IsoTreeEdge("root", "c", active: true), IsoTreeEdge("c", "a"), IsoTreeEdge("c", "u"), IsoTreeEdge("a", "t"), IsoTreeEdge("a", "r"), IsoTreeEdge("u", "p")], callout: "Shared prefix 'c' and 'ca'")),
                Curriculum.step(2, badge: "INSERT", title: "Walk letter by letter",
                    paragraphs: ["Inserting `\"car\"` follows existing `'c'` and `'a'`, then creates only one new child `'r'` and marks `is_word = true`."],
                    lines: [3, 4, 5, 6],
                    cards: [Curriculum.kvCard("Insert \"car\"", rows: [MetricRow(label: "Reused", values: ["c → a"]), MetricRow(label: "Created", values: ["r ✓"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("root", label: "∅", level: 0, slot: 0.5, state: .done), IsoTreeNode("c", level: 1, slot: 0.5, state: .done), IsoTreeNode("a", level: 2, slot: 0.34, state: .done), IsoTreeNode("u", level: 2, slot: 0.68, state: .dimmed), IsoTreeNode("t", level: 3, slot: 0.24, badge: "✓"), IsoTreeNode("r", level: 3, slot: 0.44, badge: "✓", state: .active), IsoTreeNode("p", level: 3, slot: 0.68, state: .dimmed)], edges: [IsoTreeEdge("root", "c", active: true), IsoTreeEdge("c", "a", active: true), IsoTreeEdge("c", "u"), IsoTreeEdge("a", "t"), IsoTreeEdge("a", "r", active: true), IsoTreeEdge("u", "p")], callout: "Path c → a → r")),
                Curriculum.step(3, badge: "PREFIX", title: "Autocomplete in O(L)",
                    paragraphs: ["Type `\"ca\"` → walk 2 edges to node `'a'`. Every complete word underneath (`cat`, `car`) is an instant autocomplete suggestion!"],
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Prefix \"ca\"", rows: [MetricRow(label: "Matches", values: ["cat, car"], highlighted: true), MetricRow(label: "Independent of n", values: ["O(L) steps"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("root", label: "∅", level: 0, slot: 0.5, state: .done), IsoTreeNode("c", level: 1, slot: 0.5, state: .done), IsoTreeNode("a", level: 2, slot: 0.34, badge: "ca", state: .active), IsoTreeNode("u", level: 2, slot: 0.68, state: .dimmed), IsoTreeNode("t", level: 3, slot: 0.24, badge: "✓", state: .active), IsoTreeNode("r", level: 3, slot: 0.44, badge: "✓", state: .active), IsoTreeNode("p", level: 3, slot: 0.68, state: .dimmed)], edges: [IsoTreeEdge("root", "c", active: true), IsoTreeEdge("c", "a", active: true), IsoTreeEdge("a", "t", active: true), IsoTreeEdge("a", "r", active: true)], callout: "Instant prefix lookup")),
                Curriculum.step(4, badge: "END FLAG", title: "Why the end-of-word flag matters",
                    paragraphs: ["`\"ca\"` exists as a path, yet `\"ca\"` is NOT a valid word unless `is_word` is set on `'a'`."],
                    lines: [6],
                    cards: [Curriculum.kvCard("is_word check", rows: [MetricRow(label: "\"ca\" prefix?", values: ["true"]), MetricRow(label: "\"ca\" word?", values: ["false"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("root", label: "∅", level: 0, slot: 0.5), IsoTreeNode("c", level: 1, slot: 0.5), IsoTreeNode("a", level: 2, slot: 0.34, badge: "×", state: .warning), IsoTreeNode("t", level: 3, slot: 0.24, badge: "✓"), IsoTreeNode("r", level: 3, slot: 0.44, badge: "✓")], edges: [IsoTreeEdge("root", "c"), IsoTreeEdge("c", "a", active: true), IsoTreeEdge("a", "t"), IsoTreeEdge("a", "r")], callout: "Prefix ≠ complete word")),
                Curriculum.step(5, badge: "SPEED", title: "Time depends on word length, not dictionary size",
                    paragraphs: ["Whether your dictionary holds 100 words or 10 million words, looking up a 5-letter word takes just **5 steps**."],
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Lookup / Insert", values: ["O(L)"], highlighted: true)])],
                    scene: .bigOStacks(n: 5, counts: [1, 2, 5, 25], highlightedIndex: 2)),
                Curriculum.step(6, badge: "DONE", title: "Search bars, spellcheckers & IP routers",
                    paragraphs: ["Tries power autocomplete, spellcheck, word games (Boggle/Wordle), and longest-prefix routing tables."],
                    lines: [1, 6],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "Prefix search", values: ["O(L)"], highlighted: true), MetricRow(label: "Space", values: ["Shared prefixes"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("root", label: "∅", level: 0, slot: 0.5, state: .done), IsoTreeNode("c", level: 1, slot: 0.5, state: .done), IsoTreeNode("a", level: 2, slot: 0.34, state: .done), IsoTreeNode("u", level: 2, slot: 0.68, state: .done), IsoTreeNode("t", level: 3, slot: 0.24, badge: "✓", state: .active), IsoTreeNode("r", level: 3, slot: 0.44, badge: "✓", state: .active), IsoTreeNode("p", level: 3, slot: 0.68, badge: "✓", state: .active)], edges: [IsoTreeEdge("root", "c", active: true), IsoTreeEdge("c", "a", active: true), IsoTreeEdge("c", "u", active: true), IsoTreeEdge("a", "t", active: true), IsoTreeEdge("a", "r", active: true), IsoTreeEdge("u", "p", active: true)], callout: "Trie complete"))
            ]
        )
    }

    private static var segmentTreesLesson: Lesson {
        let code = [
            "update(i, val):",
            "    leaf[i] ← val",
            "    climb to root: parent ← left + right",
            "query(L, R):",
            "    combine O(log n) non-overlapping tree nodes"
        ]
        return Curriculum.makeLesson(
            id: "segment-trees", chapterId: "06", index: 8, total: 8,
            title: "Segment Trees", subtitle: "Range sums that keep changing", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Range sums that keep changing",
                    paragraphs: ["Prefix sums break when array items change (requiring O(n) rebuild). A **Segment Tree** caches range sums in a binary tree so BOTH updates and queries run in **O(log n)**!"],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Array: [2, 5, 1, 4]", rows: [MetricRow(label: "Root [0..3]", values: ["12"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "12", level: 0, slot: 0.5, badge: "0..3", state: .active), IsoTreeNode("l", label: "7", level: 1, slot: 0.28, badge: "0..1"), IsoTreeNode("ri", label: "5", level: 1, slot: 0.72, badge: "2..3"), IsoTreeNode("a", label: "2", level: 2, slot: 0.16), IsoTreeNode("b", label: "5", level: 2, slot: 0.40), IsoTreeNode("c", label: "1", level: 2, slot: 0.60), IsoTreeNode("d", label: "4", level: 2, slot: 0.84)], edges: [IsoTreeEdge("r", "l"), IsoTreeEdge("r", "ri"), IsoTreeEdge("l", "a"), IsoTreeEdge("l", "b"), IsoTreeEdge("ri", "c"), IsoTreeEdge("ri", "d")], callout: "Each parent stores the sum of its two halves")),
                Curriculum.step(2, badge: "UPDATE", title: "Point update climbs one path",
                    paragraphs: ["Change index 2 from `1` to `6`. Update leaf `c`, recompute its parent `6 + 4 = 10`, then root `7 + 10 = 17` — only **O(log n)** nodes touched!"],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("update(2, 6)", rows: [MetricRow(label: "Nodes updated", values: ["3 (log n)"], highlighted: true), MetricRow(label: "New root", values: ["17"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "17", level: 0, slot: 0.5, state: .active), IsoTreeNode("l", label: "7", level: 1, slot: 0.28), IsoTreeNode("ri", label: "10", level: 1, slot: 0.72, state: .active), IsoTreeNode("a", label: "2", level: 2, slot: 0.16), IsoTreeNode("b", level: 2, slot: 0.40), IsoTreeNode("c", label: "6", level: 2, slot: 0.60, badge: "NEW", state: .active), IsoTreeNode("d", label: "4", level: 2, slot: 0.84)], edges: [IsoTreeEdge("r", "l"), IsoTreeEdge("r", "ri", active: true), IsoTreeEdge("l", "a"), IsoTreeEdge("l", "b"), IsoTreeEdge("ri", "c", active: true), IsoTreeEdge("ri", "d")], callout: "Update bubbles up one path")),
                Curriculum.step(3, badge: "QUERY", title: "Cover any range with few blocks",
                    paragraphs: ["Query `sum(1..3)`: pick leaf `[1] = 5` plus summary node `[2..3] = 10` → `5 + 10 = 15`. We never even descend into `[2]` and `[3]`!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("query(1..3)", rows: [MetricRow(label: "Blocks used", values: ["[1] + [2..3]"]), MetricRow(label: "Sum", values: ["15"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "17", level: 0, slot: 0.5, state: .done), IsoTreeNode("l", label: "7", level: 1, slot: 0.28), IsoTreeNode("ri", label: "10", level: 1, slot: 0.72, badge: "USE", state: .active), IsoTreeNode("a", label: "2", level: 2, slot: 0.16, state: .dimmed), IsoTreeNode("b", level: 2, slot: 0.40, badge: "USE", state: .active), IsoTreeNode("c", label: "6", level: 2, slot: 0.60, state: .dimmed), IsoTreeNode("d", level: 2, slot: 0.84, state: .dimmed)], edges: [IsoTreeEdge("r", "l", active: true), IsoTreeEdge("r", "ri", active: true), IsoTreeEdge("l", "b", active: true)], callout: "5 + 10 = 15")),
                Curriculum.step(4, badge: "GENERAL", title: "Not just sums",
                    paragraphs: ["Replace `+` with `min`, `max`, `gcd`, or `XOR` — any associative operation works identically in a segment tree."],
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Supports", rows: [MetricRow(label: "Ops", values: ["sum, min, max, gcd"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "min=2", level: 0, slot: 0.5, state: .active), IsoTreeNode("l", label: "2", level: 1, slot: 0.28), IsoTreeNode("ri", label: "4", level: 1, slot: 0.72)], edges: [IsoTreeEdge("r", "l"), IsoTreeEdge("r", "ri")], callout: "Works for any associative merge")),
                Curriculum.step(5, badge: "FLAT ARRAY", title: "Stored flat in 2n–4n space",
                    paragraphs: ["Just like heaps, a segment tree lives inside a flat array where node `i` has children `2i` and `2i + 1`."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Memory", rows: [MetricRow(label: "Space", values: ["O(n) flat array"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["17", "7", "10", "2", "5", "6", "4"], active: [0, 2, 5]), pointers: [IsoPointer("root", at: 0, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Zero pointer overhead")),
                Curriculum.step(6, badge: "DONE", title: "O(log n) both ways",
                    paragraphs: ["Build in O(n), update in O(log n), query any range in O(log n)."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Update", values: ["O(log n)"], highlighted: true), MetricRow(label: "Range query", values: ["O(log n)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("r", label: "17", level: 0, slot: 0.5, state: .done), IsoTreeNode("l", label: "7", level: 1, slot: 0.28, state: .done), IsoTreeNode("ri", label: "10", level: 1, slot: 0.72, state: .done)], edges: [IsoTreeEdge("r", "l", active: true), IsoTreeEdge("r", "ri", active: true)], callout: "Dynamic range queries solved"))
            ]
        )
    }

    // MARK: - 07 · Heaps (6 lessons)

    static let heaps: [Lesson] = [
        binaryHeapsLesson,
        buildingHeapLesson,
        priorityQueuesLesson,
        topKLesson,
        medianStreamLesson,
        heapSortLesson
    ]

    private static var binaryHeapsLesson: Lesson {
        let code = [
            "push(x):",
            "    append x to end",
            "    bubble up while x < parent",
            "pop_min():",
            "    swap root with last, remove last",
            "    sift down with smaller child"
        ]
        return Curriculum.makeLesson(
            id: "binary-heaps", chapterId: "07", index: 1, total: 6,
            title: "Binary Heaps", subtitle: "Smallest on top", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Smallest on top",
                    paragraphs: ["A **min-heap** is a complete binary tree where every parent is `≤` both of its children. That guarantees the global **minimum** always sits right at the root!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Heap property", rows: [MetricRow(label: "Min element", values: ["3 (at root)"], highlighted: true), MetricRow(label: "Peek min", values: ["O(1)"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("3", level: 0, slot: 0.5, badge: "MIN", state: .active), IsoTreeNode("8", level: 1, slot: 0.28), IsoTreeNode("5", level: 1, slot: 0.72), IsoTreeNode("12", level: 2, slot: 0.16), IsoTreeNode("9", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62)], edges: [IsoTreeEdge("3", "8"), IsoTreeEdge("3", "5"), IsoTreeEdge("8", "12"), IsoTreeEdge("8", "9"), IsoTreeEdge("5", "7")], callout: "Every parent ≤ its children")),
                Curriculum.step(2, badge: "PUSH", title: "Append at the bottom",
                    paragraphs: ["To push `2`, first place `2` in the next open leaf slot to keep the tree complete."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("push(2)", rows: [MetricRow(label: "Placed at", values: ["bottom leaf"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("3", level: 0, slot: 0.5), IsoTreeNode("8", level: 1, slot: 0.28), IsoTreeNode("5", level: 1, slot: 0.72), IsoTreeNode("12", level: 2, slot: 0.16), IsoTreeNode("9", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62), IsoTreeNode("2", level: 2, slot: 0.84, badge: "NEW", state: .active)], edges: [IsoTreeEdge("3", "8"), IsoTreeEdge("3", "5"), IsoTreeEdge("8", "12"), IsoTreeEdge("8", "9"), IsoTreeEdge("5", "7"), IsoTreeEdge("5", "2", active: true)], callout: "2 < 5 breaks the heap rule")),
                Curriculum.step(3, badge: "BUBBLE UP", title: "Bubble up past larger parents",
                    paragraphs: ["`2 < 5` swaps with `5`, then `2 < 3` swaps with `3`! In at most `log n` swaps, `2` reaches the top."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Bubble up", rows: [MetricRow(label: "Swaps", values: ["2 (≤ log n)"], highlighted: true), MetricRow(label: "New min", values: ["2"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("2", level: 0, slot: 0.5, badge: "MIN", state: .active), IsoTreeNode("8", level: 1, slot: 0.28), IsoTreeNode("3", level: 1, slot: 0.72, state: .done), IsoTreeNode("12", level: 2, slot: 0.16), IsoTreeNode("9", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62), IsoTreeNode("5", level: 2, slot: 0.84, state: .done)], edges: [IsoTreeEdge("2", "8"), IsoTreeEdge("2", "3", active: true), IsoTreeEdge("8", "12"), IsoTreeEdge("8", "9"), IsoTreeEdge("3", "7"), IsoTreeEdge("3", "5", active: true)], callout: "Heap property restored")),
                Curriculum.step(4, badge: "POP", title: "Pop min by swapping with last leaf",
                    paragraphs: ["Removing `2` leaves a hole at the root. Move the last leaf (`5`) up to the root so the tree stays compact."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("pop_min()", rows: [MetricRow(label: "Returned", values: ["2"], highlighted: true), MetricRow(label: "Temp root", values: ["5"])])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("5", level: 0, slot: 0.5, state: .warning), IsoTreeNode("8", level: 1, slot: 0.28), IsoTreeNode("3", level: 1, slot: 0.72, state: .active), IsoTreeNode("12", level: 2, slot: 0.16), IsoTreeNode("9", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62)], edges: [IsoTreeEdge("5", "8"), IsoTreeEdge("5", "3", active: true), IsoTreeEdge("8", "12"), IsoTreeEdge("8", "9"), IsoTreeEdge("3", "7")], callout: "5 > 3 — sift down!")),
                Curriculum.step(5, badge: "SIFT DOWN", title: "Swap with the smaller child",
                    paragraphs: ["Always swap with the **smaller** child (`3 < 8`) so the promoted child is smaller than its sibling too!"],
                    lines: [6],
                    cards: [Curriculum.kvCard("Sift down", rows: [MetricRow(label: "New root", values: ["3"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("3", level: 0, slot: 0.5, badge: "MIN", state: .active), IsoTreeNode("8", level: 1, slot: 0.28), IsoTreeNode("5", level: 1, slot: 0.72, state: .done), IsoTreeNode("12", level: 2, slot: 0.16), IsoTreeNode("9", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62)], edges: [IsoTreeEdge("3", "8"), IsoTreeEdge("3", "5", active: true), IsoTreeEdge("8", "12"), IsoTreeEdge("8", "9"), IsoTreeEdge("5", "7")], callout: "Valid min-heap again")),
                Curriculum.step(6, badge: "DONE", title: "Fastest way to track the extreme",
                    paragraphs: ["Peek min in **O(1)**, push and pop in **O(log n)**, stored inside a plain flat array with zero node pointers."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "peek", values: ["O(1)"]), MetricRow(label: "push / pop", values: ["O(log n)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["3", "8", "5", "12", "9", "7"], active: [0]), pointers: [IsoPointer("min", at: 0, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Flat array layout: children at 2i+1, 2i+2"))
            ]
        )
    }

    private static var buildingHeapLesson: Lesson {
        let code = [
            "heapify(a):",
            "    for i from (n/2 - 1) down to 0:",
            "        sift_down(a, i)",
            "// Total time: O(n), not O(n log n)!"
        ]
        return Curriculum.makeLesson(
            id: "building-a-heap", chapterId: "07", index: 2, total: 6,
            title: "Building a Heap", subtitle: "Any array is a tree", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Any array is a tree",
                    paragraphs: ["Any flat array can be read as a complete binary tree: index `i` has children `2i + 1` and `2i + 2`. Leaves are already valid size-1 heaps!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Input array", rows: [MetricRow(label: "Leaves", values: ["Already heaps ✓"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["9", "4", "7", "1", "8", "2"], dimmed: [3, 4, 5]), pointers: [IsoPointer("last parent", at: 2, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "Second half are leaves")),
                Curriculum.step(2, badge: "STEP", title: "Start at the last internal node",
                    paragraphs: ["Skip all leaves (`n/2` nodes!). Start at index `2` (`7`) and sift down: `2 < 7`, so swap `7` and `2`."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("i = 2", rows: [MetricRow(label: "Swap", values: ["7 ↔ 2"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("9", level: 0, slot: 0.5), IsoTreeNode("4", level: 1, slot: 0.28), IsoTreeNode("2", level: 1, slot: 0.72, state: .active), IsoTreeNode("1", level: 2, slot: 0.16), IsoTreeNode("8", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62, state: .done)], edges: [IsoTreeEdge("9", "4"), IsoTreeEdge("9", "2"), IsoTreeEdge("4", "1"), IsoTreeEdge("4", "8"), IsoTreeEdge("2", "7", active: true)], callout: "Right subtree is now a valid heap")),
                Curriculum.step(3, badge: "STEP", title: "Fix index 1",
                    paragraphs: ["At `i = 1` (`4`), smaller child is `1`. Swap `4 ↔ 1` — left subtree is now a valid heap too!"],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("i = 1", rows: [MetricRow(label: "Swap", values: ["4 ↔ 1"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("9", level: 0, slot: 0.5), IsoTreeNode("1", level: 1, slot: 0.28, state: .active), IsoTreeNode("2", level: 1, slot: 0.72, state: .done), IsoTreeNode("4", level: 2, slot: 0.16, state: .done), IsoTreeNode("8", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62)], edges: [IsoTreeEdge("9", "1"), IsoTreeEdge("9", "2"), IsoTreeEdge("1", "4", active: true), IsoTreeEdge("1", "8"), IsoTreeEdge("2", "7")], callout: "Both subtrees are heaps")),
                Curriculum.step(4, badge: "STEP", title: "Sift down the root",
                    paragraphs: ["Finally at `i = 0` (`9`), swap `9` with `1`, then `9` with `4`. The entire array is now a valid min-heap!"],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("i = 0", rows: [MetricRow(label: "Swaps", values: ["9↔1, 9↔4"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("1", level: 0, slot: 0.5, badge: "MIN", state: .active), IsoTreeNode("4", level: 1, slot: 0.28, state: .done), IsoTreeNode("2", level: 1, slot: 0.72, state: .done), IsoTreeNode("9", level: 2, slot: 0.16, state: .done), IsoTreeNode("8", level: 2, slot: 0.40), IsoTreeNode("7", level: 2, slot: 0.62)], edges: [IsoTreeEdge("1", "4", active: true), IsoTreeEdge("1", "2"), IsoTreeEdge("4", "9", active: true), IsoTreeEdge("4", "8"), IsoTreeEdge("2", "7")], callout: "Heapified in place")),
                Curriculum.step(5, badge: "SURPRISE", title: "Why Floyd’s heapify is O(n)!",
                    paragraphs: ["Half the nodes are leaves (0 swaps), a quarter sit height 1 (≤1 swap), an eighth sit height 2 (≤2 swaps). The geometric sum converges to `< 2n`!"],
                    callout: StepCallout(label: "NOTICE", text: "Pushing n items one by one takes O(n log n); bottom-up heapify takes O(n)!"),
                    lines: [4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Bottom-up heapify", values: ["O(n)"], highlighted: true), MetricRow(label: "Extra space", values: ["O(1)"])])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 2)),
                Curriculum.step(6, badge: "DONE", title: "In-place linear heap construction",
                    paragraphs: ["Resulting flat array `[1, 4, 2, 9, 8, 7]` is built directly in place with zero extra memory."],
                    lines: [1, 4],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "Heap array", values: ["1, 4, 2, 9, 8, 7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["1", "4", "2", "9", "8", "7"], done: [0, 1, 2, 3, 4, 5]), pointers: [], windowStart: 0, windowEnd: 5, target: nil, caption: "Valid min-heap in O(n)"))
            ]
        )
    }

    private static var priorityQueuesLesson: Lesson {
        let code = [
            "pq.push(task, priority)  // O(log n)",
            "pq.pop_most_urgent()     // O(log n)"
        ]
        return Curriculum.makeLesson(
            id: "priority-queues", chapterId: "07", index: 3, total: 6,
            title: "Priority Queues", subtitle: "Most urgent first", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Most urgent first",
                    paragraphs: ["A regular queue serves whoever arrived first. A **priority queue** always serves whoever has the **highest urgency** (smallest priority key)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Triage", rows: [MetricRow(label: "Most urgent", values: ["P1: Alert"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("P1", level: 0, slot: 0.5, badge: "NEXT", state: .active), IsoTreeNode("P3", level: 1, slot: 0.28), IsoTreeNode("P2", level: 1, slot: 0.72), IsoTreeNode("P5", level: 2, slot: 0.16), IsoTreeNode("P4", level: 2, slot: 0.40)], edges: [IsoTreeEdge("P1", "P3"), IsoTreeEdge("P1", "P2"), IsoTreeEdge("P3", "P5"), IsoTreeEdge("P3", "P4")], callout: "Binary heap powers Priority Queues")),
                Curriculum.step(2, badge: "PUSH", title: "Urgent task jumps the line",
                    paragraphs: ["A `P0` emergency arrives and bubbles straight to the top in O(log n), ahead of `P1` through `P5`."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Push P0", rows: [MetricRow(label: "New front", values: ["P0"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("P0", level: 0, slot: 0.5, badge: "URGENT", state: .active), IsoTreeNode("P3", level: 1, slot: 0.28), IsoTreeNode("P1", level: 1, slot: 0.72, state: .done), IsoTreeNode("P5", level: 2, slot: 0.16), IsoTreeNode("P4", level: 2, slot: 0.40), IsoTreeNode("P2", level: 2, slot: 0.62)], edges: [IsoTreeEdge("P0", "P3"), IsoTreeEdge("P0", "P1", active: true), IsoTreeEdge("P3", "P5"), IsoTreeEdge("P3", "P4"), IsoTreeEdge("P1", "P2", active: true)], callout: "P0 rises straight to root")),
                Curriculum.step(3, badge: "POP", title: "Serve P0, promote P1",
                    paragraphs: ["`pop()` dispatches `P0`, and `P1` immediately takes over at the top."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Dispatched", rows: [MetricRow(label: "Served", values: ["P0"]), MetricRow(label: "Next up", values: ["P1"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("P1", level: 0, slot: 0.5, badge: "NEXT", state: .active), IsoTreeNode("P3", level: 1, slot: 0.28), IsoTreeNode("P2", level: 1, slot: 0.72), IsoTreeNode("P5", level: 2, slot: 0.16), IsoTreeNode("P4", level: 2, slot: 0.40)], edges: [IsoTreeEdge("P1", "P3"), IsoTreeEdge("P1", "P2"), IsoTreeEdge("P3", "P5"), IsoTreeEdge("P3", "P4")], callout: "Always serves most urgent")),
                Curriculum.step(4, badge: "WHY HEAP?", title: "Better than sorted array or unsorted array",
                    paragraphs: ["Unsorted array: O(n) pop. Sorted array: O(n) push. A **heap** balances both at **O(log n)**!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Compare", rows: [MetricRow(label: "Heap push & pop", values: ["O(log n)"], highlighted: true), MetricRow(label: "Array", values: ["O(n) on one side"])])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 1)),
                Curriculum.step(5, badge: "ALGORITHMS", title: "Engine of Dijkstra, Prim, Huffman & A*",
                    paragraphs: ["Every greedy graph algorithm that repeatedly asks *\"which frontier item is cheapest right now?\"* runs on a priority queue."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Powers", rows: [MetricRow(label: "Dijkstra / Prim / Huffman", values: ["Priority Queue"], highlighted: true)])],
                    scene: .stackQueue(mode: .queue, items: [IsoBlockItem("P1", state: .active), IsoBlockItem("P2"), IsoBlockItem("P3"), IsoBlockItem("P4")], floatingItem: nil, topLabel: "BEST", bottomLabel: "WAIT")),
                Curriculum.step(6, badge: "DONE", title: "Abstract interface, heap implementation",
                    paragraphs: ["Priority Queue is the *what* (always pull most urgent); Binary Heap is the *how* (O(log n) in an array)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Summary", rows: [MetricRow(label: "peek / push / pop", values: ["O(1) / O(log n)"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("P1", level: 0, slot: 0.5, state: .done), IsoTreeNode("P3", level: 1, slot: 0.28, state: .done), IsoTreeNode("P2", level: 1, slot: 0.72, state: .done)], edges: [IsoTreeEdge("P1", "P3", active: true), IsoTreeEdge("P1", "P2", active: true)], callout: "Priority Queue ready"))
            ]
        )
    }

    private static var topKLesson: Lesson {
        let code = [
            "top_k(stream, k):",
            "    min_heap ← []",
            "    for x in stream:",
            "        min_heap.push(x)",
            "        if size(min_heap) > k: min_heap.pop_min()",
            "    return min_heap"
        ]
        return Curriculum.makeLesson(
            id: "top-k", chapterId: "07", index: 4, total: 6,
            title: "Top-K Problems", subtitle: "The three biggest", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "The three biggest",
                    paragraphs: ["Find the **3 largest** items out of a huge stream without sorting everything. Counter-intuitively, use a **min-heap** of size 3!"],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Min-heap (k = 3)", rows: [MetricRow(label: "Current top 3", values: ["4, 7, 9"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("4", level: 0, slot: 0.5, badge: "GATE", state: .active), IsoTreeNode("7", level: 1, slot: 0.30), IsoTreeNode("9", level: 1, slot: 0.70)], edges: [IsoTreeEdge("4", "7"), IsoTreeEdge("4", "9")], callout: "Smallest of top-3 guards the door")),
                Curriculum.step(2, badge: "REJECT", title: "Small arrival bounces off the gatekeeper",
                    paragraphs: ["`2` arrives. Since `2 < 4` (the smallest item in our top 3), `2` cannot make the cut — skip in O(1)!"],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Arrival: 2", rows: [MetricRow(label: "2 vs gate 4", values: ["Rejected"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "7", "9", "2"], active: [0], dimmed: [3]), pointers: [IsoPointer("2 < 4 skip", at: 3, above: true, accent: false)], windowStart: 0, windowEnd: 2, target: nil, caption: "Top-3 stays [4, 7, 9]")),
                Curriculum.step(3, badge: "EVICT", title: "11 kicks out the gatekeeper 4",
                    paragraphs: ["`11` arrives! Push `11` and pop the min (`4`). Now `7` becomes the new gatekeeper."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Arrival: 11", rows: [MetricRow(label: "Evicted", values: ["4"]), MetricRow(label: "Top 3", values: ["7, 9, 11"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("7", level: 0, slot: 0.5, badge: "GATE", state: .active), IsoTreeNode("9", level: 1, slot: 0.30), IsoTreeNode("11", level: 1, slot: 0.70, badge: "IN", state: .active)], edges: [IsoTreeEdge("7", "9"), IsoTreeEdge("7", "11", active: true)], callout: "4 evicted, 11 admitted")),
                Curriculum.step(4, badge: "EVICT", title: "8 kicks out 7",
                    paragraphs: ["`8` arrives: `8 > 7`, so `7` leaves and our top-3 becomes `[8, 9, 11]`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Top 3", rows: [MetricRow(label: "Heap", values: ["8, 9, 11"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("8", level: 0, slot: 0.5, badge: "GATE", state: .active), IsoTreeNode("9", level: 1, slot: 0.30), IsoTreeNode("11", level: 1, slot: 0.70)], edges: [IsoTreeEdge("8", "9"), IsoTreeEdge("8", "11")], callout: "Top-3 = {8, 9, 11}")),
                Curriculum.step(5, badge: "STREAM", title: "O(k) memory even on infinite streams",
                    paragraphs: ["Sorting needs O(n) memory and O(n log n) time. A size-k heap needs only **O(k)** memory and **O(n log k)** time!"],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Top-K largest → min-heap of size k. Top-K smallest → max-heap of size k."),
                    lines: [5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(n log k)"], highlighted: true), MetricRow(label: "Space", values: ["O(k)"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["8", "9", "11"], active: [0, 1, 2]), pointers: [], windowStart: 0, windowEnd: 2, target: nil, caption: "Only k items stored in RAM")),
                Curriculum.step(6, badge: "DONE", title: "Leaderboards & trending feeds",
                    paragraphs: ["From top-10 search results to heaviest network flows, size-k heaps track winners effortlessly."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Winners", rows: [MetricRow(label: "Top 3", values: ["8, 9, 11"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("8", level: 0, slot: 0.5, state: .done), IsoTreeNode("9", level: 1, slot: 0.30, state: .done), IsoTreeNode("11", level: 1, slot: 0.70, state: .done)], edges: [IsoTreeEdge("8", "9", active: true), IsoTreeEdge("8", "11", active: true)], callout: "Done in O(n log k)"))
            ]
        )
    }

    private static var medianStreamLesson: Lesson {
        let code = [
            "add(x):",
            "    push x to lower (max-heap)",
            "    move lower.max to upper (min-heap)",
            "    if upper.size > lower.size:",
            "        move upper.min back to lower",
            "median(): top of lower (or average of both tops)"
        ]
        return Curriculum.makeLesson(
            id: "median-of-a-stream", chapterId: "07", index: 5, total: 6,
            title: "Median of a Stream", subtitle: "The middle of a moving list", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "The middle of a moving list",
                    paragraphs: ["Maintain the **median** as numbers stream in one by one. Split the numbers into two balanced halves: a **max-heap** for the lower half and a **min-heap** for the upper half!"],
                    lines: [1, 6],
                    cards: [Curriculum.kvCard("Two heaps", rows: [MetricRow(label: "Lower (max-heap)", values: ["2, 5"], highlighted: true), MetricRow(label: "Upper (min-heap)", values: ["8, 12"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "5", "8", "12"], active: [1, 2]), pointers: [IsoPointer("max=5", at: 1, above: true, accent: true), IsoPointer("min=8", at: 2, above: true, accent: true)], windowStart: 1, windowEnd: 2, target: nil, caption: "Median = (5 + 8)/2 = 6.5")),
                Curriculum.step(2, badge: "MEETING POINT", title: "Both tops face the middle",
                    paragraphs: ["The biggest item in the lower half (`5`) and the smallest item in the upper half (`8`) sit right at the **seam** — available in O(1)!"],
                    lines: [6],
                    cards: [Curriculum.kvCard("Median", rows: [MetricRow(label: "(5 + 8) / 2", values: ["6.5"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "5", "8", "12"], active: [1, 2], dimmed: [0, 3]), pointers: [IsoPointer("seam", at: 1, above: false, accent: true)], windowStart: 1, windowEnd: 2, target: nil, caption: "O(1) median lookup")),
                Curriculum.step(3, badge: "ADD", title: "Number 6 arrives",
                    paragraphs: ["Push `6` into `lower`, bounce `lower`’s max (`6`) over to `upper`, then balance sizes so `lower` holds `[2, 5, 6]` and `upper` holds `[8, 12]`."],
                    lines: [2, 3, 4, 5],
                    cards: [Curriculum.kvCard("After add(6)", rows: [MetricRow(label: "Lower", values: ["2, 5, 6"], highlighted: true), MetricRow(label: "Upper", values: ["8, 12"])])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "5", "6", "8", "12"], active: [2]), pointers: [IsoPointer("median = 6", at: 2, above: true, accent: true)], windowStart: 0, windowEnd: 2, target: nil, caption: "Odd count → lower.top = 6")),
                Curriculum.step(4, badge: "REBALANCE", title: "Sizes stay within 1 of each other",
                    paragraphs: ["Rebalancing moves at most one item between heaps, guaranteeing `lower.size == upper.size` or `upper.size + 1`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Balance", rows: [MetricRow(label: "|lower − upper|", values: ["≤ 1"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "5", "6", "8", "12"], active: [3, 4], done: [0, 1, 2]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "3 on left, 2 on right")),
                Curriculum.step(5, badge: "SPEED", title: "O(log n) add, O(1) median",
                    paragraphs: ["Re-sorting on every arrival would cost O(n log n) per element. Two heaps drop it to **O(log n)** per arrival and **O(1)** per median query."],
                    lines: [1, 6],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "add(x)", values: ["O(log n)"], highlighted: true), MetricRow(label: "median()", values: ["O(1)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 1)),
                Curriculum.step(6, badge: "DONE", title: "Live telemetry & latency dashboards",
                    paragraphs: ["Streaming p50 latency monitors use this exact two-heap pattern."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "Current median", values: ["6"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "5", "6", "8", "12"], active: [2], done: [0, 1, 3, 4]), pointers: [IsoPointer("p50 = 6", at: 2, above: true, accent: true)], windowStart: nil, windowEnd: nil, target: nil, caption: "Balanced two-heap median"))
            ]
        )
    }

    private static var heapSortLesson: Lesson {
        let code = [
            "heap_sort(a):",
            "    build_max_heap(a)         // O(n)",
            "    for end from n - 1 down to 1:",
            "        swap(a[0], a[end])    // lock biggest at end",
            "        sift_down(a, 0, end)"
        ]
        return Curriculum.makeLesson(
            id: "heap-sort", chapterId: "07", index: 6, total: 6,
            title: "Heap Sort", subtitle: "A heap knows its biggest", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "A heap knows its biggest",
                    paragraphs: ["First turn the array into a **max-heap** in O(n). The largest element (`9`) now sits right at index `0`."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Max-heap", rows: [MetricRow(label: "Root (max)", values: ["9"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["9", "7", "5", "2", "4"], active: [0], heights: [1.5, 1.2, 0.9, 0.5, 0.7]), pointers: [IsoPointer("max", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 4, target: nil, caption: "Heapified array")),
                Curriculum.step(2, badge: "SWAP", title: "Send 9 to the back",
                    paragraphs: ["Swap root `9` with the last slot `4`, shrink the heap by 1, and lock `9` into its final sorted position!"],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Locked", rows: [MetricRow(label: "Sorted tail", values: ["[9]"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "7", "5", "2", "9"], active: [4], heights: [0.7, 1.2, 0.9, 0.5, 1.5]), pointers: [IsoPointer("locked", at: 4, above: true, accent: true)], windowStart: 0, windowEnd: 3, target: nil, caption: "9 locked at end")),
                Curriculum.step(3, badge: "SIFT", title: "Restore the smaller heap",
                    paragraphs: ["Sift `4` down inside `a[0..3]` → `7` rises to the root as the next biggest item."],
                    lines: [5],
                    cards: [Curriculum.kvCard("Next max", rows: [MetricRow(label: "Root", values: ["7"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["7", "4", "5", "2", "9"], active: [0], done: [4], heights: [1.2, 0.7, 0.9, 0.5, 1.5]), pointers: [IsoPointer("next max", at: 0, above: true, accent: true)], windowStart: 0, windowEnd: 3, target: nil, caption: "7 is now at root")),
                Curriculum.step(4, badge: "REPEAT", title: "Lock 7, then 5",
                    paragraphs: ["Swap `7` to index 3 and sift, then swap `5` to index 2 and sift. The sorted suffix grows from right to left."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Locked", rows: [MetricRow(label: "Sorted tail", values: ["[5, 7, 9]"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["4", "2", "5", "7", "9"], active: [0], done: [2, 3, 4], heights: [0.7, 0.5, 0.9, 1.2, 1.5]), pointers: [], windowStart: 0, windowEnd: 1, target: nil, caption: "Sorted suffix growing left")),
                Curriculum.step(5, badge: "FINISH", title: "Lock 4 and 2",
                    paragraphs: ["One last swap locks `4`, leaving `[2, 4, 5, 7, 9]` completely sorted — with **zero auxiliary array**!"],
                    lines: [4],
                    cards: [Curriculum.kvCard("Sorted", rows: [MetricRow(label: "Result", values: ["2, 4, 5, 7, 9"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "5", "7", "9"], done: [0, 1, 2, 3, 4], heights: [0.5, 0.7, 0.9, 1.2, 1.5]), pointers: [], windowStart: 0, windowEnd: 4, target: nil, caption: "Completely sorted in-place")),
                Curriculum.step(6, badge: "DONE", title: "Guaranteed O(n log n) & O(1) space",
                    paragraphs: ["Unlike Quick Sort, Heap Sort never degrades to O(n²); unlike Merge Sort, it needs O(1) extra space."],
                    lines: [2, 3],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Worst-case time", values: ["O(n log n)"], highlighted: true), MetricRow(label: "Extra space", values: ["O(1)"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["2", "4", "5", "7", "9"], active: [0, 1, 2, 3, 4], heights: [0.5, 0.7, 0.9, 1.2, 1.5]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "In-place guaranteed O(n log n)"))
            ]
        )
    }

    // MARK: - 08 · Graphs (13 lessons)

    static let graphs: [Lesson] = [
        graphRepresentationLesson,
        bfsLesson,
        dfsLesson,
        connectedComponentsLesson,
        cycleDetectionLesson,
        topologicalSortLesson,
        sccLesson,
        shortestPathsLesson,
        bellmanFordLesson,
        floydWarshallLesson,
        unionFindLesson,
        mstLesson,
        primsLesson
    ]

    private static var graphRepresentationLesson: Lesson {
        let code = [
            "// Adjacency List: O(V + E) space",
            "adj[A] = [B, C], adj[B] = [A, D]",
            "// Adjacency Matrix: O(V²) space",
            "mat[u][v] = 1 if edge (u, v) exists"
        ]
        return Curriculum.makeLesson(
            id: "graph-representation", chapterId: "08", index: 1, total: 13,
            title: "Graph Representation", subtitle: "Things…", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Things and connections",
                    paragraphs: ["A **graph** models any collection of entities (**vertices / nodes**) linked by relationships (**edges**): roads, friendships, dependencies, web links."],
                    lines: [1],
                    cards: [Curriculum.kvCard("Graph G", rows: [MetricRow(label: "Vertices V", values: ["4"]), MetricRow(label: "Edges E", values: ["4"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .active), IsoGraphNode("B", x: 0.50, y: 0.22), IsoGraphNode("C", x: 0.50, y: 0.78), IsoGraphNode("D", x: 0.84, y: 0.50)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("B", "D"), IsoGraphEdge("C", "D")], directed: false)),
                Curriculum.step(2, badge: "ADJ LIST", title: "Adjacency list: each node lists its neighbors",
                    paragraphs: ["Store a list of neighbors for every node. Sparse graphs (most real networks!) use only **O(V + E)** memory."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Adjacency list", rows: [MetricRow(label: "A", values: ["B, C"], highlighted: true), MetricRow(label: "B", values: ["A, D"]), MetricRow(label: "C", values: ["A, D"]), MetricRow(label: "D", values: ["B, C"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .active), IsoGraphNode("B", x: 0.50, y: 0.22, state: .done), IsoGraphNode("C", x: 0.50, y: 0.78, state: .done), IsoGraphNode("D", x: 0.84, y: 0.50)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D"), IsoGraphEdge("C", "D")], directed: false)),
                Curriculum.step(3, badge: "MATRIX", title: "Adjacency matrix: a V × V grid",
                    paragraphs: ["A 2D grid puts `1` at `(u, v)` if an edge connects them. Checking *\"is u linked to v?\"* takes O(1), at the cost of **O(V²)** space."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Matrix", rows: [MetricRow(label: "Edge check", values: ["O(1)"], highlighted: true), MetricRow(label: "Space", values: ["O(V²)"])])],
                    scene: .gridBoard(rows: 4, cols: 4, rowLabels: ["A", "B", "C", "D"], colLabels: ["A", "B", "C", "D"], cells: [IsoGridCell(row: 0, col: 1, label: "1", state: .active), IsoGridCell(row: 0, col: 2, label: "1", state: .active), IsoGridCell(row: 1, col: 0, label: "1"), IsoGridCell(row: 1, col: 3, label: "1"), IsoGridCell(row: 2, col: 0, label: "1"), IsoGridCell(row: 2, col: 3, label: "1"), IsoGridCell(row: 3, col: 1, label: "1"), IsoGridCell(row: 3, col: 2, label: "1")], highlightRow: 0)),
                Curriculum.step(4, badge: "DIRECTED", title: "One-way vs two-way edges",
                    paragraphs: ["**Directed** edges carry an arrow (A follows B). **Undirected** edges go both ways (A and B are friends)."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Direction", rows: [MetricRow(label: "Directed", values: ["u → v only"], highlighted: true), MetricRow(label: "Undirected", values: ["both u↔v"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .active), IsoGraphNode("B", x: 0.50, y: 0.22), IsoGraphNode("C", x: 0.50, y: 0.78), IsoGraphNode("D", x: 0.84, y: 0.50)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D"), IsoGraphEdge("C", "D")], directed: true)),
                Curriculum.step(5, badge: "WEIGHTED", title: "Weighted edges carry costs",
                    paragraphs: ["Attach a number (distance, time, toll) to each edge to model maps and routing problems."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Weights", rows: [MetricRow(label: "A → B", values: ["4"]), MetricRow(label: "A → C", values: ["1"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .active), IsoGraphNode("B", x: 0.50, y: 0.22), IsoGraphNode("C", x: 0.50, y: 0.78), IsoGraphNode("D", x: 0.84, y: 0.50)], edges: [IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("B", "D", weight: "3"), IsoGraphEdge("C", "D", weight: "2", active: true)], directed: false)),
                Curriculum.step(6, badge: "DONE", title: "Default to Adjacency Lists",
                    paragraphs: ["Most real-world graphs are sparse (`E ≪ V²`), making adjacency lists the default choice for BFS, DFS, and Dijkstra."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Rule of thumb", rows: [MetricRow(label: "Sparse graph", values: ["Adjacency List"], highlighted: true), MetricRow(label: "Dense / tiny V", values: ["Matrix"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, state: .done), IsoGraphNode("B", x: 0.50, y: 0.22, state: .done), IsoGraphNode("C", x: 0.50, y: 0.78, state: .done), IsoGraphNode("D", x: 0.84, y: 0.50, state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("C", "D", active: true)], directed: false))
            ]
        )
    }

    // SIGNATURE LESSON: Exact match to Algo Lab screenshot!
    private static var bfsLesson: Lesson {
        let code = [
            "bfs(start):",
            "    mark start as seen, put it in a queue",
            "    while the queue is not empty:",
            "        node ← take the front of the queue",
            "        for each neighbour of node:",
            "            if it has not been seen:",
            "                mark it as seen",
            "                put it at the back of the queue"
        ]
        return Curriculum.makeLesson(
            id: "breadth-first-search", chapterId: "08", index: 2, total: 13,
            title: "Breadth-First Search", subtitle: "Nearest first", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "START", title: "Nearest first",
                    paragraphs: ["Breadth-First Search explores a graph in expanding **rings of distance** from `A`.", "Start by marking `A` as seen at distance 0 and putting it in a queue."],
                    lines: [1, 2],
                    cards: [StateCard(title: "Waiting their turn", content: .badgeGroups([BadgeGroupRow(label: "Queue", subtitle: "front first", chips: [BadgeChip("A", highlighted: true)], highlighted: true), BadgeGroupRow(label: "Finished", chips: [])]))],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .active), IsoGraphNode("B", x: 0.45, y: 0.36), IsoGraphNode("C", x: 0.45, y: 0.76), IsoGraphNode("D", x: 0.82, y: 0.24), IsoGraphNode("E", x: 0.82, y: 0.52), IsoGraphNode("F", x: 0.82, y: 0.80)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("B", "D"), IsoGraphEdge("B", "E"), IsoGraphEdge("C", "E"), IsoGraphEdge("C", "F"), IsoGraphEdge("E", "F")], directed: false)),
                Curriculum.step(2, badge: "STEP", title: "The first ring",
                    paragraphs: ["Take `A` from the front of the queue. Its unseen neighbours, `B` and `C`, are 1 edge away — mark them seen and enqueue both."],
                    lines: [3, 4, 5, 6, 7, 8],
                    cards: [StateCard(title: "Waiting their turn", content: .badgeGroups([BadgeGroupRow(label: "Queue", subtitle: "front first", chips: [BadgeChip("B", highlighted: true), BadgeChip("C")], highlighted: true), BadgeGroupRow(label: "Finished", chips: [BadgeChip("A")])]))],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .active), IsoGraphNode("B", x: 0.45, y: 0.36, badge: "1", state: .active), IsoGraphNode("C", x: 0.45, y: 0.76, badge: "1", state: .active), IsoGraphNode("D", x: 0.82, y: 0.24), IsoGraphNode("E", x: 0.82, y: 0.52), IsoGraphNode("F", x: 0.82, y: 0.80)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D"), IsoGraphEdge("B", "E"), IsoGraphEdge("C", "E"), IsoGraphEdge("C", "F"), IsoGraphEdge("E", "F")], directed: false)),
                Curriculum.step(3, badge: "STEP", title: "The queue keeps the order",
                    paragraphs: ["`B` is at the front, so `B` goes next. Its unseen neighbours, `D` and `E`, are two edges from `A`. They join the *back* of the queue, behind `C`.", "Because it is a queue, everything at distance 1 is dealt with before anything at distance 2."],
                    lines: [3, 4, 5],
                    cards: [StateCard(title: "Waiting their turn", content: .badgeGroups([BadgeGroupRow(label: "Queue", subtitle: "front first", chips: [BadgeChip("C", highlighted: true), BadgeChip("D"), BadgeChip("E")], highlighted: true), BadgeGroupRow(label: "Finished", chips: [BadgeChip("A"), BadgeChip("B")])]))],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .active), IsoGraphNode("B", x: 0.45, y: 0.36, badge: "1", state: .active), IsoGraphNode("C", x: 0.45, y: 0.76, badge: "1", state: .active), IsoGraphNode("D", x: 0.82, y: 0.24, badge: "2", state: .active, hasDot: true), IsoGraphNode("E", x: 0.82, y: 0.52, badge: "2", state: .active), IsoGraphNode("F", x: 0.82, y: 0.80)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("B", "E"), IsoGraphEdge("C", "E"), IsoGraphEdge("C", "F"), IsoGraphEdge("E", "F")], directed: false)),
                Curriculum.step(4, badge: "STEP", title: "Seen means skip",
                    paragraphs: ["Next comes `C`. Its neighbour `E` is already marked seen, so we skip `E`! Only unseen `F` joins the queue at distance 2."],
                    lines: [6, 7, 8],
                    cards: [StateCard(title: "Waiting their turn", content: .badgeGroups([BadgeGroupRow(label: "Queue", subtitle: "front first", chips: [BadgeChip("D", highlighted: true), BadgeChip("E"), BadgeChip("F")], highlighted: true), BadgeGroupRow(label: "Finished", chips: [BadgeChip("A"), BadgeChip("B"), BadgeChip("C")])]))],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .done), IsoGraphNode("B", x: 0.45, y: 0.36, badge: "1", state: .done), IsoGraphNode("C", x: 0.45, y: 0.76, badge: "1", state: .active), IsoGraphNode("D", x: 0.82, y: 0.24, badge: "2", state: .done), IsoGraphNode("E", x: 0.82, y: 0.52, badge: "2", state: .done), IsoGraphNode("F", x: 0.82, y: 0.80, badge: "2", state: .active)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("B", "E", active: true), IsoGraphEdge("C", "E", dimmed: true), IsoGraphEdge("C", "F", active: true), IsoGraphEdge("E", "F")], directed: false)),
                Curriculum.step(5, badge: "DONE", title: "Shortest unweighted paths in O(V + E)",
                    paragraphs: ["`D`, `E`, and `F` drain from the queue with no unseen neighbours left. Every node now carries its exact **minimum hop count** from `A`."],
                    callout: StepCallout(label: "RULE OF THUMB", text: "Unweighted shortest path? Always reach for BFS first."),
                    lines: [3],
                    cards: [StateCard(title: "Waiting their turn", content: .badgeGroups([BadgeGroupRow(label: "Queue", subtitle: "empty", chips: []), BadgeGroupRow(label: "Finished", chips: [BadgeChip("A"), BadgeChip("B"), BadgeChip("C"), BadgeChip("D"), BadgeChip("E"), BadgeChip("F")], highlighted: true)]))],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .done), IsoGraphNode("B", x: 0.45, y: 0.36, badge: "1", state: .done), IsoGraphNode("C", x: 0.45, y: 0.76, badge: "1", state: .done), IsoGraphNode("D", x: 0.82, y: 0.24, badge: "2", state: .done), IsoGraphNode("E", x: 0.82, y: 0.52, badge: "2", state: .done), IsoGraphNode("F", x: 0.82, y: 0.80, badge: "2", state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("B", "E", active: true), IsoGraphEdge("C", "F", active: true)], directed: false))
            ]
        )
    }

    private static var dfsLesson: Lesson {
        let code = [
            "dfs(node):",
            "    mark node as seen",
            "    for each neighbour of node:",
            "        if neighbour is unseen:",
            "            dfs(neighbour)"
        ]
        return Curriculum.makeLesson(
            id: "depth-first-search", chapterId: "08", index: 3, total: 13,
            title: "Depth-First Search", subtitle: "As far as it goes", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "As far as it goes",
                    paragraphs: ["Instead of fanning out ring by ring, **Depth-First Search** plunges down one corridor as deep as possible before backing up."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Call stack", rows: [MetricRow(label: "Path", values: ["A"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.14, y: 0.54, badge: "1", state: .active), IsoGraphNode("B", x: 0.46, y: 0.30), IsoGraphNode("C", x: 0.46, y: 0.78), IsoGraphNode("D", x: 0.80, y: 0.24), IsoGraphNode("E", x: 0.80, y: 0.62)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("B", "D"), IsoGraphEdge("B", "E"), IsoGraphEdge("C", "E")], directed: false)),
                Curriculum.step(2, badge: "PLUNGE", title: "Follow the first unseen edge",
                    paragraphs: ["From `A` go to `B`, and immediately from `B` dive into `D` — ignoring `C` for now."],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("Call stack", rows: [MetricRow(label: "Path", values: ["A → B → D"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.14, y: 0.54, badge: "1", state: .done), IsoGraphNode("B", x: 0.46, y: 0.30, badge: "2", state: .done), IsoGraphNode("C", x: 0.46, y: 0.78), IsoGraphNode("D", x: 0.80, y: 0.24, badge: "3", state: .active), IsoGraphNode("E", x: 0.80, y: 0.62)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C"), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("B", "E"), IsoGraphEdge("C", "E")], directed: false)),
                Curriculum.step(3, badge: "BACKTRACK", title: "Hit a dead end and step back",
                    paragraphs: ["`D` has no unseen neighbours. Return back to `B` and try `B`’s next neighbour: `E`."],
                    lines: [3, 5],
                    cards: [Curriculum.kvCard("Call stack", rows: [MetricRow(label: "Path", values: ["A → B → E"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.14, y: 0.54, badge: "1", state: .done), IsoGraphNode("B", x: 0.46, y: 0.30, badge: "2", state: .done), IsoGraphNode("C", x: 0.46, y: 0.78), IsoGraphNode("D", x: 0.80, y: 0.24, badge: "3", state: .done), IsoGraphNode("E", x: 0.80, y: 0.62, badge: "4", state: .active)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C"), IsoGraphEdge("B", "D"), IsoGraphEdge("B", "E", active: true), IsoGraphEdge("C", "E")], directed: false)),
                Curriculum.step(4, badge: "PLUNGE", title: "Reach C from E",
                    paragraphs: ["From `E`, `C` is unseen, so DFS steps straight into `C` — visiting `C` at depth 3 even though `C` sits 1 hop from `A`!"],
                    callout: StepCallout(label: "NOTICE", text: "Unlike BFS, DFS does NOT guarantee shortest paths."),
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Call stack", rows: [MetricRow(label: "Path", values: ["A → B → E → C"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.14, y: 0.54, badge: "1", state: .done), IsoGraphNode("B", x: 0.46, y: 0.30, badge: "2", state: .done), IsoGraphNode("C", x: 0.46, y: 0.78, badge: "5", state: .active), IsoGraphNode("D", x: 0.80, y: 0.24, badge: "3", state: .done), IsoGraphNode("E", x: 0.80, y: 0.62, badge: "4", state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", dimmed: true), IsoGraphEdge("B", "D"), IsoGraphEdge("B", "E", active: true), IsoGraphEdge("C", "E", active: true)], directed: false)),
                Curriculum.step(5, badge: "UNWIND", title: "Unwind the call stack",
                    paragraphs: ["`C` sees only already-visited `A` and `E`. Recursion unwinds cleanly back to `A`."],
                    lines: [2, 4],
                    cards: [Curriculum.kvCard("Visited", rows: [MetricRow(label: "Order", values: ["A, B, D, E, C"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.14, y: 0.54, badge: "1", state: .done), IsoGraphNode("B", x: 0.46, y: 0.30, badge: "2", state: .done), IsoGraphNode("C", x: 0.46, y: 0.78, badge: "5", state: .done), IsoGraphNode("D", x: 0.80, y: 0.24, badge: "3", state: .done), IsoGraphNode("E", x: 0.80, y: 0.62, badge: "4", state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("B", "E", active: true), IsoGraphEdge("C", "E", active: true)], directed: false)),
                Curriculum.step(6, badge: "DONE", title: "O(V + E) backbone of graph algorithms",
                    paragraphs: ["DFS powers cycle detection, topological sorting, strongly connected components, and maze backtracking."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(V + E)"], highlighted: true), MetricRow(label: "Stack", values: ["O(V)"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.14, y: 0.54, state: .done), IsoGraphNode("B", x: 0.46, y: 0.30, state: .done), IsoGraphNode("C", x: 0.46, y: 0.78, state: .done), IsoGraphNode("D", x: 0.80, y: 0.24, state: .done), IsoGraphNode("E", x: 0.80, y: 0.62, state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("B", "E", active: true), IsoGraphEdge("C", "E", active: true)], directed: false))
            ]
        )
    }

    private static var connectedComponentsLesson: Lesson {
        let code = [
            "components(graph):",
            "    count ← 0",
            "    for each node in graph:",
            "        if node is unseen:",
            "            dfs(node)        // paint whole island",
            "            count ← count + 1"
        ]
        return Curriculum.makeLesson(
            id: "connected-components", chapterId: "08", index: 4, total: 13,
            title: "Connected Components", subtitle: "How many pieces?", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "How many pieces?",
                    paragraphs: ["A graph does not have to be one connected web — it can break into separate **islands** (connected components)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Components", rows: [MetricRow(label: "Found so far", values: ["0"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30), IsoGraphNode("B", x: 0.44, y: 0.24), IsoGraphNode("C", x: 0.26, y: 0.72), IsoGraphNode("D", x: 0.74, y: 0.32), IsoGraphNode("E", x: 0.84, y: 0.72)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("D", "E")], directed: false)),
                Curriculum.step(2, badge: "ISLAND 1", title: "Flood-fill the first island",
                    paragraphs: ["Start DFS from unseen `A`: it paints `A, B, C` as Component #1."],
                    lines: [3, 4, 5, 6],
                    cards: [Curriculum.kvCard("Components", rows: [MetricRow(label: "Island #1", values: ["A, B, C"], highlighted: true), MetricRow(label: "Count", values: ["1"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, badge: "#1", state: .active), IsoGraphNode("B", x: 0.44, y: 0.24, badge: "#1", state: .active), IsoGraphNode("C", x: 0.26, y: 0.72, badge: "#1", state: .active), IsoGraphNode("D", x: 0.74, y: 0.32), IsoGraphNode("E", x: 0.84, y: 0.72)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("D", "E")], directed: false)),
                Curriculum.step(3, badge: "SKIP", title: "Skip already painted nodes",
                    paragraphs: ["The outer loop checks `B` and `C` — already seen, so skip! Next unseen node is `D`."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Scan", rows: [MetricRow(label: "Next unseen", values: ["D"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, badge: "#1", state: .done), IsoGraphNode("B", x: 0.44, y: 0.24, badge: "#1", state: .done), IsoGraphNode("C", x: 0.26, y: 0.72, badge: "#1", state: .done), IsoGraphNode("D", x: 0.74, y: 0.32, state: .active), IsoGraphNode("E", x: 0.84, y: 0.72)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("D", "E")], directed: false)),
                Curriculum.step(4, badge: "ISLAND 2", title: "Flood-fill the second island",
                    paragraphs: ["DFS from `D` paints `D` and `E` as Component #2. Every node is now visited."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Components", rows: [MetricRow(label: "Island #1", values: ["A, B, C"]), MetricRow(label: "Island #2", values: ["D, E"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, badge: "#1", state: .done), IsoGraphNode("B", x: 0.44, y: 0.24, badge: "#1", state: .done), IsoGraphNode("C", x: 0.26, y: 0.72, badge: "#1", state: .done), IsoGraphNode("D", x: 0.74, y: 0.32, badge: "#2", state: .active), IsoGraphNode("E", x: 0.84, y: 0.72, badge: "#2", state: .active)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("D", "E", active: true)], directed: false)),
                Curriculum.step(5, badge: "DONE", title: "Every node visited once: O(V + E)",
                    paragraphs: ["This exact loop counts islands on grids, clusters in social graphs, and isolated circuits."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Result", rows: [MetricRow(label: "Total pieces", values: ["2"], highlighted: true), MetricRow(label: "Time", values: ["O(V + E)"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, badge: "#1", state: .done), IsoGraphNode("B", x: 0.44, y: 0.24, badge: "#1", state: .done), IsoGraphNode("C", x: 0.26, y: 0.72, badge: "#1", state: .done), IsoGraphNode("D", x: 0.74, y: 0.32, badge: "#2", state: .done), IsoGraphNode("E", x: 0.84, y: 0.72, badge: "#2", state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("D", "E", active: true)], directed: false))
            ]
        )
    }

    private static var cycleDetectionLesson: Lesson {
        let code = [
            "dfs(u):",
            "    color[u] ← VISITING",
            "    for v in adj[u]:",
            "        if color[v] == VISITING: return CYCLE!",
            "        if color[v] == UNSEEN:   dfs(v)",
            "    color[u] ← DONE"
        ]
        return Curriculum.makeLesson(
            id: "cycle-detection", chapterId: "08", index: 5, total: 13,
            title: "Cycle Detection", subtitle: "Going round in circles", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Going round in circles",
                    paragraphs: ["In a directed graph, seeing a visited node does NOT always mean a cycle! We use **three states**: `UNSEEN`, `VISITING` (on current stack), and `DONE`."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("States", rows: [MetricRow(label: "VISITING", values: ["A"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.50, badge: "ACT", state: .active), IsoGraphNode("B", x: 0.52, y: 0.24), IsoGraphNode("C", x: 0.82, y: 0.50), IsoGraphNode("D", x: 0.52, y: 0.78)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("B", "C"), IsoGraphEdge("C", "D"), IsoGraphEdge("D", "B")], directed: true)),
                Curriculum.step(2, badge: "WALK", title: "Mark active recursion path",
                    paragraphs: ["`A → B → C → D` are all marked `VISITING` because none of their DFS calls have finished yet."],
                    lines: [2, 5],
                    cards: [Curriculum.kvCard("Active stack", rows: [MetricRow(label: "VISITING", values: ["A → B → C → D"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.50, badge: "ACT", state: .active), IsoGraphNode("B", x: 0.52, y: 0.24, badge: "ACT", state: .active), IsoGraphNode("C", x: 0.82, y: 0.50, badge: "ACT", state: .active), IsoGraphNode("D", x: 0.52, y: 0.78, badge: "ACT", state: .active)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("B", "C", active: true), IsoGraphEdge("C", "D", active: true), IsoGraphEdge("D", "B")], directed: true)),
                Curriculum.step(3, badge: "BACK EDGE", title: "D points back to VISITING node B!",
                    paragraphs: ["Edge `D → B` hits a node currently marked `VISITING`! That **back-edge** proves `B → C → D → B` is a cycle!"],
                    callout: StepCallout(label: "NOTICE", text: "Hitting a DONE node is just a diamond merge (no cycle). Hitting a VISITING node is a cycle!"),
                    lines: [4],
                    cards: [Curriculum.kvCard("Cycle found!", rows: [MetricRow(label: "Back-edge", values: ["D → B"], highlighted: true), MetricRow(label: "Loop", values: ["B → C → D → B"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.50, state: .done), IsoGraphNode("B", x: 0.52, y: 0.24, badge: "LOOP", state: .warning), IsoGraphNode("C", x: 0.82, y: 0.50, state: .active), IsoGraphNode("D", x: 0.52, y: 0.78, state: .active)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("B", "C", active: true), IsoGraphEdge("C", "D", active: true), IsoGraphEdge("D", "B", active: true)], directed: true)),
                Curriculum.step(4, badge: "FINISH", title: "Marking DONE avoids false alarms",
                    paragraphs: ["Once a node’s recursion returns, flip it to `DONE` so another branch merging into it won’t falsely trigger a cycle."],
                    lines: [6],
                    cards: [Curriculum.kvCard("3-color DFS", rows: [MetricRow(label: "UNSEEN / VISITING / DONE", values: ["Exact"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.50, badge: "DONE", state: .done), IsoGraphNode("B", x: 0.52, y: 0.24, badge: "DONE", state: .done), IsoGraphNode("C", x: 0.82, y: 0.50, badge: "DONE", state: .done), IsoGraphNode("D", x: 0.52, y: 0.78, badge: "DONE", state: .done)], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "D"), IsoGraphEdge("B", "C"), IsoGraphEdge("D", "C")], directed: true)),
                Curriculum.step(5, badge: "DONE", title: "Deadlocks & circular imports",
                    paragraphs: ["Build systems, package managers, and spreadsheets use 3-color DFS in **O(V + E)** to catch circular dependencies."],
                    lines: [4, 6],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(V + E)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.50, state: .done), IsoGraphNode("B", x: 0.52, y: 0.24, state: .warning), IsoGraphNode("C", x: 0.82, y: 0.50, state: .warning), IsoGraphNode("D", x: 0.52, y: 0.78, state: .warning)], edges: [IsoGraphEdge("B", "C", active: true), IsoGraphEdge("C", "D", active: true), IsoGraphEdge("D", "B", active: true)], directed: true))
            ]
        )
    }

    private static var topologicalSortLesson: Lesson {
        let code = [
            "kahn(graph):",
            "    q ← all nodes with in-degree 0",
            "    while q not empty:",
            "        u ← q.dequeue(); output u",
            "        for v in adj[u]:",
            "            in_deg[v] -= 1",
            "            if in_deg[v] == 0: q.enqueue(v)"
        ]
        return Curriculum.makeLesson(
            id: "topological-sort", chapterId: "08", index: 6, total: 13,
            title: "Topological Sort", subtitle: "What must come first", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "What must come first",
                    paragraphs: ["Order tasks in a **DAG** (Directed Acyclic Graph) so every prerequisite comes before whatever depends on it."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("In-degrees", rows: [MetricRow(label: "Ready (0 prereqs)", values: ["A"], highlighted: true), MetricRow(label: "Waiting", values: ["B:1, C:1, D:2"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, badge: "0", state: .active), IsoGraphNode("B", x: 0.48, y: 0.24, badge: "1"), IsoGraphNode("C", x: 0.48, y: 0.76, badge: "1"), IsoGraphNode("D", x: 0.84, y: 0.50, badge: "2")], edges: [IsoGraphEdge("A", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("B", "D"), IsoGraphEdge("C", "D")], directed: true)),
                Curriculum.step(2, badge: "PEEL", title: "Finish A, unlock B and C",
                    paragraphs: ["`A` has 0 prerequisites — output `A` and cross off its outgoing edges! Both `B` and `C` drop to in-degree `0` and enter the ready queue."],
                    lines: [3, 4, 5, 6, 7],
                    cards: [Curriculum.kvCard("Order so far", rows: [MetricRow(label: "Output", values: ["A"], highlighted: true), MetricRow(label: "Ready", values: ["B, C"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, badge: "✓", state: .done), IsoGraphNode("B", x: 0.48, y: 0.24, badge: "0", state: .active), IsoGraphNode("C", x: 0.48, y: 0.76, badge: "0", state: .active), IsoGraphNode("D", x: 0.84, y: 0.50, badge: "2")], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D"), IsoGraphEdge("C", "D")], directed: true)),
                Curriculum.step(3, badge: "PEEL", title: "Finish B — D still needs C",
                    paragraphs: ["Output `B` and decrement `D`’s in-degree from `2` to `1`. `D` is NOT ready yet."],
                    lines: [4, 6],
                    cards: [Curriculum.kvCard("Order so far", rows: [MetricRow(label: "Output", values: ["A, B"], highlighted: true), MetricRow(label: "D prereqs left", values: ["1"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, badge: "✓", state: .done), IsoGraphNode("B", x: 0.48, y: 0.24, badge: "✓", state: .done), IsoGraphNode("C", x: 0.48, y: 0.76, badge: "0", state: .active), IsoGraphNode("D", x: 0.84, y: 0.50, badge: "1")], edges: [IsoGraphEdge("A", "B", dimmed: true), IsoGraphEdge("A", "C", dimmed: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("C", "D")], directed: true)),
                Curriculum.step(4, badge: "UNLOCK", title: "Finish C, unlock D",
                    paragraphs: ["Output `C`! `D` drops to `0` prerequisites and joins the queue."],
                    lines: [4, 6, 7],
                    cards: [Curriculum.kvCard("Order so far", rows: [MetricRow(label: "Output", values: ["A, B, C"], highlighted: true), MetricRow(label: "Ready", values: ["D"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, badge: "✓", state: .done), IsoGraphNode("B", x: 0.48, y: 0.24, badge: "✓", state: .done), IsoGraphNode("C", x: 0.48, y: 0.76, badge: "✓", state: .done), IsoGraphNode("D", x: 0.84, y: 0.50, badge: "0", state: .active)], edges: [IsoGraphEdge("C", "D", active: true)], directed: true)),
                Curriculum.step(5, badge: "CYCLE CHECK", title: "Bonus: detects cycles automatically",
                    paragraphs: ["If the queue empties before all `V` nodes are output, the remaining nodes are locked in a **cycle** — no valid ordering exists!"],
                    callout: StepCallout(label: "NOTICE", text: "output.length < V means the graph contains a cycle."),
                    lines: [3],
                    cards: [Curriculum.kvCard("Final order", rows: [MetricRow(label: "Result", values: ["A → B → C → D"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["A", "B", "C", "D"], done: [0, 1, 2, 3]), pointers: [], windowStart: 0, windowEnd: 3, target: nil, caption: "Valid topological order")),
                Curriculum.step(6, badge: "DONE", title: "Compilers, Makefiles & course schedules",
                    paragraphs: ["Kahn’s algorithm runs in **O(V + E)** and naturally exposes parallelizable tasks (everything in the queue at the same time!)."],
                    lines: [2, 7],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(V + E)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.50, badge: "1", state: .done), IsoGraphNode("B", x: 0.48, y: 0.24, badge: "2", state: .done), IsoGraphNode("C", x: 0.48, y: 0.76, badge: "3", state: .done), IsoGraphNode("D", x: 0.84, y: 0.50, badge: "4", state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("B", "D", active: true), IsoGraphEdge("C", "D", active: true)], directed: true))
            ]
        )
    }

    private static var sccLesson: Lesson {
        let code = [
            "kosaraju(G):",
            "    1. DFS on G, push nodes onto stack as they finish",
            "    2. Reverse every edge to form G_rev",
            "    3. Pop nodes from stack; DFS on G_rev",
            "       each DFS tree is one SCC!"
        ]
        return Curriculum.makeLesson(
            id: "strongly-connected-components", chapterId: "08", index: 7, total: 13,
            title: "Strongly Connected Components", subtitle: "There, but not back", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "There, but not back",
                    paragraphs: ["In a directed graph, two nodes belong to the same **Strongly Connected Component (SCC)** only if each can reach the other — round-trip!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("SCCs", rows: [MetricRow(label: "Cycle {A,B,C}", values: ["Mutual reach"], highlighted: true), MetricRow(label: "Bridge C→D", values: ["One-way"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.30, state: .active), IsoGraphNode("B", x: 0.42, y: 0.22, state: .active), IsoGraphNode("C", x: 0.34, y: 0.72, state: .active), IsoGraphNode("D", x: 0.72, y: 0.35), IsoGraphNode("E", x: 0.84, y: 0.72)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("B", "C", active: true), IsoGraphEdge("C", "A", active: true), IsoGraphEdge("C", "D"), IsoGraphEdge("D", "E"), IsoGraphEdge("E", "D")], directed: true)),
                Curriculum.step(2, badge: "PASS 1", title: "Record DFS finish order",
                    paragraphs: ["Run DFS on `G` and push each node onto a stack when it **finishes**. Source SCCs finish last and end up on top of the stack."],
                    lines: [2],
                    cards: [Curriculum.kvCard("Finish stack", rows: [MetricRow(label: "Top → Bottom", values: ["A, B, C, D, E"], highlighted: true)])],
                    scene: .stackQueue(mode: .stack, items: [IsoBlockItem("E"), IsoBlockItem("D"), IsoBlockItem("C"), IsoBlockItem("B"), IsoBlockItem("A", state: .active)], floatingItem: nil, topLabel: "FINISH LAST", bottomLabel: "STACK")),
                Curriculum.step(3, badge: "REVERSE", title: "Flip every arrow around",
                    paragraphs: ["Reversing all edges keeps every mutual cycle intact (`{A,B,C}` and `{D,E}` stay strongly connected), while reversing the one-way bridge `C → D` into `D → C`!"],
                    lines: [3],
                    cards: [Curriculum.kvCard("Reversed G_rev", rows: [MetricRow(label: "Bridge flipped", values: ["D → C"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.30), IsoGraphNode("B", x: 0.42, y: 0.22), IsoGraphNode("C", x: 0.34, y: 0.72), IsoGraphNode("D", x: 0.72, y: 0.35), IsoGraphNode("E", x: 0.84, y: 0.72)], edges: [IsoGraphEdge("B", "A"), IsoGraphEdge("C", "B"), IsoGraphEdge("A", "C"), IsoGraphEdge("D", "C", active: true), IsoGraphEdge("E", "D"), IsoGraphEdge("D", "E")], directed: true)),
                Curriculum.step(4, badge: "PASS 2", title: "Pop A — trapped inside its own SCC!",
                    paragraphs: ["Pop `A` and run DFS on `G_rev`. Because the bridge now points *inward* (`D → C`), DFS visits `{A, B, C}` and cannot escape into `{D, E}`!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("SCC #1", rows: [MetricRow(label: "Nodes", values: ["A, B, C"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.30, badge: "#1", state: .active), IsoGraphNode("B", x: 0.42, y: 0.22, badge: "#1", state: .active), IsoGraphNode("C", x: 0.34, y: 0.72, badge: "#1", state: .active), IsoGraphNode("D", x: 0.72, y: 0.35), IsoGraphNode("E", x: 0.84, y: 0.72)], edges: [IsoGraphEdge("B", "A", active: true), IsoGraphEdge("C", "B", active: true), IsoGraphEdge("A", "C", active: true), IsoGraphEdge("D", "C", dimmed: true), IsoGraphEdge("D", "E"), IsoGraphEdge("E", "D")], directed: true)),
                Curriculum.step(5, badge: "PASS 2", title: "Pop D — discovers SCC #2",
                    paragraphs: ["Skip already visited `B` and `C`. Pop `D` → DFS on `G_rev` discovers `{D, E}` as SCC #2!"],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("SCC #2", rows: [MetricRow(label: "Nodes", values: ["D, E"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.30, badge: "#1", state: .done), IsoGraphNode("B", x: 0.42, y: 0.22, badge: "#1", state: .done), IsoGraphNode("C", x: 0.34, y: 0.72, badge: "#1", state: .done), IsoGraphNode("D", x: 0.72, y: 0.35, badge: "#2", state: .active), IsoGraphNode("E", x: 0.84, y: 0.72, badge: "#2", state: .active)], edges: [IsoGraphEdge("D", "E", active: true), IsoGraphEdge("E", "D", active: true)], directed: true)),
                Curriculum.step(6, badge: "CONDENSE", title: "Shrink every SCC to one super-node",
                    paragraphs: ["Collapsing each SCC into a single node ALWAYS turns ANY directed graph into a clean **DAG**!"],
                    lines: [5],
                    cards: [Curriculum.kvCard("Condensation", rows: [MetricRow(label: "Super-DAG", values: ["SCC#1 → SCC#2"], highlighted: true)])],
                    scene: .linkedChain(nodes: [IsoChainNode("{A,B,C}", state: .active), IsoChainNode("{D,E}", state: .done)], links: [IsoChainLink(0, 1, active: true)], pointers: [IsoPointer("DAG!", at: 0, above: true, accent: true)], doubly: false)),
                Curriculum.step(7, badge: "DONE", title: "Two DFS passes = O(V + E)",
                    paragraphs: ["Kosaraju’s (and Tarjan’s single-pass variant) find all SCCs in strictly linear time."],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(V + E)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.30, badge: "#1", state: .done), IsoGraphNode("B", x: 0.42, y: 0.22, badge: "#1", state: .done), IsoGraphNode("C", x: 0.34, y: 0.72, badge: "#1", state: .done), IsoGraphNode("D", x: 0.72, y: 0.35, badge: "#2", state: .done), IsoGraphNode("E", x: 0.84, y: 0.72, badge: "#2", state: .done)], edges: [IsoGraphEdge("A", "B", active: true), IsoGraphEdge("B", "C", active: true), IsoGraphEdge("C", "A", active: true), IsoGraphEdge("C", "D"), IsoGraphEdge("D", "E", active: true), IsoGraphEdge("E", "D", active: true)], directed: true))
            ]
        )
    }

    // SIGNATURE LESSON: Exact match to Algo Lab Shortest Paths (Dijkstra) screenshot!
    private static var shortestPathsLesson: Lesson {
        let code = [
            "shortest_paths(start):",
            "    best[start] ← 0, all the others ← ∞",
            "    while some node is not settled:",
            "        node ← the nearest unsettled node",
            "        settle it",
            "        for each neighbour, by an edge w:",
            "            if best[node] + w < best[neighbour]:",
            "                best[neighbour] ← best[node] + w"
        ]
        func distCard(a: String, b: String, c: String, d: String, e: String, settled: Set<String>, active: String?) -> StateCard {
            Curriculum.kvCard("Best known distance from A", rows: [
                MetricRow(label: "A", subtitle: settled.contains("A") ? "settled" : nil, values: [a], highlighted: active == "A"),
                MetricRow(label: "B", subtitle: settled.contains("B") ? "settled" : nil, values: [b], highlighted: active == "B"),
                MetricRow(label: "C", subtitle: settled.contains("C") ? "settled" : nil, values: [c], highlighted: active == "C"),
                MetricRow(label: "D", subtitle: settled.contains("D") ? "settled" : nil, values: [d], highlighted: active == "D"),
                MetricRow(label: "E", subtitle: settled.contains("E") ? "settled" : nil, values: [e], highlighted: active == "E")
            ])
        }
        return Curriculum.makeLesson(
            id: "shortest-paths", chapterId: "08", index: 8, total: 13,
            title: "Shortest Paths", subtitle: "Not all edges are equal", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Not all edges are equal",
                    paragraphs: ["When edges carry different **weights** (costs), fewer hops does not always mean cheaper! A two-hop detour `A → C → B` costs `1 + 2 = 3`, beating the direct edge `4`."],
                    lines: [1],
                    cards: [distCard(a: "0", b: "∞", c: "∞", d: "∞", e: "∞", settled: [], active: "A")],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, state: .active), IsoGraphNode("B", x: 0.45, y: 0.34), IsoGraphNode("C", x: 0.45, y: 0.74), IsoGraphNode("D", x: 0.82, y: 0.34), IsoGraphNode("E", x: 0.82, y: 0.74)], edges: [IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("A", "C", weight: "1"), IsoGraphEdge("B", "C", weight: "2"), IsoGraphEdge("B", "D", weight: "3"), IsoGraphEdge("C", "E", weight: "7"), IsoGraphEdge("D", "E", weight: "1")], directed: false)),
                Curriculum.step(2, badge: "INIT", title: "Best guesses",
                    paragraphs: ["Dijkstra’s algorithm starts with `best[A] = 0` and every other node at `∞` (not reached yet)."],
                    lines: [2],
                    cards: [distCard(a: "0", b: "∞", c: "∞", d: "∞", e: "∞", settled: [], active: "A")],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .active), IsoGraphNode("B", x: 0.45, y: 0.34, badge: "∞"), IsoGraphNode("C", x: 0.45, y: 0.74, badge: "∞"), IsoGraphNode("D", x: 0.82, y: 0.34, badge: "∞"), IsoGraphNode("E", x: 0.82, y: 0.74, badge: "∞")], edges: [IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("A", "C", weight: "1"), IsoGraphEdge("B", "C", weight: "2"), IsoGraphEdge("B", "D", weight: "3"), IsoGraphEdge("C", "E", weight: "7"), IsoGraphEdge("D", "E", weight: "1")], directed: false)),
                Curriculum.step(3, badge: "STEP", title: "Settle the nearest",
                    paragraphs: ["The unsettled node with the smallest distance is `A`, at 0. Nothing can be closer, so 0 is final: `A` is **settled**.", "Now try each edge out of `A`. `B` can be reached for 4 and `C` for 1, both better than infinity."],
                    lines: [4, 5, 6, 7],
                    cards: [distCard(a: "0", b: "4", c: "1", d: "∞", e: "∞", settled: ["A"], active: "A")],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, state: .active), IsoGraphNode("B", x: 0.45, y: 0.34), IsoGraphNode("C", x: 0.45, y: 0.74), IsoGraphNode("D", x: 0.82, y: 0.34, badge: "∞"), IsoGraphNode("E", x: 0.82, y: 0.74, badge: "∞")], edges: [IsoGraphEdge("A", "B", weight: "4", active: false), IsoGraphEdge("A", "C", weight: "1", active: false), IsoGraphEdge("B", "C", weight: "2"), IsoGraphEdge("B", "D", weight: "3"), IsoGraphEdge("C", "E", weight: "7"), IsoGraphEdge("D", "E", weight: "1", dimmed: true)], directed: false)),
                Curriculum.step(4, badge: "RELAX", title: "A better way round",
                    paragraphs: ["The nearest unsettled node is `C` (at 1). Settle `C`! Through `C`, `B` costs `1 + 2 = 3 < 4` — **relax** `B` down to `3`! And `E` updates to `1 + 7 = 8`."],
                    lines: [6, 7, 8],
                    cards: [distCard(a: "0", b: "3", c: "1", d: "∞", e: "8", settled: ["A", "C"], active: "C")],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .done), IsoGraphNode("B", x: 0.45, y: 0.34, badge: "3", state: .active), IsoGraphNode("C", x: 0.45, y: 0.74, badge: "1", state: .active), IsoGraphNode("D", x: 0.82, y: 0.34, badge: "∞"), IsoGraphNode("E", x: 0.82, y: 0.74, badge: "8")], edges: [IsoGraphEdge("A", "B", weight: "4", dimmed: true), IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("B", "C", weight: "2", active: true), IsoGraphEdge("B", "D", weight: "3"), IsoGraphEdge("C", "E", weight: "7", active: true), IsoGraphEdge("D", "E", weight: "1")], directed: false)),
                Curriculum.step(5, badge: "STEP", title: "Outwards by cost",
                    paragraphs: ["Settle `B` (at 3) → `D` becomes `3 + 3 = 6`. Then settle `D` (at 6) → `E` improves from `8` down to `6 + 1 = 7`!"],
                    lines: [4, 5, 7, 8],
                    cards: [distCard(a: "0", b: "3", c: "1", d: "6", e: "7", settled: ["A", "C", "B", "D"], active: "D")],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .done), IsoGraphNode("B", x: 0.45, y: 0.34, badge: "3", state: .done), IsoGraphNode("C", x: 0.45, y: 0.74, badge: "1", state: .done), IsoGraphNode("D", x: 0.82, y: 0.34, badge: "6", state: .active), IsoGraphNode("E", x: 0.82, y: 0.74, badge: "7", state: .active)], edges: [IsoGraphEdge("A", "B", weight: "4", dimmed: true), IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("B", "C", weight: "2", active: true), IsoGraphEdge("B", "D", weight: "3", active: true), IsoGraphEdge("C", "E", weight: "7", dimmed: true), IsoGraphEdge("D", "E", weight: "1", active: true)], directed: false)),
                Curriculum.step(6, badge: "DONE", title: "All settled in O((V + E) log V)",
                    paragraphs: ["With a priority queue picking the nearest unsettled node, Dijkstra finds every shortest path when all edge weights are **non-negative**."],
                    callout: StepCallout(label: "NOTICE", text: "Negative weights break Dijkstra's greedy guarantee — that is why Bellman–Ford exists."),
                    lines: [3, 4],
                    cards: [distCard(a: "0", b: "3", c: "1", d: "6", e: "7", settled: ["A", "B", "C", "D", "E"], active: "E")],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.12, y: 0.56, badge: "0", state: .done), IsoGraphNode("B", x: 0.45, y: 0.34, badge: "3", state: .done), IsoGraphNode("C", x: 0.45, y: 0.74, badge: "1", state: .done), IsoGraphNode("D", x: 0.82, y: 0.34, badge: "6", state: .done), IsoGraphNode("E", x: 0.82, y: 0.74, badge: "7", state: .done)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("B", "C", weight: "2", active: true), IsoGraphEdge("B", "D", weight: "3", active: true), IsoGraphEdge("D", "E", weight: "1", active: true)], directed: false))
            ]
        )
    }

    private static var bellmanFordLesson: Lesson {
        let code = [
            "bellman_ford(start):",
            "    dist[start] ← 0, others ← ∞",
            "    repeat V - 1 times:",
            "        for each edge (u → v, w):",
            "            if dist[u] + w < dist[v]:",
            "                dist[v] ← dist[u] + w",
            "    // one extra pass detects negative cycles!"
        ]
        return Curriculum.makeLesson(
            id: "bellman-ford", chapterId: "08", index: 9, total: 13,
            title: "Bellman–Ford", subtitle: "A road that pays you", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "PROBLEM", title: "A road that pays you",
                    paragraphs: ["Edge `C → B` has weight **−5**! Dijkstra would lock `B = 3` prematurely and miss the cheaper path `A → C → B` (`4 − 5 = −1`)."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Distances", rows: [MetricRow(label: "A / B / C", values: ["0 / ∞ / ∞"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.52, badge: "0", state: .active), IsoGraphNode("B", x: 0.54, y: 0.24, badge: "∞"), IsoGraphNode("C", x: 0.54, y: 0.78, badge: "∞"), IsoGraphNode("D", x: 0.84, y: 0.52, badge: "∞")], edges: [IsoGraphEdge("A", "B", weight: "3"), IsoGraphEdge("A", "C", weight: "4"), IsoGraphEdge("C", "B", weight: "-5", active: true), IsoGraphEdge("B", "D", weight: "2")], directed: true)),
                Curriculum.step(2, badge: "PASS 1", title: "Relax every edge once",
                    paragraphs: ["Pass 1 finds all 1-edge paths: `B = 3`, `C = 4`."],
                    lines: [3, 4, 5, 6],
                    cards: [Curriculum.kvCard("After pass 1", rows: [MetricRow(label: "B", values: ["3"]), MetricRow(label: "C", values: ["4"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.52, badge: "0", state: .done), IsoGraphNode("B", x: 0.54, y: 0.24, badge: "3", state: .active), IsoGraphNode("C", x: 0.54, y: 0.78, badge: "4", state: .active), IsoGraphNode("D", x: 0.84, y: 0.52, badge: "∞")], edges: [IsoGraphEdge("A", "B", weight: "3", active: true), IsoGraphEdge("A", "C", weight: "4", active: true), IsoGraphEdge("C", "B", weight: "-5"), IsoGraphEdge("B", "D", weight: "2")], directed: true)),
                Curriculum.step(3, badge: "PASS 2", title: "Negative edge lowers B to −1!",
                    paragraphs: ["Pass 2 relaxes `C → B (−5)`: `4 + (−5) = −1 < 3`! `B` drops to `−1`, and `D` becomes `−1 + 2 = 1`."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("After pass 2", rows: [MetricRow(label: "B", values: ["-1"], highlighted: true), MetricRow(label: "D", values: ["1"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.52, badge: "0", state: .done), IsoGraphNode("B", x: 0.54, y: 0.24, badge: "-1", state: .active), IsoGraphNode("C", x: 0.54, y: 0.78, badge: "4", state: .done), IsoGraphNode("D", x: 0.84, y: 0.52, badge: "1", state: .active)], edges: [IsoGraphEdge("A", "B", weight: "3", dimmed: true), IsoGraphEdge("A", "C", weight: "4", active: true), IsoGraphEdge("C", "B", weight: "-5", active: true), IsoGraphEdge("B", "D", weight: "2", active: true)], directed: true)),
                Curriculum.step(4, badge: "WHY V-1?", title: "No simple path has more than V − 1 edges",
                    paragraphs: ["Each pass extends accurate distances by at least one edge. With 4 nodes, 3 passes guarantee every simple shortest path is settled."],
                    lines: [3],
                    cards: [Curriculum.kvCard("Guarantee", rows: [MetricRow(label: "Passes needed", values: ["V - 1 = 3"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.52, badge: "0", state: .done), IsoGraphNode("B", x: 0.54, y: 0.24, badge: "-1", state: .done), IsoGraphNode("C", x: 0.54, y: 0.78, badge: "4", state: .done), IsoGraphNode("D", x: 0.84, y: 0.52, badge: "1", state: .done)], edges: [IsoGraphEdge("A", "C", weight: "4", active: true), IsoGraphEdge("C", "B", weight: "-5", active: true), IsoGraphEdge("B", "D", weight: "2", active: true)], directed: true)),
                Curriculum.step(5, badge: "NEG CYCLE", title: "Pass V catches negative cycles",
                    paragraphs: ["Run one extra pass. If ANY distance still shrinks, there is a **negative-weight cycle** (like currency arbitrage) where cost drops forever!"],
                    callout: StepCallout(label: "NOTICE", text: "Improvement on pass V proves a reachable negative cycle exists."),
                    lines: [7],
                    cards: [Curriculum.kvCard("Extra pass", rows: [MetricRow(label: "Any edge relaxes?", values: ["Negative cycle!"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.52, badge: "0"), IsoGraphNode("B", x: 0.54, y: 0.24, badge: "-∞", state: .warning), IsoGraphNode("C", x: 0.54, y: 0.78, badge: "-∞", state: .warning)], edges: [IsoGraphEdge("A", "B", weight: "1"), IsoGraphEdge("B", "C", weight: "1", active: true), IsoGraphEdge("C", "B", weight: "-5", active: true)], directed: true)),
                Curriculum.step(6, badge: "DONE", title: "O(V · E) — slower, but handles negatives",
                    paragraphs: ["Use Dijkstra when weights ≥ 0; switch to Bellman–Ford whenever negative edges or arbitrage detection enter the picture."],
                    lines: [3, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(V · E)"], highlighted: true), MetricRow(label: "Negative edges", values: ["Supported ✓"])])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.52, badge: "0", state: .done), IsoGraphNode("B", x: 0.54, y: 0.24, badge: "-1", state: .done), IsoGraphNode("C", x: 0.54, y: 0.78, badge: "4", state: .done), IsoGraphNode("D", x: 0.84, y: 0.52, badge: "1", state: .done)], edges: [IsoGraphEdge("A", "C", weight: "4", active: true), IsoGraphEdge("C", "B", weight: "-5", active: true), IsoGraphEdge("B", "D", weight: "2", active: true)], directed: true))
            ]
        )
    }

    private static var floydWarshallLesson: Lesson {
        let code = [
            "for k from 0 to V - 1:",
            "    for i from 0 to V - 1:",
            "        for j from 0 to V - 1:",
            "            d[i][j] ← min(d[i][j], d[i][k] + d[k][j])"
        ]
        return Curriculum.makeLesson(
            id: "floyd-warshall", chapterId: "08", index: 10, total: 13,
            title: "Floyd–Warshall", subtitle: "Every pair at once", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Every pair at once",
                    paragraphs: ["Need the shortest distance between **every pair** `(i, j)`? Floyd–Warshall fills a `V × V` distance matrix in just 4 lines of code!"],
                    lines: [1],
                    cards: [Curriculum.kvCard("Initial matrix", rows: [MetricRow(label: "Direct edges only", values: ["k = none"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["A", "B", "C"], colLabels: ["A", "B", "C"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 0, col: 1, label: "3"), IsoGridCell(row: 0, col: 2, label: "9"), IsoGridCell(row: 1, col: 1, label: "0", state: .done), IsoGridCell(row: 1, col: 2, label: "2"), IsoGridCell(row: 2, col: 2, label: "0", state: .done)], highlightRow: nil)),
                Curriculum.step(2, badge: "VIA K", title: "Allow node B as a layover",
                    paragraphs: ["Ask every pair `(i, j)`: *is flying `i → B → j` cheaper than our current route?* For `(A, C)`: `3 + 2 = 5 < 9`!"],
                    lines: [1, 2, 3, 4],
                    cards: [Curriculum.kvCard("Via k = B", rows: [MetricRow(label: "A → B → C", values: ["3 + 2 = 5 < 9"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["A", "B", "C"], colLabels: ["A", "B", "C"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 0, col: 1, label: "3", state: .done), IsoGridCell(row: 0, col: 2, label: "5", state: .active, height: 1.15), IsoGridCell(row: 1, col: 1, label: "0", state: .done), IsoGridCell(row: 1, col: 2, label: "2", state: .done), IsoGridCell(row: 2, col: 2, label: "0", state: .done)], highlightRow: 0)),
                Curriculum.step(3, badge: "ORDER", title: "k MUST be the outermost loop",
                    paragraphs: ["Putting `k` outside guarantees that by round `k`, `d[i][k]` and `d[k][j]` already allow all layovers `0..k-1`."],
                    callout: StepCallout(label: "NOTICE", text: "Swapping k inside i and j is the #1 bug in Floyd–Warshall."),
                    lines: [1],
                    cards: [Curriculum.kvCard("Loop order", rows: [MetricRow(label: "Outer → Inner", values: ["k → i → j"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.16, y: 0.52, state: .done), IsoGraphNode("B", x: 0.50, y: 0.25, badge: "k", state: .active), IsoGraphNode("C", x: 0.84, y: 0.52, state: .done)], edges: [IsoGraphEdge("A", "B", weight: "3", active: true), IsoGraphEdge("B", "C", weight: "2", active: true), IsoGraphEdge("A", "C", weight: "9", dimmed: true)], directed: true)),
                Curriculum.step(4, badge: "ALL K", title: "Unlock every node as a possible stop",
                    paragraphs: ["After trying `k = 0, 1, ..., V - 1`, every cell `d[i][j]` holds the exact shortest distance across all possible intermediate stops."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Matrix complete", rows: [MetricRow(label: "All pairs solved", values: ["V × V"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["A", "B", "C"], colLabels: ["A", "B", "C"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .done), IsoGridCell(row: 0, col: 1, label: "3", state: .done), IsoGridCell(row: 0, col: 2, label: "5", state: .done), IsoGridCell(row: 1, col: 1, label: "0", state: .done), IsoGridCell(row: 1, col: 2, label: "2", state: .done), IsoGridCell(row: 2, col: 2, label: "0", state: .done)], highlightRow: nil)),
                Curriculum.step(5, badge: "NEG CYCLE", title: "Diagonal < 0 spots negative cycles",
                    paragraphs: ["If any node’s distance to itself `d[i][i]` drops below `0`, it sits on a negative cycle."],
                    lines: [4],
                    cards: [Curriculum.kvCard("Check", rows: [MetricRow(label: "d[i][i] < 0", values: ["Negative cycle"], highlighted: true)])],
                    scene: .gridBoard(rows: 3, cols: 3, rowLabels: ["A", "B", "C"], colLabels: ["A", "B", "C"], cells: [IsoGridCell(row: 0, col: 0, label: "0", state: .active), IsoGridCell(row: 1, col: 1, label: "0", state: .active), IsoGridCell(row: 2, col: 2, label: "0", state: .active)], highlightRow: nil)),
                Curriculum.step(6, badge: "DONE", title: "O(V³) time — ideal for dense small graphs",
                    paragraphs: ["For up to ~400 nodes, Floyd–Warshall’s tiny cache-friendly triple loop is unbeatable for simplicity."],
                    lines: [1, 2, 3, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O(V³)"], highlighted: true), MetricRow(label: "Space", values: ["O(V²)"])])],
                    scene: .bigOStacks(n: 4, counts: [1, 2, 4, 64], highlightedIndex: 3))
            ]
        )
    }

    private static var unionFindLesson: Lesson {
        let code = [
            "find(x):",
            "    if parent[x] ≠ x:",
            "        parent[x] ← find(parent[x])  // path compression",
            "    return parent[x]",
            "union(a, b):",
            "    attach smaller root under larger root"
        ]
        return Curriculum.makeLesson(
            id: "union-find", chapterId: "08", index: 11, total: 13,
            title: "Union-Find", subtitle: "Are these two connected?", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Are these two connected?",
                    paragraphs: ["**Union-Find (Disjoint Set Union)** tracks dynamic groups as edges arrive: merge two groups (`union`) or ask if two items share a group (`find`) in practically **O(1)**!"],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Groups", rows: [MetricRow(label: "Initially", values: ["{0}, {1}, {2}, {3}"], highlighted: true)])],
                    scene: .arrayTrack(cells: Curriculum.cells(["0", "1", "2", "3"]), pointers: [], windowStart: nil, windowEnd: nil, target: nil, caption: "Every node starts as its own root")),
                Curriculum.step(2, badge: "UNION", title: "Merge sets by linking roots",
                    paragraphs: ["`union(0, 1)` and `union(2, 3)` make `0` the representative of `{0,1}` and `2` the representative of `{2,3}`."],
                    lines: [5, 6],
                    cards: [Curriculum.kvCard("Groups", rows: [MetricRow(label: "Sets", values: ["{0, 1}", "{2, 3}"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("0", level: 0, slot: 0.28, badge: "root", state: .active), IsoTreeNode("1", level: 1, slot: 0.28), IsoTreeNode("2", level: 0, slot: 0.72, badge: "root", state: .active), IsoTreeNode("3", level: 1, slot: 0.72)], edges: [IsoTreeEdge("0", "1", active: true), IsoTreeEdge("2", "3", active: true)], callout: "Two disjoint trees")),
                Curriculum.step(3, badge: "UNION BY SIZE", title: "Hang the smaller tree under the larger",
                    paragraphs: ["`union(1, 3)` finds roots `0` and `2`, then hangs the smaller tree under the larger — keeping tree height `≤ log n`."],
                    lines: [6],
                    cards: [Curriculum.kvCard("Merged", rows: [MetricRow(label: "find(1) == find(3)", values: ["0 == 0 ✓"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("0", level: 0, slot: 0.5, badge: "root", state: .active), IsoTreeNode("1", level: 1, slot: 0.28), IsoTreeNode("2", level: 1, slot: 0.72, state: .done), IsoTreeNode("3", level: 2, slot: 0.72)], edges: [IsoTreeEdge("0", "1"), IsoTreeEdge("0", "2", active: true), IsoTreeEdge("2", "3")], callout: "One unified component")),
                Curriculum.step(4, badge: "COMPRESS", title: "Path compression flattens the tree",
                    paragraphs: ["Next time `find(3)` walks `3 → 2 → 0`, it re-wires `3` directly to `0`! Future lookups take **1 hop**."],
                    callout: StepCallout(label: "NOTICE", text: "Union by size + path compression yields O(α(n)) ≈ O(1) amortized!"),
                    lines: [2, 3, 4],
                    cards: [Curriculum.kvCard("Flattened", rows: [MetricRow(label: "parent[3]", values: ["2 → 0"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("0", level: 0, slot: 0.5, badge: "root", state: .active), IsoTreeNode("1", level: 1, slot: 0.22, state: .done), IsoTreeNode("2", level: 1, slot: 0.50, state: .done), IsoTreeNode("3", level: 1, slot: 0.78, badge: "FLAT!", state: .active)], edges: [IsoTreeEdge("0", "1"), IsoTreeEdge("0", "2"), IsoTreeEdge("0", "3", active: true)], callout: "Flat star tree — 1 hop to root")),
                Curriculum.step(5, badge: "KRUSKAL", title: "Cycle detection in O(1)",
                    paragraphs: ["Adding edge `(u, v)` creates a cycle if and only if `find(u) == find(v)` — the exact check Kruskal’s MST algorithm needs!"],
                    lines: [1, 5],
                    cards: [Curriculum.kvCard("Cycle test", rows: [MetricRow(label: "Same root?", values: ["Cycle!"], highlighted: true)])],
                    scene: .treeHierarchy(nodes: [IsoTreeNode("0", level: 0, slot: 0.5, state: .done), IsoTreeNode("1", level: 1, slot: 0.22, state: .done), IsoTreeNode("2", level: 1, slot: 0.50, state: .done), IsoTreeNode("3", level: 1, slot: 0.78, state: .done)], edges: [IsoTreeEdge("0", "1", active: true), IsoTreeEdge("0", "2", active: true), IsoTreeEdge("0", "3", active: true)], callout: "Instant connectivity checks")),
                Curriculum.step(6, badge: "DONE", title: "Nearly constant time per operation",
                    paragraphs: ["Inverse Ackermann `α(n)` is `≤ 4` for every input smaller than the number of atoms in the universe."],
                    lines: [3, 6],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "find / union", values: ["O(α(n)) ≈ O(1)"], highlighted: true)])],
                    scene: .bigOStacks(n: 8, counts: [1, 3, 8, 64], highlightedIndex: 0))
            ]
        )
    }

    private static var mstLesson: Lesson {
        let code = [
            "kruskal(V, edges):",
            "    sort edges by weight ascending",
            "    for each (u, v, w) in edges:",
            "        if find(u) ≠ find(v):",
            "            union(u, v); take edge (u, v)"
        ]
        return Curriculum.makeLesson(
            id: "minimum-spanning-trees", chapterId: "08", index: 12, total: 13,
            title: "Minimum Spanning Trees", subtitle: "Connect everything, cheaply", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Connect everything, cheaply",
                    paragraphs: ["Connect all `V` cities with the **smallest total cable cost** and zero redundant loops. Any spanning tree uses exactly `V − 1` edges."],
                    lines: [1, 2],
                    cards: [Curriculum.kvCard("Kruskal", rows: [MetricRow(label: "Edges needed", values: ["3 (V - 1)"]), MetricRow(label: "Total cost", values: ["0"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30), IsoGraphNode("B", x: 0.80, y: 0.26), IsoGraphNode("C", x: 0.22, y: 0.76), IsoGraphNode("D", x: 0.80, y: 0.74)], edges: [IsoGraphEdge("A", "C", weight: "1"), IsoGraphEdge("C", "D", weight: "2"), IsoGraphEdge("A", "D", weight: "3"), IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("B", "D", weight: "5")], directed: false)),
                Curriculum.step(2, badge: "PICK", title: "Take the cheapest edges first",
                    paragraphs: ["Sorted edges start with `A–C (1)` and `C–D (2)`. Neither closes a loop, so take both!"],
                    lines: [3, 4, 5],
                    cards: [Curriculum.kvCard("MST so far", rows: [MetricRow(label: "Taken", values: ["A–C (1), C–D (2)"]), MetricRow(label: "Cost", values: ["3"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .active), IsoGraphNode("B", x: 0.80, y: 0.26), IsoGraphNode("C", x: 0.22, y: 0.76, state: .active), IsoGraphNode("D", x: 0.80, y: 0.74, state: .active)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "D", weight: "3"), IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("B", "D", weight: "5")], directed: false)),
                Curriculum.step(3, badge: "SKIP", title: "Skip A–D (3) — creates a cycle!",
                    paragraphs: ["Next cheapest is `A–D (3)`, but `A` and `D` are already connected via `C` (`find(A) == find(D)`). Skip it!"],
                    lines: [4],
                    cards: [Curriculum.kvCard("Cycle check", rows: [MetricRow(label: "A–D (3)", values: ["Skipped (loop)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26), IsoGraphNode("C", x: 0.22, y: 0.76, state: .done), IsoGraphNode("D", x: 0.80, y: 0.74, state: .done)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "D", weight: "3", dimmed: true), IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("B", "D", weight: "5")], directed: false)),
                Curriculum.step(4, badge: "PICK", title: "Take A–B (4) — everyone connected!",
                    paragraphs: ["`A–B (4)` connects `B` to the tree! We now have `3 = V − 1` edges, so we stop early without even checking `B–D (5)`."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("MST complete", rows: [MetricRow(label: "Edges", values: ["3 / 3"]), MetricRow(label: "Total cost", values: ["1 + 2 + 4 = 7"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26, state: .active), IsoGraphNode("C", x: 0.22, y: 0.76, state: .done), IsoGraphNode("D", x: 0.80, y: 0.74, state: .done)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "B", weight: "4", active: true), IsoGraphEdge("A", "D", weight: "3", dimmed: true), IsoGraphEdge("B", "D", weight: "5", dimmed: true)], directed: false)),
                Curriculum.step(5, badge: "DONE", title: "O(E log E) via sort + Union-Find",
                    paragraphs: ["Sorting edges dominates the runtime; Union-Find makes every cycle check nearly O(1)."],
                    lines: [2, 4],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Kruskal time", values: ["O(E log E)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26, state: .done), IsoGraphNode("C", x: 0.22, y: 0.76, state: .done), IsoGraphNode("D", x: 0.80, y: 0.74, state: .done)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "B", weight: "4", active: true)], directed: false))
            ]
        )
    }

    private static var primsLesson: Lesson {
        let code = [
            "prim(start):",
            "    tree ← {start}",
            "    pq ← edges leaving start",
            "    while tree.size < V:",
            "        (u, v, w) ← pq.pop_min()",
            "        if v not in tree:",
            "            add v and edge (u, v); push v's edges"
        ]
        return Curriculum.makeLesson(
            id: "prims-algorithm", chapterId: "08", index: 13, total: 13,
            title: "Prim’s Algorithm", subtitle: "Grow one tree", pseudocode: code,
            steps: [
                Curriculum.step(1, badge: "CONCEPT", title: "Grow one tree",
                    paragraphs: ["While Kruskal merges scattered islands globally, **Prim’s algorithm** grows a single connected tree outward from `A` by always grabbing the cheapest edge crossing the frontier."],
                    lines: [1, 2, 3],
                    cards: [Curriculum.kvCard("Frontier", rows: [MetricRow(label: "In tree", values: ["{A}"]), MetricRow(label: "Cheapest edge", values: ["A–C (1)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .active), IsoGraphNode("B", x: 0.80, y: 0.26), IsoGraphNode("C", x: 0.22, y: 0.76), IsoGraphNode("D", x: 0.80, y: 0.74)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2"), IsoGraphEdge("A", "D", weight: "3"), IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("B", "D", weight: "5")], directed: false)),
                Curriculum.step(2, badge: "GROW", title: "Absorb C via edge (1)",
                    paragraphs: ["Pop `A–C (1)` and absorb `C`. `C`’s outgoing edge `C–D (2)` joins the priority queue."],
                    lines: [4, 5, 6, 7],
                    cards: [Curriculum.kvCard("Frontier", rows: [MetricRow(label: "In tree", values: ["{A, C}"]), MetricRow(label: "Best crossing", values: ["C–D (2)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26), IsoGraphNode("C", x: 0.22, y: 0.76, state: .active), IsoGraphNode("D", x: 0.80, y: 0.74)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "D", weight: "3"), IsoGraphEdge("A", "B", weight: "4"), IsoGraphEdge("B", "D", weight: "5")], directed: false)),
                Curriculum.step(3, badge: "GROW", title: "Absorb D via edge (2)",
                    paragraphs: ["Pop `C–D (2)` and absorb `D`. Edge `A–D (3)` now connects two nodes already inside the tree, so it will be ignored."],
                    lines: [5, 6, 7],
                    cards: [Curriculum.kvCard("Frontier", rows: [MetricRow(label: "In tree", values: ["{A, C, D}"]), MetricRow(label: "Best crossing", values: ["A–B (4)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26), IsoGraphNode("C", x: 0.22, y: 0.76, state: .done), IsoGraphNode("D", x: 0.80, y: 0.74, state: .active)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "D", weight: "3", dimmed: true), IsoGraphEdge("A", "B", weight: "4", active: true), IsoGraphEdge("B", "D", weight: "5")], directed: false)),
                Curriculum.step(4, badge: "GROW", title: "Absorb B via edge (4)",
                    paragraphs: ["Between `A–B (4)` and `D–B (5)`, Prim pops `A–B (4)` and completes the MST with total cost `1 + 2 + 4 = 7`!"],
                    lines: [6, 7],
                    cards: [Curriculum.kvCard("Complete", rows: [MetricRow(label: "Total cost", values: ["7"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26, state: .active), IsoGraphNode("C", x: 0.22, y: 0.76, state: .done), IsoGraphNode("D", x: 0.80, y: 0.74, state: .done)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "B", weight: "4", active: true)], directed: false)),
                Curriculum.step(5, badge: "COMPARE", title: "Prim vs Dijkstra",
                    paragraphs: ["Look closely at the code: Prim is almost identical to Dijkstra! Dijkstra compares **distance from start**, while Prim compares **single edge weight**."],
                    callout: StepCallout(label: "NOTICE", text: "One line separates Dijkstra (dist[u] + w) from Prim (just w)!"),
                    lines: [5],
                    cards: [Curriculum.kvCard("One-line diff", rows: [MetricRow(label: "Dijkstra", values: ["dist[u] + w"]), MetricRow(label: "Prim", values: ["w"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26, state: .done), IsoGraphNode("C", x: 0.22, y: 0.76, state: .done), IsoGraphNode("D", x: 0.80, y: 0.74, state: .done)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "B", weight: "4", active: true)], directed: false)),
                Curriculum.step(6, badge: "DONE", title: "O((V + E) log V) with a binary heap",
                    paragraphs: ["Prim shines on dense graphs (where sorting all E edges in Kruskal is heavier), while Kruskal is simpler on sparse edge lists."],
                    lines: [4, 5],
                    cards: [Curriculum.kvCard("Complexity", rows: [MetricRow(label: "Time", values: ["O((V + E) log V)"], highlighted: true)])],
                    scene: .graphNetwork(nodes: [IsoGraphNode("A", x: 0.18, y: 0.30, state: .done), IsoGraphNode("B", x: 0.80, y: 0.26, state: .done), IsoGraphNode("C", x: 0.22, y: 0.76, state: .done), IsoGraphNode("D", x: 0.80, y: 0.74, state: .done)], edges: [IsoGraphEdge("A", "C", weight: "1", active: true), IsoGraphEdge("C", "D", weight: "2", active: true), IsoGraphEdge("A", "B", weight: "4", active: true)], directed: false))
            ]
        )
    }
}
