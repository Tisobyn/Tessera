import SwiftUI

struct IsometricSceneView: View {
    let scene: IsometricSceneSpec
    let theme: TesseraTheme

    @State private var previousScene: IsometricSceneSpec? = nil
    @State private var transitionStart: Date = .distantPast
    @State private var clockOrigin: Date = Date()

    private let transitionDuration: Double = 0.52

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            let now = timeline.date
            let time = now.timeIntervalSince(clockOrigin)
            let rawT = IsoAnim.clamp(now.timeIntervalSince(transitionStart) / transitionDuration, 0, 1)

            Canvas { context, size in
                // 1. Subtle 30° isometric diamond grid with ambient breathing aura
                IsoRenderer.drawIsometricGrid(context: &context, size: size, theme: theme, time: time)

                // 2. Render active scene archetype with spring transitions + continuous 60fps motion
                switch scene {
                case let .bigOStacks(n, counts, highlightedIndex):
                    renderBigOStacks(
                        context: &context, size: size,
                        n: n, counts: counts, highlightedIndex: highlightedIndex,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .arrayTrack(cells, pointers, windowStart, windowEnd, target, caption):
                    renderArrayTrack(
                        context: &context, size: size,
                        cells: cells, pointers: pointers,
                        windowStart: windowStart, windowEnd: windowEnd,
                        target: target, caption: caption,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .graphNetwork(nodes, edges, directed):
                    renderGraphNetwork(
                        context: &context, size: size,
                        nodes: nodes, edges: edges, directed: directed,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .gridBoard(rows, cols, rowLabels, colLabels, cells, highlightRow):
                    renderGridBoard(
                        context: &context, size: size,
                        rows: rows, cols: cols,
                        rowLabels: rowLabels, colLabels: colLabels,
                        cells: cells, highlightRow: highlightRow,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .treeHierarchy(nodes, edges, callout):
                    renderTreeHierarchy(
                        context: &context, size: size,
                        nodes: nodes, edges: edges, callout: callout,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .linkedChain(nodes, links, pointers, doubly):
                    renderLinkedChain(
                        context: &context, size: size,
                        nodes: nodes, links: links, pointers: pointers, doubly: doubly,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .stackQueue(mode, items, floatingItem, topLabel, bottomLabel):
                    renderStackQueue(
                        context: &context, size: size,
                        mode: mode, items: items,
                        floatingItem: floatingItem,
                        topLabel: topLabel, bottomLabel: bottomLabel,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .hashBuckets(keys, buckets, functionLabel):
                    renderHashBuckets(
                        context: &context, size: size,
                        keys: keys, buckets: buckets, functionLabel: functionLabel,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .intervalTimeline(intervals, maxTick, sweepX):
                    renderIntervalTimeline(
                        context: &context, size: size,
                        intervals: intervals, maxTick: maxTick, sweepX: sweepX,
                        prev: previousScene, rawT: rawT, time: time
                    )
                case let .bitSwitches(rows, opLabel, resultLabel):
                    renderBitSwitches(
                        context: &context, size: size,
                        rows: rows, opLabel: opLabel, resultLabel: resultLabel,
                        prev: previousScene, rawT: rawT, time: time
                    )
                }
            }
        }
        .background(theme.canvasBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(theme.subtleBorder, lineWidth: 1)
        )
        .onChange(of: scene) { oldValue, _ in
            previousScene = oldValue
            transitionStart = Date()
        }
    }

    // MARK: - 1. Big-O Stepped Isometric Stacks

    private func renderBigOStacks(
        context: inout GraphicsContext,
        size: CGSize,
        n: Int,
        counts: [Int],
        highlightedIndex: Int?,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        let prevData: (counts: [Int], hl: Int?)? = {
            if case let .bigOStacks(_, pc, phl) = prev { return (pc, phl) }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)

        let baseScale = min(size.width / 15.0, size.height / 14.5)
        let proj = IsoProjector(
            origin: CGPoint(x: size.width * 0.44, y: size.height * 0.56),
            scale: max(20, min(baseScale, 33))
        )

        let labels = ["O(1)", "O(log n)", "O(n)", "O(n²)"]
        let platformHeights: [CGFloat] = [0.65, 1.32, 1.98, 2.65]
        let platformWidths: [CGFloat] = [1.45, 1.85, 2.05, 2.45]
        let platformDepths: [CGFloat] = [1.45, 1.45, 1.45, 1.85]

        let order = [3, 2, 1, 0]
        var callouts: [(anchor: CGPoint, pill: CGPoint, text: String, accent: Bool, opacity: Double)] = []

        for idx in order {
            let count = idx < counts.count ? counts[idx] : 1
            let prevCount = (prevData != nil && idx < prevData!.counts.count) ? prevData!.counts[idx] : 0
            let isDimmed = highlightedIndex != nil && highlightedIndex != idx
            let wasDimmed = prevData?.hl != nil && prevData?.hl != idx
            let isHighlighted = highlightedIndex == idx

            let yPos: CGFloat = CGFloat(3 - idx) * 2.55 - 3.9
            let xPos: CGFloat = CGFloat(idx) * 0.55 - 1.25
            let pw = platformWidths[idx]
            let pd = platformDepths[idx]
            let ph = platformHeights[idx]

            let targetOpacity: Double = isDimmed ? 0.30 : 1.0
            let startOpacity: Double = prevData != nil ? (wasDimmed ? 0.30 : 1.0) : 1.0
            let opacity = Double(IsoAnim.lerp(CGFloat(startOpacity), CGFloat(targetOpacity), smoothT))

            let topColor: Color = isHighlighted ? theme.isoTopAccent : theme.isoTopLight
            let leftColor: Color = theme.isoLeftDark
            let fluteColor: Color = isDimmed ? theme.isoFluteMuted : (isHighlighted ? theme.isoFluteAccent : theme.isoFluteLight)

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
                        let baseZ = ph + CGFloat(layer) * (ch + 0.04)

                        // Newly added cubes cascade down with a spring settle
                        let isNewCube = drawn >= prevCount && rawT < 1.0
                        let localT = isNewCube ? IsoAnim.staggered(rawT, index: drawn - prevCount, maxDelay: 0.45, span: 0.55) : 1.0
                        let sp = isNewCube ? IsoAnim.springOut(localT) : 1.0
                        let dropZ: CGFloat = isNewCube ? (1.0 - sp) * 1.45 : 0.0
                        let cubeAlpha: Double = isNewCube ? Double(IsoAnim.easeOutCubic(localT)) : 1.0

                        // Subtle ambient breathing on top-layer highlighted cubes
                        let ambientLift: CGFloat = (isHighlighted && layer == visibleLayers - 1)
                            ? CGFloat(0.045 * sin(time * 2.8 + Double(c + r) * 0.45))
                            : 0.0

                        let cubeState: IsoBlockState = isDimmed ? .dimmed : (isHighlighted ? .active : .normal)
                        IsoRenderer.drawStyledBlock(
                            context: &context,
                            proj: proj,
                            x: cx, y: cy, z: baseZ + dropZ + ambientLift,
                            dx: cw, dy: cd, dz: ch,
                            state: cubeState,
                            theme: theme,
                            opacityMultiplier: cubeAlpha * (isDimmed ? 1.0 : (0.55 + 0.45 * opacity))
                        )
                        drawn += 1
                    }
                }
            }

            let anchorPt = proj.project(x: xPos + pw, y: yPos + pd * 0.5, z: ph * 0.72)
            let pillPt = CGPoint(x: anchorPt.x + 68, y: anchorPt.y + 4)
            let stepText = count == 1 ? "1 step" : "\(count) steps"
            if !isDimmed {
                callouts.append((anchorPt, pillPt, stepText, isHighlighted, Double(smoothT)))
            }

            if idx == 3 {
                let hoverY = CGFloat(sin(time * 2.2) * 3.0)
                let topAnchor = proj.project(x: xPos + pw * 0.5, y: yPos + pd * 0.5, z: ph + CGFloat(visibleLayers) * (ch + 0.04) + 0.1)
                let topPill = CGPoint(x: topAnchor.x - 56, y: topAnchor.y - 46 + hoverY)
                callouts.append((topAnchor, topPill, "n = \(n)", true, 1.0))
            }
        }

        for c in callouts {
            IsoRenderer.drawCallout(
                context: &context,
                anchor: c.anchor,
                pillCenter: c.pill,
                text: c.text,
                theme: theme,
                accent: c.accent,
                opacity: c.opacity
            )
        }
    }

    // MARK: - 2. Isometric Array Track

    private func renderArrayTrack(
        context: inout GraphicsContext,
        size: CGSize,
        cells: [IsoArrayCell],
        pointers: [IsoPointer],
        windowStart: Int?,
        windowEnd: Int?,
        target: String?,
        caption: String?,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        let prevTrack: (cells: [IsoArrayCell], pointers: [IsoPointer], ws: Int?, we: Int?)? = {
            if case let .arrayTrack(pc, pp, pws, pwe, _, _) = prev {
                return (pc, pp, pws, pwe)
            }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)
        let springT = IsoAnim.springOut(rawT)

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

        // Smoothly sliding window highlight strip
        if let ws = windowStart, let we = windowEnd, ws <= we, ws >= 0, we < count {
            let targetX0 = startX + 0.4 + CGFloat(ws) * unitW
            let targetX1 = startX + 0.4 + CGFloat(we + 1) * unitW - 0.1
            let wx0: CGFloat
            let wx1: CGFloat
            if let pws = prevTrack?.ws, let pwe = prevTrack?.we, prevTrack?.cells.count == cells.count {
                let prevX0 = startX + 0.4 + CGFloat(pws) * unitW
                let prevX1 = startX + 0.4 + CGFloat(pwe + 1) * unitW - 0.1
                wx0 = IsoAnim.lerp(prevX0, targetX0, springT)
                wx1 = IsoAnim.lerp(prevX1, targetX1, springT)
            } else {
                wx0 = targetX0
                wx1 = targetX1
            }

            let wy0 = trackY + 1.38
            let wy1 = trackY + 1.78
            let p0 = proj.project(x: wx0, y: wy0, z: railH + 0.01)
            let p1 = proj.project(x: wx1, y: wy0, z: railH + 0.01)
            let p2 = proj.project(x: wx1, y: wy1, z: railH + 0.01)
            let p3 = proj.project(x: wx0, y: wy1, z: railH + 0.01)
            var strip = Path()
            strip.move(to: p0); strip.addLine(to: p1); strip.addLine(to: p2); strip.addLine(to: p3); strip.closeSubpath()
            let pulse = 0.56 + 0.14 * sin(time * 3.0)
            context.fill(strip, with: .color(theme.accent.opacity(pulse)))
        }

        // Index numerals along front dark bevel
        for (i, cell) in cells.enumerated() {
            let cx = startX + 0.4 + (CGFloat(i) + 0.45) * unitW
            let idxPt = proj.project(x: cx, y: trackY + trackD, z: railH * 0.45)
            let idxText = Text(cell.indexLabel ?? "\(i)")
                .font(.system(size: max(9, scale * 0.34), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.7))
            context.draw(idxText, at: idxPt, anchor: .center)
        }

        // Hovering TARGET pad & smoothly bobbing cube on the far left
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
            let bobPhase = sin(time * 2.4)
            let bobZ = CGFloat(bobPhase * 0.16)
            let shadowScale = CGFloat(1.0 - bobPhase * 0.12)
            let shadowAlpha = 0.24 - bobPhase * 0.05
            IsoRenderer.drawShadow(
                context: &context, proj: proj,
                x: padX + 0.25, y: padY + 0.25, dx: 1.0, dy: 1.0,
                scaleFactor: shadowScale, opacity: shadowAlpha
            )
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: proj,
                x: padX + 0.28, y: padY + 0.28, z: 1.85 + bobZ,
                dx: 0.96, dy: 0.96, dz: 0.96,
                state: .normal,
                theme: theme,
                leftLabel: target
            )
        }

        // Array cell blocks with interpolated height, spring lift, swap pop, and active breathing
        for (i, cell) in cells.enumerated() {
            let prevCell = (prevTrack != nil && i < prevTrack!.cells.count) ? prevTrack!.cells[i] : nil
            let bx = startX + 0.4 + CGFloat(i) * unitW
            let by = trackY + 0.28
            let bw: CGFloat = 0.88
            let bd: CGFloat = 0.95

            let targetH: CGFloat = max(0.35, CGFloat(cell.heightScale) * 0.92)
            let prevH: CGFloat = prevCell != nil ? max(0.35, CGFloat(prevCell!.heightScale) * 0.92) : targetH
            let bh = IsoAnim.lerp(prevH, targetH, springT)

            let targetLift: CGFloat = cell.state == .active ? 0.16 : 0.0
            let prevLift: CGFloat = prevCell?.state == .active ? 0.16 : 0.0
            let baseLift = IsoAnim.lerp(prevLift, targetLift, springT)

            // Crisp bounce when a cell value changes (e.g. swap or write)
            let valueChanged = prevCell != nil && prevCell!.value != cell.value
            let swapHop: CGFloat = valueChanged ? CGFloat(0.24 * sin(rawT * .pi)) : 0.0

            // Subtle ambient levitation on active cells
            let ambientLift: CGFloat = cell.state == .active
                ? CGFloat(0.04 * sin(time * 3.0 + Double(i) * 0.7))
                : 0.0

            // Newly appearing non-empty cell drops in cleanly
            let appearedFromEmpty = prevCell?.state == .empty && cell.state != .empty
            let dropZ: CGFloat = appearedFromEmpty ? (1.0 - springT) * 1.1 : 0.0

            if cell.state != .empty {
                IsoRenderer.drawStyledBlock(
                    context: &context,
                    proj: proj,
                    x: bx, y: by, z: railH + baseLift + swapHop + ambientLift + dropZ,
                    dx: bw, dy: bd, dz: bh,
                    state: cell.state,
                    theme: theme,
                    leftLabel: cell.value,
                    opacityMultiplier: appearedFromEmpty ? Double(smoothT) : 1.0
                )
            } else {
                let p0 = proj.project(x: bx, y: by, z: railH + 0.01)
                let p1 = proj.project(x: bx + bw, y: by, z: railH + 0.01)
                let p2 = proj.project(x: bx + bw, y: by + bd, z: railH + 0.01)
                let p3 = proj.project(x: bx, y: by + bd, z: railH + 0.01)
                var slot = Path()
                slot.move(to: p0); slot.addLine(to: p1); slot.addLine(to: p2); slot.addLine(to: p3); slot.closeSubpath()
                context.stroke(slot, with: .color(theme.accent.opacity(0.45)), style: StrokeStyle(lineWidth: 1.1, dash: [3, 2.5]))
            }
        }

        // Smoothly sliding pointer callouts (matched by label across steps)
        let prevPtrMap = Dictionary(
            (prevTrack?.pointers ?? []).map { ($0.label, $0) },
            uniquingKeysWith: { first, _ in first }
        )

        for (idxPos, ptr) in pointers.enumerated() {
            let targetIdx = CGFloat(max(0, min(ptr.index, count - 1)))
            let interpIdx: CGFloat
            let ptrOpacity: Double
            if let oldPtr = prevPtrMap[ptr.label], prevTrack?.cells.count == cells.count {
                let oldIdx = CGFloat(max(0, min(oldPtr.index, count - 1)))
                interpIdx = IsoAnim.lerp(oldIdx, targetIdx, springT)
                ptrOpacity = 1.0
            } else {
                interpIdx = targetIdx
                ptrOpacity = prevTrack != nil ? Double(smoothT) : 1.0
            }

            let px = startX + 0.4 + (interpIdx + 0.44) * unitW
            let clamped = max(0, min(ptr.index, count - 1))
            if ptr.above {
                let hScale = CGFloat(cells[clamped].heightScale)
                let anchor = proj.project(x: px, y: trackY + 0.65, z: railH + hScale * 0.92 + 0.2)
                let bob = ptr.accent ? CGFloat(sin(time * 2.8 + Double(idxPos)) * 2.2) : 0
                let pill = CGPoint(x: anchor.x + CGFloat(idxPos % 2 == 0 ? -10 : 14), y: anchor.y - 44 - CGFloat(idxPos) * 8 + bob)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent, opacity: ptrOpacity)
            } else {
                let anchor = proj.project(x: px, y: trackY + trackD, z: railH)
                let pill = CGPoint(x: anchor.x - 16 + CGFloat(idxPos * 14), y: anchor.y + 42 + CGFloat(idxPos % 2) * 26)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent, opacity: ptrOpacity)
            }
        }

        if let caption {
            let label = Text(caption)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.textSecondary)
            context.draw(label, at: CGPoint(x: size.width / 2, y: size.height - 26), anchor: .center)
        }
    }

    // MARK: - 3. 3D Isometric Graph Network

    private func renderGraphNetwork(
        context: inout GraphicsContext,
        size: CGSize,
        nodes: [IsoGraphNode],
        edges: [IsoGraphEdge],
        directed: Bool,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        guard !nodes.isEmpty else { return }

        let prevGraph: (nodes: [String: IsoGraphNode], activeEdges: Set<String>)? = {
            if case let .graphNetwork(pn, pe, _) = prev {
                let nmap = Dictionary(uniqueKeysWithValues: pn.map { ($0.id, $0) })
                let emap = Set(pe.filter(\.active).map { "\($0.from)->\($0.to)" })
                return (nmap, emap)
            }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)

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

        // Draw edges with animated sweep-in and glowing traveling energy pulses
        for (edgeIdx, edge) in edges.enumerated() {
            guard let a = lookup[edge.from], let b = lookup[edge.to] else { continue }
            let pa = screenPoint(a)
            let pb = screenPoint(b)

            let edgeKey = "\(edge.from)->\(edge.to)"
            let newlyActive = edge.active && !(prevGraph?.activeEdges.contains(edgeKey) ?? true)

            // Base inactive line beneath if sweeping active edge in
            if newlyActive && rawT < 1.0 {
                var baseLine = Path()
                baseLine.move(to: pa); baseLine.addLine(to: pb)
                context.stroke(baseLine, with: .color(theme.isoEdgeInactive.opacity(0.45)), lineWidth: 1.4)
            }

            let sweepEnd = newlyActive ? IsoAnim.lerpPoint(pa, pb, smoothT) : pb
            var line = Path()
            line.move(to: pa)
            line.addLine(to: sweepEnd)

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

            // Traveling energy pulse along active edges
            if edge.active {
                IsoRenderer.drawTravelingPulse(
                    context: &context,
                    from: pa, to: pb,
                    time: time,
                    color: theme.accentBright,
                    speed: 0.62,
                    phaseOffset: Double(edgeIdx) * 0.23
                )
            }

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

        // Draw 3D isometric node cubes with hop on activation + gentle active levitation + radar ripple
        let sorted = nodes.sorted { $0.gy < $1.gy }
        for (idx, node) in sorted.enumerated() {
            let sp = screenPoint(node)
            let prevNode = prevGraph?.nodes[node.id]
            let stateChanged = prevNode != nil && prevNode!.state != node.state && (node.state == .active || node.state == .done)
            let hopZ: CGFloat = stateChanged ? CGFloat(0.28 * sin(rawT * .pi)) : 0.0
            let hoverZ: CGFloat = node.state == .active
                ? CGFloat(0.065 * sin(time * 2.6 + Double(idx) * 0.9))
                : 0.0

            let localProj = IsoProjector(origin: CGPoint(x: sp.x, y: sp.y + cubeScale * 0.25), scale: cubeScale)
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: localProj,
                x: -0.58, y: -0.58, z: hopZ + hoverZ,
                dx: 1.16, dy: 1.16, dz: 0.92,
                state: node.state,
                theme: theme,
                leftLabel: node.id
            )

            if node.hasDot {
                let topCenter = localProj.project(x: 0, y: 0, z: 0.92 + hopZ + hoverZ)
                IsoRenderer.drawRadarRipple(context: &context, center: topCenter, time: time, color: theme.accentBright, maxRadius: 16)
                let dotRect = CGRect(x: topCenter.x - 4.5, y: topCenter.y - 4.5, width: 9, height: 9)
                context.fill(Path(ellipseIn: dotRect), with: .color(theme.accent))
                context.stroke(Path(ellipseIn: dotRect), with: .color(theme.isoStroke), lineWidth: 1.0)
            }

            if let badge = node.badge {
                let topCenter = localProj.project(x: 0, y: 0, z: 1.38 + hopZ + hoverZ)
                let isAccentBadge = badge != "∞" && (node.state == .active || node.state == .done)
                let badgePop: CGFloat = (prevNode?.badge != badge && rawT < 1.0) ? CGFloat(-6 * (1 - smoothT)) : 0
                IsoRenderer.drawNodeBadge(
                    context: &context,
                    center: CGPoint(x: topCenter.x, y: topCenter.y - 8 + badgePop),
                    text: badge,
                    theme: theme,
                    accent: isAccentBadge
                )
            }
        }
    }

    // MARK: - 4. Isometric 2D Grid Board

    private func renderGridBoard(
        context: inout GraphicsContext,
        size: CGSize,
        rows: Int,
        cols: Int,
        rowLabels: [String],
        colLabels: [String],
        cells: [IsoGridCell],
        highlightRow: Int?,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        let prevGrid: [String: IsoGridCell]? = {
            if case let .gridBoard(pr, pc, _, _, pcells, _) = prev, pr == rows, pc == cols {
                return Dictionary(pcells.map { ("\($0.row),\($0.col)", $0) }, uniquingKeysWith: { _, last in last })
            }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)
        let springT = IsoAnim.springOut(rawT)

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

        for c in 0..<cols {
            let lbl = c < colLabels.count ? colLabels[c] : "\(c)"
            let pt = proj.project(x: ox + 0.35 + (CGFloat(c) + 0.45) * cellStep, y: oy + boardD, z: slabH * 0.45)
            let txt = Text(lbl)
                .font(.system(size: max(9, scale * 0.34), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.75))
            context.draw(txt, at: pt, anchor: .center)
        }

        let rowPulse = 0.14 + 0.06 * sin(time * 2.8)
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
                context.fill(tile, with: .color(isRowHL ? theme.accent.opacity(rowPulse) : theme.accent.opacity(0.06)))
                context.stroke(tile, with: .color(theme.accent.opacity(isRowHL ? 0.58 : 0.28)), lineWidth: 1.0)
            }
        }

        let sortedCells = cells.sorted { ($0.row + $0.col) < ($1.row + $1.col) }
        var newIdx = 0
        for cell in sortedCells {
            guard cell.row >= 0, cell.row < rows, cell.col >= 0, cell.col < cols else { continue }
            let cx = ox + 0.35 + CGFloat(cell.col) * cellStep + 0.06
            let cy = oy + 0.35 + CGFloat(cell.row) * cellStep + 0.06
            let side = cellStep - 0.20

            let key = "\(cell.row),\(cell.col)"
            let oldCell = prevGrid?[key]
            let isNewlyPlaced = prevGrid != nil && oldCell == nil

            let targetH = max(0.32, CGFloat(cell.height) * 0.72)
            let prevH = oldCell != nil ? max(0.32, CGFloat(oldCell!.height) * 0.72) : targetH
            let dz = IsoAnim.lerp(prevH, targetH, springT)

            var dropZ: CGFloat = 0
            var alpha: Double = 1.0
            if isNewlyPlaced && rawT < 1.0 {
                let st = IsoAnim.staggered(rawT, index: newIdx, maxDelay: 0.30, span: 0.70)
                let sp = IsoAnim.springOut(st)
                dropZ = (1.0 - sp) * 1.25
                alpha = Double(IsoAnim.easeOutCubic(st))
                newIdx += 1
            } else if let oldCell, (oldCell.state != cell.state || oldCell.label != cell.label) && cell.state == .active {
                dropZ = CGFloat(0.20 * sin(rawT * .pi))
            }

            let hoverZ: CGFloat = cell.state == .active
                ? CGFloat(0.045 * sin(time * 2.8 + Double(cell.row + cell.col) * 0.6))
                : 0.0

            let topLbl: String? = (cell.label == "×" || cell.label == "·") ? cell.label : nil
            let leftLbl: String? = (topLbl == nil && !cell.label.isEmpty) ? cell.label : nil

            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: proj,
                x: cx, y: cy, z: slabH + dropZ + hoverZ,
                dx: side, dy: side, dz: dz,
                state: cell.state,
                theme: theme,
                leftLabel: leftLbl,
                topLabel: topLbl,
                opacityMultiplier: alpha
            )
        }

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
                accent: highlightRow == r,
                opacity: prevGrid == nil && rawT < 1.0 ? Double(smoothT) : 1.0
            )
        }
    }

    // MARK: - 5. 3D Isometric Tree / Heap / Recursion Hierarchy

    private func renderTreeHierarchy(
        context: inout GraphicsContext,
        size: CGSize,
        nodes: [IsoTreeNode],
        edges: [IsoTreeEdge],
        callout: String?,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        guard !nodes.isEmpty else { return }

        let prevTree: (nodes: [String: IsoTreeNode], activeEdges: Set<String>)? = {
            if case let .treeHierarchy(pn, pe, _) = prev {
                let nmap = Dictionary(uniqueKeysWithValues: pn.map { ($0.id, $0) })
                let emap = Set(pe.filter(\.active).map { "\($0.from)->\($0.to)" })
                return (nmap, emap)
            }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)
        let springT = IsoAnim.springOut(rawT)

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

        for (edgeIdx, edge) in edges.enumerated() {
            guard let a = byId[edge.from], let b = byId[edge.to] else { continue }
            let pa = pt(a)
            let pb = pt(b)
            let edgeKey = "\(edge.from)->\(edge.to)"
            let newlyActive = edge.active && !(prevTree?.activeEdges.contains(edgeKey) ?? true)

            if newlyActive && rawT < 1.0 {
                var baseP = Path()
                baseP.move(to: pa); baseP.addLine(to: pb)
                context.stroke(baseP, with: .color(theme.isDark ? Color.white.opacity(0.35) : Color.black.opacity(0.25)), lineWidth: 1.4)
            }

            let endPt = newlyActive ? IsoAnim.lerpPoint(pa, pb, smoothT) : pb
            var p = Path()
            p.move(to: pa)
            p.addLine(to: endPt)
            context.stroke(
                p,
                with: .color(edge.active ? theme.isoEdgeActive : (theme.isDark ? Color.white.opacity(0.45) : Color.black.opacity(0.35))),
                lineWidth: edge.active ? 2.4 : 1.4
            )

            if edge.active {
                IsoRenderer.drawTravelingPulse(
                    context: &context,
                    from: pa, to: pb,
                    time: time,
                    color: theme.accentBright,
                    speed: 0.68,
                    phaseOffset: Double(edgeIdx) * 0.21
                )
            }

            if let lbl = edge.label {
                let mid = CGPoint(x: (pa.x + pb.x) / 2, y: (pa.y + pb.y) / 2 - 4)
                IsoRenderer.drawNodeBadge(context: &context, center: mid, text: lbl, theme: theme, accent: edge.active)
            }
        }

        for (idx, node) in nodes.sorted(by: { $0.level < $1.level }).enumerated() {
            let sp = pt(node)
            let oldNode = prevTree?.nodes[node.id]
            let isNew = prevTree != nil && oldNode == nil
            let activated = oldNode != nil && oldNode!.state != node.state && (node.state == .active || node.state == .done)

            let dropZ: CGFloat = isNew ? (1.0 - springT) * 1.15 : 0.0
            let hopZ: CGFloat = activated ? CGFloat(0.26 * sin(rawT * .pi)) : 0.0
            let hoverZ: CGFloat = node.state == .active
                ? CGFloat(0.06 * sin(time * 2.7 + Double(idx) * 0.8))
                : 0.0

            let localProj = IsoProjector(origin: CGPoint(x: sp.x, y: sp.y + cubeScale * 0.22), scale: cubeScale)
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: localProj,
                x: -0.56, y: -0.56, z: dropZ + hopZ + hoverZ,
                dx: 1.12, dy: 1.12, dz: 0.88,
                state: node.state,
                theme: theme,
                leftLabel: node.label,
                opacityMultiplier: isNew ? Double(smoothT) : 1.0
            )

            if let badge = node.badge {
                let bp = localProj.project(x: 0, y: 0, z: 1.32 + dropZ + hopZ + hoverZ)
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
        doubly: Bool,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        guard !nodes.isEmpty else { return }

        let prevChain: (nodes: [IsoChainNode], pointers: [IsoPointer])? = {
            if case let .linkedChain(pn, _, pp, _) = prev { return (pn, pp) }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)
        let springT = IsoAnim.springOut(rawT)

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

        func nodeOriginX(_ i: CGFloat) -> CGFloat {
            startX + i * spacing
        }

        // Draw links + animated traveling signal pulses (works on both straight and curved cycle links!)
        for (linkIdx, link) in links.enumerated() {
            guard link.from >= 0, link.from < count, link.to >= 0, link.to < count else { continue }
            let fx = nodeOriginX(CGFloat(link.from))
            let tx = nodeOriginX(CGFloat(link.to))
            let pFrom = proj.project(x: fx + (link.reversed ? 0.0 : 1.15), y: 0, z: 0.48)
            let pTo = proj.project(x: tx + (link.reversed ? 1.15 : 0.0), y: 0, z: 0.48)

            var path = Path()
            path.move(to: pFrom)
            let ctrl: CGPoint?
            if link.curved {
                let c = CGPoint(x: (pFrom.x + pTo.x) / 2, y: min(pFrom.y, pTo.y) - 68)
                path.addQuadCurve(to: pTo, control: c)
                ctrl = c
            } else {
                path.addLine(to: pTo)
                ctrl = nil
            }

            let col = link.active ? theme.isoEdgeActive : (theme.isDark ? Color.white.opacity(0.65) : Color.black.opacity(0.45))
            context.stroke(path, with: .color(col), lineWidth: link.active ? 2.4 : 1.5)

            if link.active {
                IsoRenderer.drawTravelingPulse(
                    context: &context,
                    from: pFrom, to: pTo, control: ctrl,
                    time: time,
                    color: theme.accentBright,
                    speed: link.curved ? 0.52 : 0.72,
                    phaseOffset: Double(linkIdx) * 0.19
                )
            }

            let angle: CGFloat
            if let ctrl {
                angle = atan2(pTo.y - ctrl.y, pTo.x - ctrl.x)
            } else {
                angle = atan2(pTo.y - pFrom.y, pTo.x - pFrom.x)
            }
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

        // Draw node blocks with gentle levitation & dynamic ground shadow
        for (i, node) in nodes.enumerated() {
            let nx = nodeOriginX(CGFloat(i))
            let prevNode = (prevChain != nil && i < prevChain!.nodes.count) ? prevChain!.nodes[i] : nil
            let activated = prevNode != nil && prevNode!.state != node.state && node.state == .active
            let hopZ: CGFloat = activated ? CGFloat(0.24 * sin(rawT * .pi)) : 0.0
            let hoverPhase = node.state == .active ? sin(time * 2.6 + Double(i)) : 0.0
            let liftZ: CGFloat = 0.1 + hopZ + CGFloat(node.state == .active ? 0.08 + hoverPhase * 0.05 : 0.0)

            let shadowScale = max(0.78, 1.0 - (liftZ - 0.1) * 0.35)
            IsoRenderer.drawShadow(context: &context, proj: proj, x: nx, y: -0.55, dx: 1.18, dy: 1.1, scaleFactor: shadowScale)
            IsoRenderer.drawStyledBlock(
                context: &context,
                proj: proj,
                x: nx, y: -0.55, z: liftZ,
                dx: 1.18, dy: 1.10, dz: 0.92,
                state: node.state,
                theme: theme,
                leftLabel: node.value,
                topLabel: node.sublabel
            )
        }

        // Smoothly sliding pointer callouts across nodes
        let prevPtrMap = Dictionary(
            (prevChain?.pointers ?? []).map { ($0.label, $0) },
            uniquingKeysWith: { first, _ in first }
        )

        for (idxPos, ptr) in pointers.enumerated() {
            let targetIdx = CGFloat(max(0, min(ptr.index, count - 1)))
            let interpIdx: CGFloat
            let ptrAlpha: Double
            if let oldPtr = prevPtrMap[ptr.label], prevChain?.nodes.count == count {
                let oldIdx = CGFloat(max(0, min(oldPtr.index, count - 1)))
                interpIdx = IsoAnim.lerp(oldIdx, targetIdx, springT)
                ptrAlpha = 1.0
            } else {
                interpIdx = targetIdx
                ptrAlpha = prevChain != nil ? Double(smoothT) : 1.0
            }

            let nx = nodeOriginX(interpIdx) + 0.58
            if ptr.above {
                let anchor = proj.project(x: nx, y: 0, z: 1.04)
                let pill = CGPoint(x: anchor.x + CGFloat(idxPos % 2 == 0 ? -12 : 16), y: anchor.y - 46 - CGFloat(idxPos) * 10)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent, opacity: ptrAlpha)
            } else {
                let anchor = proj.project(x: nx, y: 0.55, z: 0.1)
                let pill = CGPoint(x: anchor.x - 10 + CGFloat(idxPos * 12), y: anchor.y + 48 + CGFloat(idxPos % 2) * 24)
                IsoRenderer.drawCallout(context: &context, anchor: anchor, pillCenter: pill, text: ptr.label, theme: theme, accent: ptr.accent, opacity: ptrAlpha)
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
        bottomLabel: String?,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        let prevSQ: (mode: StackQueueMode, items: [IsoBlockItem])? = {
            if case let .stackQueue(pm, pi, _, _, _) = prev { return (pm, pi) }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)
        let springT = IsoAnim.springOut(rawT)

        let scale = max(22, min(size.width / 13.5, size.height / 13.5, 34))

        if mode == .stack {
            let proj = IsoProjector(origin: CGPoint(x: size.width * 0.48, y: size.height * 0.72), scale: scale)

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

            let prevCount = (prevSQ?.mode == .stack) ? prevSQ!.items.count : items.count
            for (i, item) in items.enumerated() {
                let targetZ = CGFloat(i) * 0.92 + 0.05
                let isNewPush = i >= prevCount && rawT < 1.0
                let dropZ: CGFloat = isNewPush ? (1.0 - springT) * 1.85 : 0.0
                let hoverZ: CGFloat = item.state == .active ? CGFloat(0.03 * sin(time * 2.8)) : 0.0

                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: -1.0, y: -0.85, z: targetZ + dropZ + hoverZ,
                    dx: 2.0, dy: 1.7, dz: 0.78,
                    state: item.state,
                    theme: theme,
                    leftLabel: item.label,
                    topLabel: item.badge,
                    opacityMultiplier: isNewPush ? Double(smoothT) : 1.0
                )
            }

            if !items.isEmpty {
                let targetTopZ = CGFloat(items.count - 1) * 0.92 + 0.45
                let startTopZ = (prevSQ?.mode == .stack && prevCount > 0) ? CGFloat(prevCount - 1) * 0.92 + 0.45 : targetTopZ
                let topZ = IsoAnim.lerp(startTopZ, targetTopZ, springT)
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

            if let floatingItem {
                let bobZ = CGFloat(sin(time * 2.6) * 0.16)
                let zFloat = CGFloat(items.count) * 0.92 + 1.05 + bobZ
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
            let count = max(1, items.count)
            let unitW: CGFloat = 1.25
            let totalW = CGFloat(count) * unitW + 1.0
            let qScale = max(20, min(size.width / (totalW * 1.2 + 3.0), 32))
            let proj = IsoProjector(origin: CGPoint(x: size.width * 0.50, y: size.height * 0.55), scale: qScale)
            let startX = -totalW / 2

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

            let prevItems = (prevSQ?.mode == mode) ? prevSQ!.items : []
            for (i, item) in items.enumerated() {
                let targetX = startX + 0.5 + CGFloat(i) * unitW
                let isNew = prevSQ != nil && !prevItems.contains(where: { $0.label == item.label })
                let bx = isNew ? targetX + (1.0 - springT) * 1.5 : targetX
                let hoverZ: CGFloat = item.state == .active ? CGFloat(0.05 * sin(time * 2.8 + Double(i))) : 0.0

                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: bx, y: -0.58, z: 0.46 + hoverZ,
                    dx: 1.02, dy: 1.12, dz: 0.92,
                    state: item.state,
                    theme: theme,
                    leftLabel: item.label,
                    topLabel: item.badge,
                    opacityMultiplier: isNew ? Double(smoothT) : 1.0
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
                let bobZ = CGFloat(sin(time * 2.6) * 0.16)
                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: startX + totalW + 0.55, y: -0.58, z: 1.25 + bobZ,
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
        functionLabel: String,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        let prevBuckets: [Int: IsoHashBucket]? = {
            if case let .hashBuckets(_, pb, _) = prev {
                return Dictionary(pb.map { ($0.index, $0) }, uniquingKeysWith: { _, last in last })
            }
            return nil
        }()
        let smoothT = IsoAnim.easeOutCubic(rawT)

        let scale = max(18, min(size.width / 19.0, size.height / 14.5, 28))
        let leftX = size.width * 0.20
        let midX = size.width * 0.47
        let rightX = size.width * 0.72

        // Gently levitating central hash function prism
        let prismHover = CGFloat(sin(time * 2.1) * 0.09)
        let prismProj = IsoProjector(origin: CGPoint(x: midX, y: size.height * 0.50), scale: scale)
        IsoRenderer.drawShadow(context: &context, proj: prismProj, x: -0.95, y: -0.95, dx: 1.9, dy: 1.9, scaleFactor: CGFloat(1.0 - sin(time * 2.1) * 0.06), opacity: 0.18)
        IsoRenderer.drawIsoBox(
            context: &context, proj: prismProj,
            x: -0.95, y: -0.95, z: 0.12 + prismHover,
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

        let bucketCount = max(1, buckets.count)
        let bucketTopY = size.height * 0.19
        let bucketStepY = (size.height * 0.64) / CGFloat(max(1, bucketCount - 1))

        var bucketCenters: [Int: CGPoint] = [:]
        for (i, bucket) in buckets.enumerated() {
            let cy = bucketCount == 1 ? size.height * 0.5 : bucketTopY + CGFloat(i) * bucketStepY
            bucketCenters[bucket.index] = CGPoint(x: rightX - 36, y: cy)

            let oldBucket = prevBuckets?[bucket.index]
            let bucketChanged = oldBucket != nil && (oldBucket!.entries != bucket.entries || oldBucket!.state != bucket.state) && bucket.state == .active
            let hopZ: CGFloat = bucketChanged ? CGFloat(0.22 * sin(rawT * .pi)) : 0.0
            let hoverZ: CGFloat = bucket.state == .active ? CGFloat(0.04 * sin(time * 2.8 + Double(i))) : 0.0

            let bProj = IsoProjector(origin: CGPoint(x: rightX, y: cy + 8), scale: scale * 0.85)
            let label = bucket.entries.isEmpty ? "[\(bucket.index)]" : bucket.entries.joined(separator: ", ")
            IsoRenderer.drawStyledBlock(
                context: &context, proj: bProj,
                x: -1.1, y: -0.55, z: hopZ + hoverZ,
                dx: 2.4, dy: 1.05, dz: 0.78,
                state: bucket.state,
                theme: theme,
                leftLabel: label
            )
            IsoRenderer.drawNodeBadge(
                context: &context,
                center: CGPoint(x: rightX - 58, y: cy),
                text: "\(bucket.index)",
                theme: theme,
                accent: bucket.state == .active
            )
        }

        let keyTopY = size.height * 0.28
        let keyStepY = keys.count > 1 ? (size.height * 0.44) / CGFloat(keys.count - 1) : 0
        for (i, key) in keys.enumerated() {
            let ky = keys.count == 1 ? size.height * 0.5 : keyTopY + CGFloat(i) * keyStepY
            let kPt = CGPoint(x: leftX, y: ky)
            let lineStart = CGPoint(x: kPt.x + 34, y: kPt.y)
            let prismEntry = CGPoint(x: midX - 28, y: size.height * 0.48)
            let prismExit = CGPoint(x: midX + 34, y: size.height * 0.48)

            var toPrism = Path()
            toPrism.move(to: lineStart)
            toPrism.addLine(to: key.active && rawT < 1.0 ? IsoAnim.lerpPoint(lineStart, prismEntry, min(1, smoothT * 1.4)) : prismEntry)
            context.stroke(toPrism, with: .color(key.active ? theme.accent : theme.isoEdgeInactive), lineWidth: key.active ? 2.2 : 1.2)

            if key.active {
                IsoRenderer.drawTravelingPulse(context: &context, from: lineStart, to: prismEntry, time: time, color: theme.accentBright, speed: 0.85, phaseOffset: Double(i) * 0.3)
            }

            if let bCenter = bucketCenters[key.targetBucket] {
                let targetPt = CGPoint(x: bCenter.x - 36, y: bCenter.y)
                var toBucket = Path()
                toBucket.move(to: prismExit)
                toBucket.addLine(to: key.active && rawT < 1.0 ? IsoAnim.lerpPoint(prismExit, targetPt, smoothT) : targetPt)
                context.stroke(toBucket, with: .color(key.active ? theme.accent : theme.isoEdgeInactive.opacity(0.55)), lineWidth: key.active ? 2.2 : 1.2)

                if key.active {
                    IsoRenderer.drawTravelingPulse(context: &context, from: prismExit, to: targetPt, time: time, color: theme.accentBright, speed: 0.85, phaseOffset: Double(i) * 0.3 + 0.5)
                }
            }

            let hoverZ: CGFloat = key.active ? CGFloat(0.05 * sin(time * 2.8 + Double(i))) : 0.0
            let kProj = IsoProjector(origin: CGPoint(x: kPt.x, y: kPt.y + 8), scale: scale * 0.85)
            IsoRenderer.drawStyledBlock(
                context: &context, proj: kProj,
                x: -0.95, y: -0.55, z: hoverZ,
                dx: 1.9, dy: 1.0, dz: 0.78,
                state: key.active ? .active : .normal,
                theme: theme,
                leftLabel: key.label
            )
        }
    }

    // MARK: - 9. Isometric Interval Timeline

    private func renderIntervalTimeline(
        context: inout GraphicsContext,
        size: CGSize,
        intervals: [IsoIntervalBar],
        maxTick: Int,
        sweepX: Double?,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        let prevTimeline: (intervals: [IsoIntervalBar], sweepX: Double?)? = {
            if case let .intervalTimeline(pi, _, ps) = prev { return (pi, ps) }
            return nil
        }()
        let springT = IsoAnim.springOut(rawT)

        let lanes = max(1, (intervals.map(\.lane).max() ?? 0) + 1)
        let boardW: CGFloat = 8.4
        let boardD: CGFloat = CGFloat(lanes) * 1.15 + 0.8
        let fitScale = min(size.width / ((boardW + boardD) * 1.12), size.height / ((boardW + boardD) * 0.72 + 2.0))
        let scale = max(18, min(fitScale, 32))

        let proj = IsoProjector(origin: CGPoint(x: size.width * 0.50, y: size.height * 0.50), scale: scale)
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

        let ticks = max(2, maxTick)
        for t in 0...ticks {
            let xPos = ox + 0.4 + (CGFloat(t) / CGFloat(ticks)) * (boardW - 0.8)
            let p = proj.project(x: xPos, y: oy + boardD, z: slabH * 0.45)
            let txt = Text("\(t)")
                .font(.system(size: max(9, scale * 0.34), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.75))
            context.draw(txt, at: p, anchor: .center)
        }

        // Smoothly gliding sweep line with animated marching dashes
        if let sweepX {
            let startSweep = prevTimeline?.sweepX ?? sweepX
            let interpSweep = IsoAnim.lerp(CGFloat(startSweep), CGFloat(sweepX), springT)
            let sx = ox + 0.4 + (interpSweep / CGFloat(ticks)) * (boardW - 0.8)
            let a = proj.project(x: sx, y: oy, z: slabH + 0.04)
            let b = proj.project(x: sx, y: oy + boardD, z: slabH + 0.04)
            var sweep = Path()
            sweep.move(to: a); sweep.addLine(to: b)
            context.stroke(
                sweep,
                with: .color(theme.accent),
                style: StrokeStyle(lineWidth: 2.2, dash: [6, 4], dashPhase: -CGFloat(time * 22))
            )
        }

        // Morphing interval blocks
        for (idx, bar) in intervals.sorted(by: { $0.lane < $1.lane }).enumerated() {
            let oldBar = (prevTimeline != nil && idx < prevTimeline!.intervals.count) ? prevTimeline!.intervals[idx] : nil
            let startVal = oldBar != nil ? IsoAnim.lerp(CGFloat(oldBar!.start), CGFloat(bar.start), springT) : CGFloat(bar.start)
            let endVal = oldBar != nil ? IsoAnim.lerp(CGFloat(oldBar!.end), CGFloat(bar.end), springT) : CGFloat(bar.end)

            let x0 = ox + 0.4 + (startVal / CGFloat(ticks)) * (boardW - 0.8)
            let x1 = ox + 0.4 + (endVal / CGFloat(ticks)) * (boardW - 0.8)
            let y0 = oy + 0.45 + CGFloat(bar.lane) * 1.12
            let hoverZ: CGFloat = bar.state == .active ? CGFloat(0.06 + 0.04 * sin(time * 2.8 + Double(idx))) : 0.0

            IsoRenderer.drawStyledBlock(
                context: &context, proj: proj,
                x: x0, y: y0, z: slabH + hoverZ,
                dx: max(0.45, x1 - x0), dy: 0.82, dz: 0.65,
                state: bar.state,
                theme: theme,
                leftLabel: bar.label
            )
        }
    }

    // MARK: - 10. 3D Isometric Bit Switches

    private func renderBitSwitches(
        context: inout GraphicsContext,
        size: CGSize,
        rows: [IsoBitRow],
        opLabel: String?,
        resultLabel: String?,
        prev: IsometricSceneSpec?,
        rawT: Double,
        time: Double
    ) {
        let prevRows: [IsoBitRow]? = {
            if case let .bitSwitches(pr, _, _) = prev { return pr }
            return nil
        }()
        let springT = IsoAnim.springOut(rawT)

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

        for c in 0..<bitCount {
            let power = 1 << (bitCount - 1 - c)
            let pt = proj.project(x: ox + 0.35 + (CGFloat(c) + 0.45) * cellStep, y: oy + boardD, z: slabH * 0.45)
            let txt = Text("\(power)")
                .font(.system(size: max(8.5, scale * 0.32), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.75))
            context.draw(txt, at: pt, anchor: .center)
        }

        // Physical mechanical bit-switch flip animation (0 <-> 1 height interpolation)
        for (r, row) in rows.enumerated() {
            let cy = oy + 0.4 + CGFloat(r) * 1.45
            let oldRow = (prevRows != nil && r < prevRows!.count) ? prevRows![r] : nil

            for (c, bit) in row.bits.enumerated() {
                let cx = ox + 0.35 + CGFloat(c) * cellStep
                let isHighlighted = c < row.highlightMask.count && row.highlightMask[c]
                let state: IsoBlockState = bit == 1 ? (isHighlighted ? .active : .normal) : (isHighlighted ? .warning : .dimmed)

                let targetH: CGFloat = bit == 1 ? 0.92 : 0.28
                let oldBit = (oldRow != nil && c < oldRow!.bits.count) ? oldRow!.bits[c] : bit
                let startH: CGFloat = oldBit == 1 ? 0.92 : 0.28
                let height = max(0.20, IsoAnim.lerp(startH, targetH, springT))
                let hoverZ: CGFloat = (bit == 1 && isHighlighted) ? CGFloat(0.035 * sin(time * 3.0 + Double(c))) : 0.0

                IsoRenderer.drawStyledBlock(
                    context: &context, proj: proj,
                    x: cx, y: cy, z: slabH + hoverZ,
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
            let bob = CGFloat(sin(time * 2.4) * 2.5)
            IsoRenderer.drawCallout(
                context: &context,
                anchor: anchor,
                pillCenter: CGPoint(x: anchor.x, y: anchor.y - 42 + bob),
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
