import SwiftUI

struct TopBarView: View {
    @Bindable var state: AppState

    private var theme: TesseraTheme { state.theme }

    var body: some View {
        HStack(spacing: 14) {
            // Curriculum sidebar toggle
            Button {
                state.toggleDrawer()
            } label: {
                Image(systemName: "sidebar.leading")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(state.isDrawerOpen ? theme.accentBright : theme.textPrimary)
                    .frame(width: 34, height: 34)
                    .background(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(state.isDrawerOpen ? theme.accentSoftFill : theme.cardElevated)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .strokeBorder(state.isDrawerOpen ? theme.accent : theme.border, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .help("Toggle Curriculum (⌘\\)")

            // Original Tessera faceted cube brand mark
            Button {
                state.activeSection = .learn
            } label: {
                HStack(spacing: 9) {
                    TesseraBrandCubeIcon(theme: theme)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Tessera")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                        Text("ALGORITHMS IN 3D")
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .tracking(1.0)
                            .foregroundStyle(theme.accentBright)
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            // Centered segmented pill navigation bar
            HStack(spacing: 3) {
                ForEach(TopNavSection.allCases) { section in
                    navSegment(section)
                }
            }
            .padding(3)
            .background(
                Capsule()
                    .fill(theme.cardElevated)
            )
            .overlay(
                Capsule()
                    .strokeBorder(theme.border, lineWidth: 1)
            )

            Spacer(minLength: 8)

            // Spotlight-style search trigger
            Button {
                state.toggleSearch()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(theme.textSecondary)
                    Text("Search 86 lessons…")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(theme.textSecondary)
                        .lineLimit(1)
                    Spacer(minLength: 6)
                    Text("⌘K")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.textMuted)
                        .padding(.horizontal, 5.5)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(theme.cardBackground)
                        )
                }
                .padding(.horizontal, 11)
                .frame(width: 214, height: 34)
                .background(
                    Capsule()
                        .fill(theme.cardElevated)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(theme.border, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .help("Quick Search (⌘K)")

            // Theme toggle pill
            Button {
                state.toggleTheme()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: state.appearance.isDark ? "sun.max.fill" : "moon.stars.fill")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(theme.accentBright)
                    Text(state.appearance.isDark ? "Light" : "Dark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(theme.textPrimary)
                }
                .padding(.horizontal, 11)
                .frame(height: 34)
                .background(
                    Capsule()
                        .fill(theme.cardElevated)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(theme.border, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .help("Switch Appearance (⌘⇧L)")
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(theme.topBarBackground)
        .overlay(alignment: .bottom) {
            Rectangle().fill(theme.border).frame(height: 1)
        }
    }

    @ViewBuilder
    private func navSegment(_ section: TopNavSection) -> some View {
        let isActive = state.activeSection == section
        let icon: String = switch section {
        case .learn: "cube.transparent"
        case .practice: "sparkles"
        case .cheatsheets: "tablecells"
        case .challenges: "flag.checkered"
        case .progress: "chart.bar.xaxis"
        }

        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                state.activeSection = section
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11.5, weight: .semibold))
                Text(section.rawValue)
                    .font(.system(size: 12.5, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(isActive ? Color.white : theme.textSecondary)
            .padding(.horizontal, 12)
            .frame(height: 28)
            .background(
                Capsule()
                    .fill(isActive ? AnyShapeStyle(theme.accentButtonGradient) : AnyShapeStyle(Color.clear))
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Original Tessera 3D Faceted Cube Logo (Teal Top · Indigo Left · Sky Cyan Right)
struct TesseraBrandCubeIcon: View {
    let theme: TesseraTheme

    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let cy = size.height / 2
            let r = min(size.width, size.height) * 0.44
            let dx = r * 0.866
            let dy = r * 0.5

            let top = CGPoint(x: cx, y: cy - r)
            let upperRight = CGPoint(x: cx + dx, y: cy - dy)
            let lowerRight = CGPoint(x: cx + dx, y: cy + dy)
            let bottom = CGPoint(x: cx, y: cy + r)
            let lowerLeft = CGPoint(x: cx - dx, y: cy + dy)
            let upperLeft = CGPoint(x: cx - dx, y: cy - dy)
            let center = CGPoint(x: cx, y: cy)

            var topFace = Path()
            topFace.move(to: top); topFace.addLine(to: upperRight); topFace.addLine(to: center); topFace.addLine(to: upperLeft); topFace.closeSubpath()

            var leftFace = Path()
            leftFace.move(to: upperLeft); leftFace.addLine(to: center); leftFace.addLine(to: bottom); leftFace.addLine(to: lowerLeft); leftFace.closeSubpath()

            var rightFace = Path()
            rightFace.move(to: center); rightFace.addLine(to: upperRight); rightFace.addLine(to: lowerRight); rightFace.addLine(to: bottom); rightFace.closeSubpath()

            context.fill(topFace, with: .color(Color(hex: 0x2DD4BF)))
            context.fill(leftFace, with: .color(Color(hex: 0x6366F1)))
            context.fill(rightFace, with: .color(Color(hex: 0x0EA5E9)))

            // Precision inner Y ridge highlight
            var ridge = Path()
            ridge.move(to: upperLeft); ridge.addLine(to: center); ridge.addLine(to: upperRight)
            ridge.move(to: center); ridge.addLine(to: bottom)
            context.stroke(ridge, with: .color(Color.white.opacity(0.55)), lineWidth: 1.0)
        }
        .frame(width: 28, height: 28)
    }
}
