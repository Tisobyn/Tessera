import SwiftUI

// MARK: - 2.5D Isometric Coordinate Projection

struct IsoProjector {
    let origin: CGPoint
    let scale: CGFloat

    static let cos30: CGFloat = 0.8660254
    static let sin30: CGFloat = 0.5

    func project(x: CGFloat, y: CGFloat, z: CGFloat = 0) -> CGPoint {
        let sx = origin.x + (x - y) * Self.cos30 * scale
        let sy = origin.y + (x + y) * Self.sin30 * scale - z * scale
        return CGPoint(x: sx, y: sy)
    }
}

// MARK: - Animation Easing & Interpolation Helpers

enum IsoAnim {
    static func clamp(_ x: Double, _ lo: Double = 0, _ hi: Double = 1) -> Double {
        min(hi, max(lo, x))
    }

    static func easeOutCubic(_ t: Double) -> CGFloat {
        let u = 1.0 - clamp(t)
        return CGFloat(1.0 - u * u * u)
    }

    static func easeInOutCubic(_ t: Double) -> CGFloat {
        let x = clamp(t)
        return CGFloat(x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2)
    }

    /// Snappy spring ease-out with subtle tactile overshoot (settles cleanly at 1.0)
    static func springOut(_ t: Double) -> CGFloat {
        let x = clamp(t)
        if x >= 1.0 { return 1.0 }
        if x <= 0.0 { return 0.0 }
        let decay = exp(-7.2 * x)
        let osc = cos(9.5 * x)
        return CGFloat(1.0 - decay * osc)
    }

    /// Staggered local progress [0, 1] for index `i` out of `total`
    static func staggered(_ t: Double, index: Int, maxDelay: Double = 0.42, span: Double = 0.58) -> Double {
        let delay = min(maxDelay, Double(index) * 0.032)
        return clamp((t - delay) / max(0.15, span))
    }

    static func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat {
        a + (b - a) * t
    }

    static func lerpPoint(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    static func quadBezierPoint(p0: CGPoint, control: CGPoint, p1: CGPoint, t: CGFloat) -> CGPoint {
        let u = 1 - t
        let x = u * u * p0.x + 2 * u * t * control.x + t * t * p1.x
        let y = u * u * p0.y + 2 * u * t * control.y + t * t * p1.y
        return CGPoint(x: x, y: y)
    }
}

// MARK: - Core 2.5D Tessera Architectural Rendering Primitives

enum IsoRenderer {

    // Architectural blueprint isometric dot-matrix + subtle breathing radial cyan aura
    static func drawIsometricGrid(
        context: inout GraphicsContext,
        size: CGSize,
        theme: TesseraTheme,
        spacing: CGFloat = 38,
        time: Double = 0
    ) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let breath = 0.5 + 0.5 * sin(time * 1.35)

        // Subtle ambient center glow
        let aura = Gradient(stops: [
            .init(color: theme.accent.opacity(theme.isDark ? (0.07 + 0.03 * breath) : (0.045 + 0.02 * breath)), location: 0.0),
            .init(color: theme.secondaryAccent.opacity(theme.isDark ? 0.035 : 0.02), location: 0.45),
            .init(color: Color.clear, location: 0.85)
        ])
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .radialGradient(aura, center: center, startRadius: 10, endRadius: max(size.width, size.height) * 0.58)
        )

        // Fine isometric blueprint grid + vertex dots
        let dx = spacing * IsoProjector.cos30
        let dy = spacing * IsoProjector.sin30
        let cols = Int(size.width / dx) + 2
        let rows = Int(size.height / dy) + 2

        var gridLines = Path()
        var dots = Path()

        let diag = hypot(size.width, size.height)
        let lineCount = Int(diag / spacing) + 3
        for i in -lineCount...lineCount {
            let fi = CGFloat(i)
            let p1 = CGPoint(x: center.x - diag, y: center.y + fi * spacing - diag * (dy / dx))
            let p2 = CGPoint(x: center.x + diag, y: center.y + fi * spacing + diag * (dy / dx))
            gridLines.move(to: p1)
            gridLines.addLine(to: p2)

            let q1 = CGPoint(x: center.x - diag, y: center.y + fi * spacing + diag * (dy / dx))
            let q2 = CGPoint(x: center.x + diag, y: center.y + fi * spacing - diag * (dy / dx))
            gridLines.move(to: q1)
            gridLines.addLine(to: q2)
        }
        context.stroke(gridLines, with: .color(theme.isoGridLine), lineWidth: 0.65)

        // Precision isometric vertex dots
        for r in -rows...rows {
            for c in -cols...cols {
                let x = center.x + CGFloat(c) * dx
                let y = center.y + CGFloat(r) * (dy * 2) + (c % 2 == 0 ? 0 : dy)
                if x >= 12 && x <= size.width - 12 && y >= 12 && y <= size.height - 12 {
                    dots.addEllipse(in: CGRect(x: x - 1.1, y: y - 1.1, width: 2.2, height: 2.2))
                }
            }
        }
        context.fill(dots, with: .color(theme.isoGridDot))

        // Edge vignette for crisp framing
        let vignette = Gradient(stops: [
            .init(color: theme.canvasBackground.opacity(0.0), location: 0.42),
            .init(color: theme.canvasBackground.opacity(0.60), location: 0.82),
            .init(color: theme.canvasBackground.opacity(0.95), location: 1.0)
        ])
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .radialGradient(vignette, center: center, startRadius: 10, endRadius: max(size.width, size.height) * 0.64)
        )
    }

    // Draws an architectural extruded 3D isometric tile/block with vertical right-face fluting and top specular edge glint
    static func drawIsoBox(
        context: inout GraphicsContext,
        proj: IsoProjector,
        x: CGFloat, y: CGFloat, z: CGFloat,
        dx: CGFloat, dy: CGFloat, dz: CGFloat,
        topColor: Color,
        leftColor: Color,
        rightBaseColor: Color,
        fluteColor: Color?,
        strokeColor: Color,
        glintColor: Color? = nil,
        opacity: Double = 1.0,
        dashedTopInset: Bool = false,
        leftFaceLabel: String? = nil,
        leftLabelColor: Color = .white,
        topFaceLabel: String? = nil,
        topLabelColor: Color = .black
    ) {
        let t0 = proj.project(x: x, y: y, z: z + dz)
        let t1 = proj.project(x: x + dx, y: y, z: z + dz)
        let t2 = proj.project(x: x + dx, y: y + dy, z: z + dz)
        let t3 = proj.project(x: x, y: y + dy, z: z + dz)

        let b1 = proj.project(x: x + dx, y: y, z: z)
        let b2 = proj.project(x: x + dx, y: y + dy, z: z)
        let b3 = proj.project(x: x, y: y + dy, z: z)

        var leftPath = Path()
        leftPath.move(to: t3); leftPath.addLine(to: t2); leftPath.addLine(to: b2); leftPath.addLine(to: b3); leftPath.closeSubpath()

        var rightPath = Path()
        rightPath.move(to: t2); rightPath.addLine(to: t1); rightPath.addLine(to: b1); rightPath.addLine(to: b2); rightPath.closeSubpath()

        var topPath = Path()
        topPath.move(to: t0); topPath.addLine(to: t1); topPath.addLine(to: t2); topPath.addLine(to: t3); topPath.closeSubpath()

        context.drawLayer { layer in
            layer.opacity = opacity

            // Left face
            layer.fill(leftPath, with: .color(leftColor))

            // Right face + Tessera vertical architectural fluting ribs
            layer.fill(rightPath, with: .color(rightBaseColor))
            if let fluteColor {
                layer.drawLayer { fluteLayer in
                    fluteLayer.clip(to: rightPath)
                    let bounds = rightPath.boundingRect
                    var ribs = Path()
                    let step: CGFloat = 5.2
                    var rx = bounds.minX + 3.0
                    while rx < bounds.maxX {
                        ribs.move(to: CGPoint(x: rx, y: bounds.minY - 2))
                        ribs.addLine(to: CGPoint(x: rx, y: bounds.maxY + 2))
                        rx += step
                    }
                    fluteLayer.stroke(ribs, with: .color(fluteColor), lineWidth: 1.5)
                }
            }

            // Top face
            layer.fill(topPath, with: .color(topColor))

            // Subtle specular highlight along top-front bevel edge
            if let glintColor {
                var glint = Path()
                glint.move(to: t3)
                glint.addLine(to: t2)
                glint.addLine(to: t1)
                layer.stroke(glint, with: .color(glintColor), lineWidth: 1.15)
            }

            if dashedTopInset {
                let inset: CGFloat = 0.09
                let i0 = proj.project(x: x + dx * inset, y: y + dy * inset, z: z + dz)
                let i1 = proj.project(x: x + dx * (1 - inset), y: y + dy * inset, z: z + dz)
                let i2 = proj.project(x: x + dx * (1 - inset), y: y + dy * (1 - inset), z: z + dz)
                let i3 = proj.project(x: x + dx * inset, y: y + dy * (1 - inset), z: z + dz)
                var dashPath = Path()
                dashPath.move(to: i0); dashPath.addLine(to: i1); dashPath.addLine(to: i2); dashPath.addLine(to: i3); dashPath.closeSubpath()
                layer.stroke(dashPath, with: .color(strokeColor.opacity(0.30)), style: StrokeStyle(lineWidth: 0.9, dash: [3, 3]))
            }

            let outlineStyle = StrokeStyle(lineWidth: 1.0, lineJoin: .round)
            layer.stroke(leftPath, with: .color(strokeColor), style: outlineStyle)
            layer.stroke(rightPath, with: .color(strokeColor), style: outlineStyle)
            layer.stroke(topPath, with: .color(strokeColor), style: outlineStyle)

            if let leftFaceLabel, !leftFaceLabel.isEmpty {
                let cx = (t3.x + t2.x + b2.x + b3.x) / 4
                let cy = (t3.y + t2.y + b2.y + b3.y) / 4
                let fontSize = max(9.5, min(14.5, proj.scale * min(dx, dz) * 0.42))
                let text = Text(leftFaceLabel)
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(leftLabelColor)
                layer.drawLayer { textLayer in
                    textLayer.translateBy(x: cx, y: cy)
                    textLayer.concatenate(CGAffineTransform(a: 1, b: 0.48, c: 0, d: 1, tx: 0, ty: 0))
                    textLayer.draw(text, at: .zero, anchor: .center)
                }
            }

            if let topFaceLabel, !topFaceLabel.isEmpty {
                let cx = (t0.x + t1.x + t2.x + t3.x) / 4
                let cy = (t0.y + t1.y + t2.y + t3.y) / 4
                let fontSize = max(9.5, min(14, proj.scale * min(dx, dy) * 0.42))
                let text = Text(topFaceLabel)
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(topLabelColor)
                layer.draw(text, at: CGPoint(x: cx, y: cy), anchor: .center)
            }
        }
    }

    // Styles an IsoBlockState using Tessera's Teal / Indigo / Frost palette
    static func drawStyledBlock(
        context: inout GraphicsContext,
        proj: IsoProjector,
        x: CGFloat, y: CGFloat, z: CGFloat,
        dx: CGFloat, dy: CGFloat, dz: CGFloat,
        state: IsoBlockState,
        theme: TesseraTheme,
        leftLabel: String? = nil,
        topLabel: String? = nil,
        darkLeftFace: Bool = false,
        opacityMultiplier: Double = 1.0
    ) {
        let topColor: Color
        let leftColor: Color
        let rightBase: Color
        let flute: Color?
        let opacity: Double
        let leftTextColor: Color
        let topTextColor: Color

        switch state {
        case .normal:
            topColor = theme.isoTopLight
            leftColor = darkLeftFace ? theme.isoLeftDark : theme.isoLeftLight
            rightBase = theme.isoRightBase
            flute = theme.isoFluteLight
            opacity = 1.0
            leftTextColor = darkLeftFace ? .white : Color(hex: 0x0F172A)
            topTextColor = Color(hex: 0x0F172A)
        case .active:
            topColor = theme.isoTopAccent
            leftColor = darkLeftFace ? theme.isoLeftDark : theme.isoLeftAccent
            rightBase = theme.isoRightAccent
            flute = theme.isoFluteAccent
            opacity = 1.0
            leftTextColor = .white
            topTextColor = .white
        case .done:
            topColor = theme.isoTopDone
            leftColor = theme.isoLeftDone
            rightBase = theme.isoRightDone
            flute = Color(hex: 0xA5B4FC).opacity(0.45)
            opacity = 0.96
            leftTextColor = .white
            topTextColor = .white
        case .dimmed:
            topColor = theme.isoTopMuted
            leftColor = theme.isoLeftMuted
            rightBase = theme.isoRightMuted
            flute = theme.isoFluteMuted
            opacity = 0.58
            leftTextColor = theme.isDark ? Color(hex: 0x94A3B8) : Color(hex: 0x475569)
            topTextColor = theme.isDark ? Color(hex: 0xCBD5E1) : Color(hex: 0x334155)
        case .empty:
            topColor = theme.isoTopRecessed
            leftColor = theme.isoLeftMuted
            rightBase = theme.isoRightMuted
            flute = nil
            opacity = 0.65
            leftTextColor = theme.textMuted
            topTextColor = theme.textMuted
        case .warning:
            topColor = Color(hex: 0xF59E0B)
            leftColor = Color(hex: 0xB45309)
            rightBase = Color(hex: 0x92400E)
            flute = Color(hex: 0xFCD34D).opacity(0.45)
            opacity = 1.0
            leftTextColor = .white
            topTextColor = .white
        }

        drawIsoBox(
            context: &context,
            proj: proj,
            x: x, y: y, z: z,
            dx: dx, dy: dy, dz: dz,
            topColor: topColor,
            leftColor: leftColor,
            rightBaseColor: rightBase,
            fluteColor: flute,
            strokeColor: theme.isoStroke,
            glintColor: state == .dimmed || state == .empty ? nil : theme.isoTopGlint,
            opacity: opacity * opacityMultiplier,
            leftFaceLabel: leftLabel,
            leftLabelColor: leftTextColor,
            topFaceLabel: topLabel,
            topLabelColor: topTextColor
        )
    }

    // Floating architectural callout capsule connected to an anchor dot
    static func drawCallout(
        context: inout GraphicsContext,
        anchor: CGPoint,
        pillCenter: CGPoint,
        text: String,
        theme: TesseraTheme,
        accent: Bool = false,
        opacity: Double = 1.0
    ) {
        context.drawLayer { layer in
            layer.opacity = opacity
            let lineColor = accent ? theme.accentBright : (theme.isDark ? Color(hex: 0x64748B) : Color(hex: 0x475569))

            var line = Path()
            line.move(to: anchor)
            line.addLine(to: pillCenter)
            layer.stroke(line, with: .color(lineColor), lineWidth: 1.05)

            let dotRect = CGRect(x: anchor.x - 2.8, y: anchor.y - 2.8, width: 5.6, height: 5.6)
            layer.fill(Path(ellipseIn: dotRect), with: .color(accent ? theme.accentBright : Color.white))
            layer.stroke(Path(ellipseIn: dotRect), with: .color(theme.isoStroke), lineWidth: 0.9)

            let charW: CGFloat = 7.0
            let pillW = max(46, CGFloat(text.count) * charW + 20)
            let pillH: CGFloat = 24
            let pillRect = CGRect(x: pillCenter.x - pillW / 2, y: pillCenter.y - pillH / 2, width: pillW, height: pillH)
            let pillPath = Path(roundedRect: pillRect, cornerRadius: 12)

            layer.fill(pillPath, with: .color(accent ? theme.accent : theme.isoCalloutBg))
            layer.stroke(
                pillPath,
                with: .color(accent ? theme.accentBright : theme.isoCalloutBorder),
                lineWidth: 1.0
            )

            let label = Text(text)
                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white)
            layer.draw(label, at: pillCenter, anchor: .center)
        }
    }

    // Floating badge perched above graph/tree nodes
    static func drawNodeBadge(
        context: inout GraphicsContext,
        center: CGPoint,
        text: String,
        theme: TesseraTheme,
        accent: Bool,
        opacity: Double = 1.0
    ) {
        context.drawLayer { layer in
            layer.opacity = opacity
            let w = max(24, CGFloat(text.count) * 7.2 + 12)
            let h: CGFloat = 21
            let rect = CGRect(x: center.x - w / 2, y: center.y - h / 2, width: w, height: h)
            let path = Path(roundedRect: rect, cornerRadius: 10.5)

            layer.fill(path, with: .color(accent ? theme.accent : theme.isoCalloutBg))
            layer.stroke(
                path,
                with: .color(accent ? theme.accentBright : theme.isoCalloutBorder),
                lineWidth: 1.0
            )

            let label = Text(text)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(Color.white)
            layer.draw(label, at: center, anchor: .center)
        }
    }

    static func drawShadow(
        context: inout GraphicsContext,
        proj: IsoProjector,
        x: CGFloat, y: CGFloat,
        dx: CGFloat, dy: CGFloat,
        scaleFactor: CGFloat = 1.0,
        opacity: Double = 0.24
    ) {
        let c = proj.project(x: x + dx / 2, y: y + dy / 2, z: 0)
        let w = (dx + dy) * proj.scale * 0.65 * scaleFactor
        let h = w * 0.45
        let rect = CGRect(x: c.x - w / 2, y: c.y - h / 2, width: w, height: h)
        context.fill(Path(ellipseIn: rect), with: .color(Color.black.opacity(opacity)))
    }

    // Animated glowing energy pulse sliding along an active edge or curved link
    static func drawTravelingPulse(
        context: inout GraphicsContext,
        from: CGPoint,
        to: CGPoint,
        control: CGPoint? = nil,
        time: Double,
        color: Color,
        speed: Double = 0.65,
        phaseOffset: Double = 0
    ) {
        let raw = (time * speed + phaseOffset).truncatingRemainder(dividingBy: 1.0)
        let t = CGFloat(raw < 0 ? raw + 1.0 : raw)
        let pt: CGPoint
        if let control {
            pt = IsoAnim.quadBezierPoint(p0: from, control: control, p1: to, t: t)
        } else {
            pt = IsoAnim.lerpPoint(from, to, t)
        }
        let fade = sin(Double(t) * .pi)
        let haloR: CGFloat = 8.5
        let haloRect = CGRect(x: pt.x - haloR, y: pt.y - haloR, width: haloR * 2, height: haloR * 2)
        context.fill(Path(ellipseIn: haloRect), with: .color(color.opacity(0.32 * fade)))

        let coreR: CGFloat = 3.2
        let coreRect = CGRect(x: pt.x - coreR, y: pt.y - coreR, width: coreR * 2, height: coreR * 2)
        context.fill(Path(ellipseIn: coreRect), with: .color(Color.white.opacity(0.95 * fade)))
    }

    // Expanding radar ripple ring for active focal points
    static func drawRadarRipple(
        context: inout GraphicsContext,
        center: CGPoint,
        time: Double,
        color: Color,
        maxRadius: CGFloat = 18
    ) {
        let phase = (time * 0.85).truncatingRemainder(dividingBy: 1.0)
        let r = 4.5 + CGFloat(phase) * maxRadius
        let alpha = (1.0 - phase) * 0.65
        let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
        context.stroke(Path(ellipseIn: rect), with: .color(color.opacity(alpha)), lineWidth: 1.4)
    }
}

// MARK: - Original Tessera Chapter Emblem

struct ChapterEmblemView: View {
    let kind: ChapterEmblemKind
    let theme: TesseraTheme

    var body: some View {
        Canvas { context, size in
            let proj = IsoProjector(
                origin: CGPoint(x: size.width * 0.52, y: size.height * 0.50),
                scale: 8.6
            )
            switch kind {
            case .stairs, .chessGrid, .hardCube:
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -1.8, y: 0.4, z: 0, dx: 1.2, dy: 1.4, dz: 0.65, state: .normal, theme: theme, darkLeftFace: true)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -0.6, y: 0.4, z: 0, dx: 1.2, dy: 1.4, dz: 1.35, state: .done, theme: theme)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: 0.6, y: 0.4, z: 0, dx: 1.2, dy: 1.4, dz: 2.05, state: .active, theme: theme)
            case .arrayRail, .sortSlope, .dpTable, .bitRow:
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -2.0, y: 0.2, z: 0, dx: 4.2, dy: 1.5, dz: 0.55, state: .normal, theme: theme, darkLeftFace: true)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -1.4, y: 0.45, z: 0.55, dx: 0.9, dy: 0.95, dz: 0.6, state: .active, theme: theme)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: 0.0, y: 0.45, z: 0.55, dx: 0.9, dy: 0.95, dz: 1.0, state: .done, theme: theme)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: 1.1, y: 0.45, z: 0.55, dx: 0.9, dy: 0.95, dz: 1.45, state: .normal, theme: theme)
            case .graphBridge, .linkedBlocks, .treeNodes, .heapPyramid:
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -1.8, y: 0.9, z: 0, dx: 1.2, dy: 1.2, dz: 1.0, state: .active, theme: theme)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: 0.4, y: -0.5, z: 0, dx: 1.2, dy: 1.2, dz: 1.0, state: .done, theme: theme)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: 0.6, y: 1.2, z: 0, dx: 1.2, dy: 1.2, dz: 1.0, state: .normal, theme: theme)
            case .stackTower, .hashPrism, .intervalBars:
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -0.7, y: 0.2, z: 0, dx: 1.7, dy: 1.5, dz: 0.65, state: .normal, theme: theme, darkLeftFace: true)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -0.7, y: 0.2, z: 0.72, dx: 1.7, dy: 1.5, dz: 0.65, state: .done, theme: theme)
                IsoRenderer.drawStyledBlock(context: &context, proj: proj, x: -0.7, y: 0.2, z: 1.44, dx: 1.7, dy: 1.5, dz: 0.65, state: .active, theme: theme)
            }
        }
        .frame(width: 66, height: 46)
    }
}
