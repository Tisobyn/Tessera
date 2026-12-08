import SwiftUI

struct IsometricSceneView: View {
    let scene: IsometricSceneSpec
    let theme: TesseraTheme

    var body: some View {
        Canvas { context, size in
            // 1. Subtle 30° isometric diamond grid
            IsoRenderer.drawIsometricGrid(context: &context, size: size, theme: theme)

            // 2. Render active scene archetype
            switch scene {
            case let .bigOStacks(n, counts, highlightedIndex):
                renderBigOStacks(
                    context: &context, size: size,
                    n: n, counts: counts, highlightedIndex: highlightedIndex
                )
            case let .arrayTrack(cells, pointers, windowStart, windowEnd, target, caption):
                renderArrayTrack(
                    context: &context, size: size,
                    cells: cells, pointers: pointers,
                    windowStart: windowStart, windowEnd: windowEnd,
                    target: target, caption: caption
                )
            case let .graphNetwork(nodes, edges, directed):
                renderGraphNetwork(
                    context: &context, size: size,
                    nodes: nodes, edges: edges, directed: directed
                )
            case let .gridBoard(rows, cols, rowLabels, colLabels, cells, highlightRow):
                renderGridBoard(
                    context: &context, size: size,
                    rows: rows, cols: cols,
                    rowLabels: rowLabels, colLabels: colLabels,
                    cells: cells, highlightRow: highlightRow
                )
            case let .treeHierarchy(nodes, edges, callout):
                renderTreeHierarchy(
                    context: &context, size: size,
                    nodes: nodes, edges: edges, callout: callout
                )
            case let .linkedChain(nodes, links, pointers, doubly):
                renderLinkedChain(
                    context: &context, size: size,
                    nodes: nodes, links: links, pointers: pointers, doubly: doubly
                )
            case let .stackQueue(mode, items, floatingItem, topLabel, bottomLabel):
                renderStackQueue(
                    context: &context, size: size,
                    mode: mode, items: items,
                    floatingItem: floatingItem,
                    topLabel: topLabel, bottomLabel: bottomLabel
                )
            case let .hashBuckets(keys, buckets, functionLabel):
                renderHashBuckets(
                    context: &context, size: size,
                    keys: keys, buckets: buckets, functionLabel: functionLabel
                )
            case let .intervalTimeline(intervals, maxTick, sweepX):
                renderIntervalTimeline(
                    context: &context, size: size,
                    intervals: intervals, maxTick: maxTick, sweepX: sweepX
                )
            case let .bitSwitches(rows, opLabel, resultLabel):
                renderBitSwitches(
                    context: &context, size: size,
                    rows: rows, opLabel: opLabel, resultLabel: resultLabel
                )
            }
        }
        .background(theme.canvasBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(theme.subtleBorder, lineWidth: 1)
        )
    }

    // MARK: - 1. Big-O Stepped Isometric Stacks (Signature Lesson 1!)

    private func renderBigOStacks(
        context: inout GraphicsContext,
        size: CGSize,
        n: Int,
        counts: [Int],
        highlightedIndex: Int?
    ) {
        let baseScale = min(size.width / 15.0, size.height / 14.5)
        let proj = IsoProjector(
            origin: CGPoint(x: size.width * 0.44, y: size.height * 0.56),
            scale: max(20, min(baseScale, 33))
        )

        let labels = ["O(1)", "O(log n)", "O(n)", "O(n²)"]
        let platformHeights: [CGFloat] = [0.65, 1.32, 1.98, 2.65]
        let platformWidths: [CGFloat] = [1.45, 1.85, 2.05, 2.45]
        let platformDepths: [CGFloat] = [1.45, 1.45, 1.45, 1.85]

        // Draw back-to-front (O(n²) -> O(n) -> O(log n) -> O(1)) so closer stairs occlude cleanly
        let order = [3, 2, 1, 0]
        var callouts: [(anchor: CGPoint, pill: CGPoint, text: String, accent: Bool)] = []

        for idx in order {
            let count = idx < counts.count ? counts[idx] : 1
            let isDimmed = highlightedIndex != nil && highlightedIndex != idx
            let isHighlighted = highlightedIndex == idx

            // Arrange diagonally from back-right to front-left with clear label visibility
            let yPos: CGFloat = CGFloat(3 - idx) * 2.55 - 3.9
            let xPos: CGFloat = CGFloat(idx) * 0.55 - 1.25
            let pw = platformWidths[idx]
            let pd = platformDepths[idx]
            let ph = platformHeights[idx]

            let opacity = isDimmed ? 0.30 : 1.0
            let topColor: Color = isHighlighted ? theme.isoTopAccent : theme.isoTopLight
            let leftColor: Color = theme.isoLeftDark
            let fluteColor: Color = isDimmed ? theme.isoFluteMuted : (isHighlighted ? theme.isoFluteAccent : theme.isoFluteLight)

            // Base staircase platform
            IsoRenderer.drawIsoBox(
                context: &context,
                proj: proj,
                x: xPos, y: yPos, z: 0,
                dx: pw, dy: pd, dz: ph,
                topColor: topColor,
                leftColor: leftColor,
                rightBaseColor: isDimmed ? theme.isoRightMuted : (isHighlighted ? theme.isoRightAccent : theme.isoRightBase),
                fluteColor: fluteColor,
                strokeColor: theme.isoStroke,
                glintColor: isDimmed ? nil : theme.isoTopGlint,
                opacity: opacity,
                dashedTopInset: true,
                leftFaceLabel: labels[idx],
                leftLabelColor: .white
            )

            // Draw work unit cubes sitting on top of the platform
            let cubeCols = idx == 3 ? min(4, max(2, Int(ceil(sqrt(Double(min(count, 16))))))) : min(4, max(1, count))
            let cubeRows = idx == 3 ? min(4, max(2, Int(ceil(Double(min(count, 16)) / Double(cubeCols))))) : max(1, Int(ceil(Double(min(count, 8)) / Double(cubeCols))))
            let maxPerLayer = max(1, cubeCols * cubeRows)
            let layers = max(1, Int(ceil(Double(count) / Double(maxPerLayer))))
            let visibleLayers = min(layers, 4)

            let pad: CGFloat = 0.22
            let cellW = (pw - pad * 2) / CGFloat(cubeCols)
            let cellD = (pd - pad * 2) / CGFloat(cubeRows)
            let gap: CGFloat = 0.08
            let cw = max(0.28, cellW - gap)
            let cd = max(0.28, cellD - gap)
            let ch: CGFloat = layers > 4 ? 0.52 : 0.44

            var drawn = 0
            for layer in 0..<visibleLayers {
                for r in 0..<cubeRows {
                    for c in 0..<cubeCols {
                        if drawn >= count { break }
                        let cx = xPos + pad + CGFloat(c) * cellW
                        let cy = yPos + pad + CGFloat(r) * cellD
                        let cz = ph + CGFloat(layer) * (ch + 0.04)

                        let cubeState: IsoBlockState = isDimmed ? .dimmed : (isHighlighted ? .active : .normal)
                        IsoRenderer.drawStyledBlock(
                            context: &context,
                            proj: proj,
                            x: cx, y: cy, z: cz,
                            dx: cw, dy: cd, dz: ch,
                            state: cubeState,
                            theme: theme
                        )
                        drawn += 1
                    }
                }
            }

            // Callout pill on the right side of each platform
            let anchorPt = proj.project(x: xPos + pw, y: yPos + pd * 0.5, z: ph * 0.72)
            let pillPt = CGPoint(x: anchorPt.x + 68, y: anchorPt.y + 4)
            let stepText = count == 1 ? "1 step" : "\(count) steps"
            if !isDimmed {
                callouts.append((anchorPt, pillPt, stepText, isHighlighted))
            }

            // Top coral "n = X" badge floating over O(n²) platform
            if idx == 3 {
                let topAnchor = proj.project(x: xPos + pw * 0.5, y: yPos + pd * 0.5, z: ph + CGFloat(visibleLayers) * (ch + 0.04) + 0.1)
                let topPill = CGPoint(x: topAnchor.x - 56, y: topAnchor.y - 46)
                callouts.append((topAnchor, topPill, "n = \(n)", true))
            }
        }

        for c in callouts {
            IsoRenderer.drawCallout(
                context: &context,
                anchor: c.anchor,
                pillCenter: c.pill,
                text: c.text,
                theme: theme,
                accent: c.accent
            )
        }
    }

    // MARK: - 2. Isometric Array Track (Binary Search, Arrays, Sorting, Sliding Window, etc.)

    private func renderArrayTrack(
        context: inout GraphicsContext,
        size: CGSize,
        cells: [IsoArrayCell],
        pointers: [IsoPointer],
        windowStart: Int?,
        windowEnd: Int?,
        target: String?,
        caption: String?
    ) {
        let count = max(1, cells.count)
        let unitW: CGFloat = 1.05
        let totalLen = CGFloat(count) * unitW + 0.8
        let fitScale = min(size.width / (totalLen * 1.18 + 3.0), size.height / (totalLen * 0.95 + 4.5))
        let scale = max(18, min(fitScale, 34))

        let proj = IsoProjector(
            origin: CGPoint(x: size.width * 0.50, y: size.height * 0.54),
            scale: scale
        )

        let startX = -totalLen / 2
        let trackY: CGFloat = -0.95
        let trackD: CGFloat = 2.05
        let railH: CGFloat = 0.58

        // Base extruded rail platform
        IsoRenderer.drawIsoBox(
            context: &context,
            proj: proj,
            x: startX, y: trackY, z: 0,
            dx: totalLen, dy: trackD, dz: railH,
            topColor: theme.isoTopLight,
            leftColor: theme.isoLeftDark,
            rightBaseColor: theme.isoRightBase,
            fluteColor: theme.isoFluteAccent,
            strokeColor: theme.isoStroke,
            glintColor: theme.isoTopGlint
        )

        // Highlighted window strip on top of the rail
        if let ws = windowStart, let we = windowEnd, ws <= we, ws >= 0, we < count {
            let wx0 = startX + 0.4 + CGFloat(ws) * unitW
            let wx1 = startX + 0.4 + CGFloat(we + 1) * unitW - 0.1
            let wy0 = trackY + 1.38
            let wy1 = trackY + 1.78
            let p0 = proj.project(x: wx0, y: wy0, z: railH + 0.01)
            let p1 = proj.project(x: wx1, y: wy0, z: railH + 0.01)
            let p2 = proj.project(x: wx1, y: wy1, z: railH + 0.01)
            let p3 = proj.project(x: wx0, y: wy1, z: railH + 0.01)
            var strip = Path()
            strip.move(to: p0); strip.addLine(to: p1); strip.addLine(to: p2); strip.addLine(to: p3); strip.closeSubpath()
            context.fill(strip, with: .color(theme.accent.opacity(0.62)))
        }

        // Index numerals along front dark bevel of the rail
        for (i, cell) in cells.enumerated() {
            let cx = startX + 0.4 + (CGFloat(i) + 0.45) * unitW
            let idxPt = proj.project(x: cx, y: trackY + trackD, z: railH * 0.45)
            let idxText = Text(cell.indexLabel ?? "\(i)")
                .font(.system(size: max(9, scale * 0.34), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.7))
            context.draw(idxText, at: idxPt, anchor: .center)
        }

        // Optional floating TARGET pad & hovering cube on the far left (signature Binary Search visual!)
        if let target {
            let padX = startX - 2.35
            let padY = trackY + 0.2
            IsoRenderer.drawIsoBox(
                context: &context,
                proj: proj,
                x: padX, y: padY, z: 0,
                dx: 1.55, dy: 1.55, dz: 0.35,
                topColor: theme.isoTopLight,
                leftColor: theme.isoLeftDark,
                rightBaseColor: theme.isoRightBase,
                fluteColor: theme.isoFluteAccent,
                strokeColor: theme.isoStroke,
                glintColor: theme.isoTopGlint,
                leftFaceLabel: "TARGET",
                leftLabelColor: .white
            )
            IsoRenderer.drawShadow(context: &context, proj: proj, x: padX + 0.25, y: padY + 0.25, dx: 1.0, dy: 1.0)
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: proj,
                x: padX + 0.28, y: padY + 0.28, z: 1.85,
                dx: 0.96, dy: 0.96, dz: 0.96,
                state: .normal,
                theme: theme,
                leftLabel: target
            )
        }

        // Array cell blocks sitting on the rail (back to front: left to right)
        for (i, cell) in cells.enumerated() {
            let bx = startX + 0.4 + CGFloat(i) * unitW
            let by = trackY + 0.28
            let bw: CGFloat = 0.88
            let bd: CGFloat = 0.95
            let bh: CGFloat = max(0.35, CGFloat(cell.heightScale) * 0.92)
            let liftZ: CGFloat = cell.state == .active ? 0.14 : 0.0

            if cell.state != .empty {
                IsoRenderer.drawStyledBlock(
                    context: &context,
                    proj: proj,
                    x: bx, y: by, z: railH + liftZ,
                    dx: bw, dy: bd, dz: bh,
                    state: cell.state,
                    theme: theme,
                    leftLabel: cell.value
                )
            } else {
                // Recessed empty slot outline on top of rail
                let p0 = proj.project(x: bx, y: by, z: railH + 0.01)
                let p1 = proj.project(x: bx + bw, y: by, z: railH + 0.01)
                let p2 = proj.project(x: bx + bw, y: by + bd, z: railH + 0.01)
                let p3 = proj.project(x: bx, y: by + bd, z: railH + 0.01)
                var slot = Path()
                slot.move(to: p0); slot.addLine(to: p1); slot.addLine(to: p2); slot.addLine(to: p3); slot.closeSubpath()
                context.stroke(slot, with: .color(theme.accent.opacity(0.45)), style: StrokeStyle(lineWidth: 1.1, dash: [3, 2.5]))
            }
        }

        // Pointer callouts (low, mid, high, L, R, etc.)
        for (idxPos, ptr) in pointers.enumerated() {
            let clamped = max(0, min(ptr.index, count - 1))
            let px = startX + 0.4 + (CGFloat(clamped) + 0.44) * unitW
            if ptr.above {
                let hScale = CGFloat(cells[clamped].heightScale)
                let anchor = proj.project(x: px, y: trackY + 0.65, z: railH + hScale * 0.92 + 0.2)
                let pill = CGPoint(x: anchor.x + CGFloat(idxPos % 2 == 0 ? -10 : 14), y: anchor.y - 44 - CGFloat(idxPos) * 8)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent)
            } else {
                let anchor = proj.project(x: px, y: trackY + trackD, z: railH)
                let pill = CGPoint(x: anchor.x - 16 + CGFloat(idxPos * 14), y: anchor.y + 42 + CGFloat(idxPos % 2) * 26)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent)
            }
        }

        // Optional bottom floating caption pill
        if let caption {
            let label = Text(caption)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.textSecondary)
            context.draw(label, at: CGPoint(x: size.width / 2, y: size.height - 26), anchor: .center)
        }
    }

    // MARK: - 3. 3D Isometric Graph Network (BFS, DFS, Shortest Paths, MST, etc.)

    private func renderGraphNetwork(
        context: inout GraphicsContext,
        size: CGSize,
        nodes: [IsoGraphNode],
        edges: [IsoGraphEdge],
        directed: Bool
    ) {
        guard !nodes.isEmpty else { return }

        let padX = size.width * 0.16
        let padY = size.height * 0.22
        let usableW = max(120, size.width - padX * 2)
        let usableH = max(120, size.height - padY * 2)
        let cubeScale: CGFloat = max(22, min(size.width / 19.0, 34))

        func screenPoint(_ n: IsoGraphNode) -> CGPoint {
            CGPoint(
                x: padX + CGFloat(n.gx) * usableW,
                y: padY + CGFloat(n.gy) * usableH
            )
        }

        let lookup = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })

        // Draw edges first
        for edge in edges {
            guard let a = lookup[edge.from], let b = lookup[edge.to] else { continue }
            let pa = screenPoint(a)
            let pb = screenPoint(b)

            var line = Path()
            line.move(to: pa)
            line.addLine(to: pb)

            let edgeColor: Color
            let lineWidth: CGFloat
            if edge.active {
                edgeColor = theme.isoEdgeActive
                lineWidth = 2.4
            } else if edge.dimmed {
                edgeColor = theme.isoEdgeInactive.opacity(0.32)
                lineWidth = 1.2
            } else {
                edgeColor = theme.isDark ? Color.white.opacity(0.75) : Color.black.opacity(0.5)
                lineWidth = 1.5
            }
            context.stroke(line, with: .color(edgeColor), lineWidth: lineWidth)

            // Directed arrowhead
            if directed {
                let angle = atan2(pb.y - pa.y, pb.x - pa.x)
                let tip = CGPoint(x: pb.x - cos(angle) * 28, y: pb.y - sin(angle) * 28)
                let arrowLen: CGFloat = 9
                var arrow = Path()
                arrow.move(to: tip)
                arrow.addLine(to: CGPoint(x: tip.x - arrowLen * cos(angle - 0.42), y: tip.y - arrowLen * sin(angle - 0.42)))
                arrow.addLine(to: CGPoint(x: tip.x - arrowLen * cos(angle + 0.42), y: tip.y - arrowLen * sin(angle + 0.42)))
                arrow.closeSubpath()
                context.fill(arrow, with: .color(edgeColor))
            }

            // Edge weight pill
            if let weight = edge.weight {
                let mid = CGPoint(x: (pa.x + pb.x) / 2, y: (pa.y + pb.y) / 2)
                let w: CGFloat = max(24, CGFloat(weight.count) * 7 + 12)
                let h: CGFloat = 22
                let rect = CGRect(x: mid.x - w / 2, y: mid.y - h / 2, width: w, height: h)
                let pill = Path(roundedRect: rect, cornerRadius: 6)
                context.fill(pill, with: .color(edge.active ? theme.accent : theme.isoCalloutBg))
                context.stroke(pill, with: .color(edge.active ? theme.accentBright : theme.isoCalloutBorder), lineWidth: 1)
                let txt = Text(weight)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(edge.dimmed ? Color.white.opacity(0.45) : Color.white)
                context.draw(txt, at: mid, anchor: .center)
            }
        }

        // Draw 3D isometric node cubes sorted top-to-bottom for clean depth
        let sorted = nodes.sorted { $0.gy < $1.gy }
        for node in sorted {
            let sp = screenPoint(node)
            let localProj = IsoProjector(origin: CGPoint(x: sp.x, y: sp.y + cubeScale * 0.25), scale: cubeScale)
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: localProj,
                x: -0.58, y: -0.58, z: 0,
                dx: 1.16, dy: 1.16, dz: 0.92,
                state: node.state,
                theme: theme,
                leftLabel: node.id
            )

            // Active node dot on top face (like BFS node D in screenshot)
            if node.hasDot {
                let topCenter = localProj.project(x: 0, y: 0, z: 0.92)
                let dotRect = CGRect(x: topCenter.x - 4.5, y: topCenter.y - 4.5, width: 9, height: 9)
                context.fill(Path(ellipseIn: dotRect), with: .color(theme.accent))
                context.stroke(Path(ellipseIn: dotRect), with: .color(theme.isoStroke), lineWidth: 1.0)
            }

            // Floating distance / order badge above node
            if let badge = node.badge {
                let topCenter = localProj.project(x: 0, y: 0, z: 1.38)
                let isAccentBadge = badge != "∞" && (node.state == .active || node.state == .done)
                IsoRenderer.drawNodeBadge(
                    context: &context,
                    center: CGPoint(x: topCenter.x, y: topCenter.y - 8),
                    text: badge,
                    theme: theme,
                    accent: isAccentBadge
                )
            }
        }
    }

    // MARK: - 4. Isometric 2D Grid Board (N-Queens, Knapsack DP, Maze, Grid Paths, Matrices)

    private func renderGridBoard(
        context: inout GraphicsContext,
        size: CGSize,
        rows: Int,
        cols: Int,
        rowLabels: [String],
        colLabels: [String],
        cells: [IsoGridCell],
        highlightRow: Int?
    ) {
        let maxDim = CGFloat(max(rows, cols))
        let cellStep: CGFloat = 1.15
        let boardW = CGFloat(cols) * cellStep + 0.55
        let boardD = CGFloat(rows) * cellStep + 0.55

        let fitScale = min(size.width / ((boardW + boardD) * 1.12 + 2.5), size.height / ((boardW + boardD) * 0.72 + 3.2))
        let scale = max(16, min(fitScale, 32))

        let proj = IsoProjector(
            origin: CGPoint(x: size.width * 0.52, y: size.height * 0.45),
            scale: scale
        )

        let ox = -boardW / 2
        let oy = -boardD / 2
        let slabH: CGFloat = 0.48

        // Extruded isometric base slab
        IsoRenderer.drawIsoBox(
            context: &context,
            proj: proj,
            x: ox, y: oy, z: 0,
            dx: boardW, dy: boardD, dz: slabH,
            topColor: theme.isoTopLight,
            leftColor: theme.isoLeftDark,
            rightBaseColor: theme.isoRightBase,
            fluteColor: theme.isoFluteAccent,
            strokeColor: theme.isoStroke,
            glintColor: theme.isoTopGlint
        )

        // Column labels along front bevel
        for c in 0..<cols {
            let lbl = c < colLabels.count ? colLabels[c] : "\(c)"
            let pt = proj.project(x: ox + 0.35 + (CGFloat(c) + 0.45) * cellStep, y: oy + boardD, z: slabH * 0.45)
            let txt = Text(lbl)
                .font(.system(size: max(9, scale * 0.34), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.75))
            context.draw(txt, at: pt, anchor: .center)
        }

        // Recessed grid tile outlines on top of slab
        for r in 0..<rows {
            for c in 0..<cols {
                let cx = ox + 0.35 + CGFloat(c) * cellStep
                let cy = oy + 0.35 + CGFloat(r) * cellStep
                let pad: CGFloat = 0.08
                let p0 = proj.project(x: cx + pad, y: cy + pad, z: slabH + 0.01)
                let p1 = proj.project(x: cx + cellStep - pad * 2, y: cy + pad, z: slabH + 0.01)
                let p2 = proj.project(x: cx + cellStep - pad * 2, y: cy + cellStep - pad * 2, z: slabH + 0.01)
                let p3 = proj.project(x: cx + pad, y: cy + cellStep - pad * 2, z: slabH + 0.01)

                var tile = Path()
                tile.move(to: p0); tile.addLine(to: p1); tile.addLine(to: p2); tile.addLine(to: p3); tile.closeSubpath()

                let isRowHL = highlightRow == r
                context.fill(tile, with: .color(isRowHL ? theme.accent.opacity(0.16) : theme.accent.opacity(0.06)))
                context.stroke(tile, with: .color(theme.accent.opacity(isRowHL ? 0.55 : 0.28)), lineWidth: 1.0)
            }
        }

        // Draw raised 3D cells sorted back-to-front (r + c ascending)
        let sortedCells = cells.sorted { ($0.row + $0.col) < ($1.row + $1.col) }
        for cell in sortedCells {
            guard cell.row >= 0, cell.row < rows, cell.col >= 0, cell.col < cols else { continue }
            let cx = ox + 0.35 + CGFloat(cell.col) * cellStep + 0.06
            let cy = oy + 0.35 + CGFloat(cell.row) * cellStep + 0.06
            let side = cellStep - 0.20

            let topLbl: String? = (cell.label == "×" || cell.label == "·") ? cell.label : nil
            let leftLbl: String? = (topLbl == nil && !cell.label.isEmpty) ? cell.label : nil

            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: proj,
                x: cx, y: cy, z: slabH,
                dx: side, dy: side, dz: max(0.32, CGFloat(cell.height) * 0.72),
                state: cell.state,
                theme: theme,
                leftLabel: leftLbl,
                topLabel: topLbl
            )
        }

        // Row callout pills along the back-left edge (matching N-Queens & Knapsack screenshots!)
        for r in 0..<rows {
            guard r < rowLabels.count, !rowLabels[r].isEmpty else { continue }
            let anchor = proj.project(x: ox + 0.05, y: oy + 0.35 + (CGFloat(r) + 0.45) * cellStep, z: slabH)
            let pill = CGPoint(x: anchor.x - 66, y: anchor.y - 10 + CGFloat(r) * 3)
            IsoRenderer.drawCallout(
                context: &context,
                anchor: anchor,
                pillCenter: pill,
                text: rowLabels[r],
                theme: theme,
                accent: highlightRow == r
            )
        }
        _ = maxDim
    }

    // MARK: - 5. 3D Isometric Tree / Heap / Recursion Hierarchy

    private func renderTreeHierarchy(
        context: inout GraphicsContext,
        size: CGSize,
        nodes: [IsoTreeNode],
        edges: [IsoTreeEdge],
        callout: String?
    ) {
        guard !nodes.isEmpty else { return }
        let maxLevel = max(1, nodes.map(\.level).max() ?? 1)
        let padX = size.width * 0.12
        let topY = size.height * 0.20
        let botY = size.height * 0.78
        let levelStep = (botY - topY) / CGFloat(maxLevel)
        let cubeScale: CGFloat = max(18, min(size.width / 22.0, 29))

        func pt(_ node: IsoTreeNode) -> CGPoint {
            CGPoint(
                x: padX + CGFloat(node.slot) * (size.width - padX * 2),
                y: topY + CGFloat(node.level) * levelStep
            )
        }

        let byId = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })

        // Edges
        for edge in edges {
            guard let a = byId[edge.from], let b = byId[edge.to] else { continue }
            let pa = pt(a)
            let pb = pt(b)
            var p = Path()
            p.move(to: pa)
            p.addLine(to: pb)
            context.stroke(
                p,
                with: .color(edge.active ? theme.isoEdgeActive : (theme.isDark ? Color.white.opacity(0.45) : Color.black.opacity(0.35))),
                lineWidth: edge.active ? 2.4 : 1.4
            )
            if let lbl = edge.label {
                let mid = CGPoint(x: (pa.x + pb.x) / 2, y: (pa.y + pb.y) / 2 - 4)
                IsoRenderer.drawNodeBadge(context: &context, center: mid, text: lbl, theme: theme, accent: edge.active)
            }
        }

        // Isometric tree nodes
        for node in nodes.sorted(by: { $0.level < $1.level }) {
            let sp = pt(node)
            let localProj = IsoProjector(origin: CGPoint(x: sp.x, y: sp.y + cubeScale * 0.22), scale: cubeScale)
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: localProj,
                x: -0.56, y: -0.56, z: 0,
                dx: 1.12, dy: 1.12, dz: 0.88,
                state: node.state,
                theme: theme,
                leftLabel: node.label
            )

            if let badge = node.badge {
                let bp = localProj.project(x: 0, y: 0, z: 1.32)
                IsoRenderer.drawNodeBadge(context: &context, center: CGPoint(x: bp.x, y: bp.y - 6), text: badge, theme: theme, accent: node.state == .active)
            }
        }

        if let callout {
            let txt = Text(callout)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.textSecondary)
            context.draw(txt, at: CGPoint(x: size.width / 2, y: size.height - 26), anchor: .center)
        }
    }

    // MARK: - 6. 3D Isometric Linked List Chain

    private func renderLinkedChain(
        context: inout GraphicsContext,
        size: CGSize,
        nodes: [IsoChainNode],
        links: [IsoChainLink],
        pointers: [IsoPointer],
        doubly: Bool
    ) {
        guard !nodes.isEmpty else { return }
        let count = nodes.count
        let spacing: CGFloat = 2.05
        let totalSpan = CGFloat(count - 1) * spacing + 1.4
        let fitScale = min(size.width / (totalSpan * 1.15 + 2.4), size.height / (totalSpan * 0.75 + 4.0))
        let scale = max(18, min(fitScale, 32))

        let proj = IsoProjector(
            origin: CGPoint(x: size.width * 0.50, y: size.height * 0.52),
            scale: scale
        )
        let startX = -totalSpan / 2

        func nodeOriginX(_ i: Int) -> CGFloat {
            startX + CGFloat(i) * spacing
        }

        // Draw links between nodes
        for link in links {
            guard link.from >= 0, link.from < count, link.to >= 0, link.to < count else { continue }
            let fx = nodeOriginX(link.from)
            let tx = nodeOriginX(link.to)
            let pFrom = proj.project(x: fx + (link.reversed ? 0.0 : 1.15), y: 0, z: 0.48)
            let pTo = proj.project(x: tx + (link.reversed ? 1.15 : 0.0), y: 0, z: 0.48)

            var path = Path()
            path.move(to: pFrom)
            if link.curved {
                let ctrl = CGPoint(x: (pFrom.x + pTo.x) / 2, y: min(pFrom.y, pTo.y) - 68)
                path.addQuadCurve(to: pTo, control: ctrl)
            } else {
                path.addLine(to: pTo)
            }

            let col = link.active ? theme.isoEdgeActive : (theme.isDark ? Color.white.opacity(0.65) : Color.black.opacity(0.45))
            context.stroke(path, with: .color(col), lineWidth: link.active ? 2.4 : 1.5)

            // Arrowhead at pTo
            let angle = atan2(pTo.y - pFrom.y, pTo.x - pFrom.x)
            var arrow = Path()
            arrow.move(to: pTo)
            arrow.addLine(to: CGPoint(x: pTo.x - 9 * cos(angle - 0.42), y: pTo.y - 9 * sin(angle - 0.42)))
            arrow.addLine(to: CGPoint(x: pTo.x - 9 * cos(angle + 0.42), y: pTo.y - 9 * sin(angle + 0.42)))
            arrow.closeSubpath()
            context.fill(arrow, with: .color(col))

            if doubly && !link.curved {
                let backFrom = proj.project(x: tx, y: 0.35, z: 0.25)
                let backTo = proj.project(x: fx + 1.15, y: 0.35, z: 0.25)
                var back = Path()
                back.move(to: backFrom); back.addLine(to: backTo)
                context.stroke(back, with: .color(col.opacity(0.65)), lineWidth: 1.3)
            }
        }

        // Draw node blocks
        for (i, node) in nodes.enumerated() {
            let nx = nodeOriginX(i)
            IsoRenderer.drawShadow(context: &context, proj: proj, x: nx, y: -0.55, dx: 1.18, dy: 1.1)
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: proj,
                x: nx, y: -0.55, z: 0.1,
                dx: 1.18, dy: 1.10, dz: 0.92,
                state: node.state,
                theme: theme,
                leftLabel: node.value,
                topLabel: node.sublabel
            )
        }

        // Pointer callouts
        for (idxPos, ptr) in pointers.enumerated() {
            let clamped = max(0, min(ptr.index, count - 1))
            let nx = nodeOriginX(clamped) + 0.58
            if ptr.above {
                let anchor = proj.project(x: nx, y: 0, z: 1.04)
                let pill = CGPoint(x: anchor.x + CGFloat(idxPos % 2 == 0 ? -12 : 16), y: anchor.y - 46 - CGFloat(idxPos) * 10)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent)
            } else {
                let anchor = proj.project(x: nx, y: 0.55, z: 0.1)
                let pill = CGPoint(x: anchor.x - 10 + CGFloat(idxPos * 12), y: anchor.y + 48 + CGFloat(idxPos % 2) * 24)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent)
            }
        }
    }

    // MARK: - 7. 3D Isometric Stack Tower / Queue Channel

    private func renderStackQueue(
        context: inout GraphicsContext,
        size: CGSize,
        mode: StackQueueMode,
        items: [IsoBlockItem],
        floatingItem: String?,
        topLabel: String?,
        bottomLabel: String?
    ) {
        let scale = max(22, min(size.width / 13.5, size.height / 13.5, 34))

        if mode == .stack {
            let proj = IsoProjector(origin: CGPoint(x: size.width * 0.48, y: size.height * 0.72), scale: scale)

            // Base pedestal
            IsoRenderer.drawIsoBox(
                context: &context, proj: proj,
                x: -1.4, y: -1.2, z: -0.45,
                dx: 2.8, dy: 2.4, dz: 0.45,
                topColor: theme.isoTopRecessed,
                leftColor: theme.isoLeftDark,
                rightBaseColor: theme.isoRightMuted,
                fluteColor: theme.isoFluteMuted,
                strokeColor: theme.isoStroke,
                leftFaceLabel: bottomLabel ?? "STACK",
                leftLabelColor: .white
            )

            // Stacked blocks bottom-to-top
            for (i, item) in items.enumerated() {
                let zPos = CGFloat(i) * 0.92 + 0.05
                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: -1.0, y: -0.85, z: zPos,
                    dx: 2.0, dy: 1.7, dz: 0.78,
                    state: item.state,
                    theme: theme,
                    leftLabel: item.label,
                    topLabel: item.badge
                )
            }

            // Top pointer callout
            if !items.isEmpty {
                let topZ = CGFloat(items.count - 1) * 0.92 + 0.45
                let anchor = proj.project(x: 1.0, y: 0, z: topZ)
                IsoRenderer.drawCallout(
                    context: &context,
                    anchor: anchor,
                    pillCenter: CGPoint(x: anchor.x + 72, y: anchor.y - 6),
                    text: topLabel ?? "TOP",
                    theme: theme,
                    accent: true
                )
            }

            // Floating incoming/outgoing block
            if let floatingItem {
                let zFloat = CGFloat(items.count) * 0.92 + 1.05
                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: -1.0, y: -0.85, z: zFloat,
                    dx: 2.0, dy: 1.7, dz: 0.78,
                    state: .active,
                    theme: theme,
                    leftLabel: floatingItem
                )
            }
        } else {
            // Queue / Deque horizontal isometric channel
            let count = max(1, items.count)
            let unitW: CGFloat = 1.25
            let totalW = CGFloat(count) * unitW + 1.0
            let qScale = max(20, min(size.width / (totalW * 1.2 + 3.0), 32))
            let proj = IsoProjector(origin: CGPoint(x: size.width * 0.50, y: size.height * 0.55), scale: qScale)
            let startX = -totalW / 2

            // Channel trough
            IsoRenderer.drawIsoBox(
                context: &context, proj: proj,
                x: startX, y: -0.95, z: 0,
                dx: totalW, dy: 1.9, dz: 0.45,
                topColor: theme.isoTopLight,
                leftColor: theme.isoLeftDark,
                rightBaseColor: theme.isoRightBase,
                fluteColor: theme.isoFluteAccent,
                strokeColor: theme.isoStroke,
                glintColor: theme.isoTopGlint
            )

            for (i, item) in items.enumerated() {
                let bx = startX + 0.5 + CGFloat(i) * unitW
                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: bx, y: -0.58, z: 0.46,
                    dx: 1.02, dy: 1.12, dz: 0.92,
                    state: item.state,
                    theme: theme,
                    leftLabel: item.label,
                    topLabel: item.badge
                )
            }

            let frontAnchor = proj.project(x: startX + 0.9, y: 0.95, z: 0.45)
            IsoRenderer.drawCallout(
                context: &context,
                anchor: frontAnchor,
                pillCenter: CGPoint(x: frontAnchor.x - 42, y: frontAnchor.y + 44),
                text: topLabel ?? "FRONT",
                theme: theme,
                accent: true
            )

            let backAnchor = proj.project(x: startX + totalW - 0.9, y: -0.95, z: 1.38)
            IsoRenderer.drawCallout(
                context: &context,
                anchor: backAnchor,
                pillCenter: CGPoint(x: backAnchor.x + 42, y: backAnchor.y - 42),
                text: bottomLabel ?? "BACK",
                theme: theme,
                accent: mode == .deque
            )

            if let floatingItem {
                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: startX + totalW + 0.55, y: -0.58, z: 1.25,
                    dx: 1.02, dy: 1.12, dz: 0.92,
                    state: .active,
                    theme: theme,
                    leftLabel: floatingItem
                )
            }
        }
    }

    // MARK: - 8. Hash Table & Buckets / Bloom Filter

    private func renderHashBuckets(
        context: inout GraphicsContext,
        size: CGSize,
        keys: [IsoHashKey],
        buckets: [IsoHashBucket],
        functionLabel: String
    ) {
        let scale = max(18, min(size.width / 19.0, size.height / 14.5, 28))
        let leftX = size.width * 0.20
        let midX = size.width * 0.47
        let rightX = size.width * 0.72

        // Hash function prism in center
        let prismProj = IsoProjector(origin: CGPoint(x: midX, y: size.height * 0.50), scale: scale)
        IsoRenderer.drawIsoBox(
            context: &context, proj: prismProj,
            x: -0.95, y: -0.95, z: 0,
            dx: 1.9, dy: 1.9, dz: 1.35,
            topColor: theme.isoTopAccent,
            leftColor: theme.isoLeftDark,
            rightBaseColor: theme.isoRightAccent,
            fluteColor: theme.isoFluteAccent,
            strokeColor: theme.isoStroke,
            glintColor: theme.isoTopGlint,
            leftFaceLabel: functionLabel,
            leftLabelColor: .white
        )

        // Buckets on the right
        let bucketCount = max(1, buckets.count)
        let bucketTopY = size.height * 0.19
        let bucketStepY = (size.height * 0.64) / CGFloat(max(1, bucketCount - 1))

        var bucketCenters: [Int: CGPoint] = [:]
        for (i, bucket) in buckets.enumerated() {
            let cy = bucketCount == 1 ? size.height * 0.5 : bucketTopY + CGFloat(i) * bucketStepY
            bucketCenters[bucket.index] = CGPoint(x: rightX - 36, y: cy)
            let bProj = IsoProjector(origin: CGPoint(x: rightX, y: cy + 8), scale: scale * 0.85)
            let label = bucket.entries.isEmpty ? "[\(bucket.index)]" : bucket.entries.joined(separator: ", ")
            IsoRenderer.drawStyledBlock(
                context: &context, proj: bProj,
                x: -1.1, y: -0.55, z: 0,
                dx: 2.4, dy: 1.05, dz: 0.78,
                state: bucket.state,
                theme: theme,
                leftLabel: label
            )
            // Index pill to left of bucket
            IsoRenderer.drawNodeBadge(
                context: &context,
                center: CGPoint(x: rightX - 58, y: cy),
                text: "\(bucket.index)",
                theme: theme,
                accent: bucket.state == .active
            )
        }

        // Keys on the left + connector lines through hash prism
        let keyTopY = size.height * 0.28
        let keyStepY = keys.count > 1 ? (size.height * 0.44) / CGFloat(keys.count - 1) : 0
        for (i, key) in keys.enumerated() {
            let ky = keys.count == 1 ? size.height * 0.5 : keyTopY + CGFloat(i) * keyStepY
            let kPt = CGPoint(x: leftX, y: ky)
            let prismEntry = CGPoint(x: midX - 28, y: size.height * 0.48)
            let prismExit = CGPoint(x: midX + 34, y: size.height * 0.48)

            var toPrism = Path()
            toPrism.move(to: CGPoint(x: kPt.x + 34, y: kPt.y))
            toPrism.addLine(to: prismEntry)
            context.stroke(toPrism, with: .color(key.active ? theme.accent : theme.isoEdgeInactive), lineWidth: key.active ? 2.2 : 1.2)

            if let bCenter = bucketCenters[key.targetBucket] {
                var toBucket = Path()
                toBucket.move(to: prismExit)
                toBucket.addLine(to: CGPoint(x: bCenter.x - 36, y: bCenter.y))
                context.stroke(toBucket, with: .color(key.active ? theme.accent : theme.isoEdgeInactive.opacity(0.55)), lineWidth: key.active ? 2.2 : 1.2)
            }

            let kProj = IsoProjector(origin: CGPoint(x: kPt.x, y: kPt.y + 8), scale: scale * 0.85)
            IsoRenderer.drawStyledBlock(
                context: &context, proj: kProj,
                x: -0.95, y: -0.55, z: 0,
                dx: 1.9, dy: 1.0, dz: 0.78,
                state: key.active ? .active : .normal,
                theme: theme,
                leftLabel: key.label
            )
        }
    }

    // MARK: - 9. Isometric Interval Timeline (Merge Intervals, Interval Scheduling, Greedy)

    private func renderIntervalTimeline(
        context: inout GraphicsContext,
        size: CGSize,
        intervals: [IsoIntervalBar],
        maxTick: Int,
        sweepX: Double?
    ) {
        let lanes = max(1, (intervals.map(\.lane).max() ?? 0) + 1)
        let boardW: CGFloat = 8.4
        let boardD: CGFloat = CGFloat(lanes) * 1.15 + 0.8
        let fitScale = min(size.width / ((boardW + boardD) * 1.12), size.height / ((boardW + boardD) * 0.72 + 2.0))
        let scale = max(18, min(fitScale, 32))

        let proj = IsoProjector(origin: CGPoint(x: size.width * 0.50, y: size.height * 0.50), scale: scale)
        let ox = -boardW / 2
        let oy = -boardD / 2
        let slabH: CGFloat = 0.45

        // Timeline base slab
        IsoRenderer.drawIsoBox(
            context: &context, proj: proj,
            x: ox, y: oy, z: 0,
            dx: boardW, dy: boardD, dz: slabH,
            topColor: theme.isoTopLight,
            leftColor: theme.isoLeftDark,
            rightBaseColor: theme.isoRightBase,
            fluteColor: theme.isoFluteAccent,
            strokeColor: theme.isoStroke,
            glintColor: theme.isoTopGlint
        )

        // Tick numbers along front bevel
        let ticks = max(2, maxTick)
        for t in 0...ticks {
            let xPos = ox + 0.4 + (CGFloat(t) / CGFloat(ticks)) * (boardW - 0.8)
            let p = proj.project(x: xPos, y: oy + boardD, z: slabH * 0.45)
            let txt = Text("\(t)")
                .font(.system(size: max(9, scale * 0.34), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.75))
            context.draw(txt, at: p, anchor: .center)
        }

        // Sweep line
        if let sweepX {
            let sx = ox + 0.4 + (CGFloat(sweepX) / CGFloat(ticks)) * (boardW - 0.8)
            let a = proj.project(x: sx, y: oy, z: slabH + 0.04)
            let b = proj.project(x: sx, y: oy + boardD, z: slabH + 0.04)
            var sweep = Path()
            sweep.move(to: a); sweep.addLine(to: b)
            context.stroke(sweep, with: .color(theme.accent), style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
        }

        // Interval blocks
        for bar in intervals.sorted(by: { $0.lane < $1.lane }) {
            let x0 = ox + 0.4 + (CGFloat(bar.start) / CGFloat(ticks)) * (boardW - 0.8)
            let x1 = ox + 0.4 + (CGFloat(bar.end) / CGFloat(ticks)) * (boardW - 0.8)
            let y0 = oy + 0.45 + CGFloat(bar.lane) * 1.12
            IsoRenderer.drawStyledBlock(
                context: &context, proj: proj,
                x: x0, y: y0, z: slabH,
                dx: max(0.45, x1 - x0), dy: 0.82, dz: 0.65,
                state: bar.state,
                theme: theme,
                leftLabel: bar.label
            )
        }
    }

    // MARK: - 10. 3D Isometric Bit Switches (Bits & Masks, Bit Tricks, Bitsets)

    private func renderBitSwitches(
        context: inout GraphicsContext,
        size: CGSize,
        rows: [IsoBitRow],
        opLabel: String?,
        resultLabel: String?
    ) {
        let bitCount = max(1, rows.first?.bits.count ?? 8)
        let rowCount = max(1, rows.count)
        let cellStep: CGFloat = 1.05
        let boardW = CGFloat(bitCount) * cellStep + 0.6
        let boardD = CGFloat(rowCount) * 1.45 + 0.7

        let fitScale = min(size.width / ((boardW + boardD) * 1.15 + 1.5), size.height / ((boardW + boardD) * 0.75 + 2.8))
        let scale = max(18, min(fitScale, 30))

        let proj = IsoProjector(origin: CGPoint(x: size.width * 0.52, y: size.height * 0.52), scale: scale)
        let ox = -boardW / 2
        let oy = -boardD / 2
        let slabH: CGFloat = 0.45

        IsoRenderer.drawIsoBox(
            context: &context, proj: proj,
            x: ox, y: oy, z: 0,
            dx: boardW, dy: boardD, dz: slabH,
            topColor: theme.isoTopLight,
            leftColor: theme.isoLeftDark,
            rightBaseColor: theme.isoRightBase,
            fluteColor: theme.isoFluteAccent,
            strokeColor: theme.isoStroke,
            glintColor: theme.isoTopGlint
        )

        // Power-of-two labels along front bevel
        for c in 0..<bitCount {
            let power = 1 << (bitCount - 1 - c)
            let pt = proj.project(x: ox + 0.35 + (CGFloat(c) + 0.45) * cellStep, y: oy + boardD, z: slabH * 0.45)
            let txt = Text("\(power)")
                .font(.system(size: max(8.5, scale * 0.32), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.75))
            context.draw(txt, at: pt, anchor: .center)
        }

        // Bit tiles (1 pops up tall in coral, 0 sits flat/recessed)
        for (r, row) in rows.enumerated() {
            let cy = oy + 0.4 + CGFloat(r) * 1.45
            for (c, bit) in row.bits.enumerated() {
                let cx = ox + 0.35 + CGFloat(c) * cellStep
                let isHighlighted = c < row.highlightMask.count && row.highlightMask[c]
                let state: IsoBlockState = bit == 1 ? (isHighlighted ? .active : .normal) : (isHighlighted ? .warning : .dimmed)
                let height: CGFloat = bit == 1 ? 0.92 : 0.28
                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: cx, y: cy, z: slabH,
                    dx: 0.85, dy: 0.92, dz: height,
                    state: state,
                    theme: theme,
                    leftLabel: "\(bit)"
                )
            }

            let anchor = proj.project(x: ox + 0.05, y: cy + 0.45, z: slabH)
            IsoRenderer.drawCallout(
                context: &context,
                anchor: anchor,
                pillCenter: CGPoint(x: anchor.x - 58, y: anchor.y - 4),
                text: row.title,
                theme: theme,
                accent: r == rows.count - 1 && rows.count > 1
            )
        }

        if let opLabel {
            let anchor = proj.project(x: ox + boardW * 0.5, y: oy, z: slabH + 1.0)
            IsoRenderer.drawCallout(
                context: &context,
                anchor: anchor,
                pillCenter: CGPoint(x: anchor.x, y: anchor.y - 42),
                text: opLabel,
                theme: theme,
                accent: true
            )
        }

        if let resultLabel {
            let txt = Text(resultLabel)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.textSecondary)
            context.draw(txt, at: CGPoint(x: size.width / 2, y: size.height - 26), anchor: .center)
        }
    }
}
