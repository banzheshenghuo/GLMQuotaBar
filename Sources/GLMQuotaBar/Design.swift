import SwiftUI
import AppKit

// MARK: - 调色板（DESIGN.md §2，浅色/深色双套，跟随系统外观）

enum Palette {
    static let canvas = Color(light: "#FAFAFA", dark: "#18181B")
    static let surfaceFlat = Color(light: "#F4F4F5", dark: "#27272A")
    static let ink = Color(light: "#27272A", dark: "#F4F4F5")
    static let steel = Color(light: "#71717A", dark: "#A1A1AA")
    static let whisper = Color(light: "#E4E4E7", dark: "#3F3F46")
    static let teal = Color(light: "#14B8A6", dark: "#5EEAD4")
    static let softBlue = Color(light: "#4A97DD", dark: "#7FB8EE")
    static let softAmber = Color(light: "#B45309", dark: "#FBBF24")
    static let softRed = Color(light: "#B91C1C", dark: "#F87171")

    /// 用量预警色：≥90% Soft Red，≥70% Soft Amber，其余用行配色
    static func usageLevel(_ pct: Double, base: Color) -> Color {
        pct >= 90 ? softRed : (pct >= 70 ? softAmber : base)
    }
}

// MARK: - 动态颜色

extension Color {
    init(light: String, dark: String) {
        self.init(NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
            return NSColor(hex: isDark ? dark : light)
        })
    }
}

extension NSColor {
    convenience init(hex: String) {
        var value: UInt64 = 0
        Scanner(string: String(hex.dropFirst())).scanHexInt64(&value)
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            alpha: 1
        )
    }
}

// MARK: - 扁平进度条（DESIGN.md §4：双层胶囊，无高光无阴影）

struct FlatProgressBar: View {
    let percentage: Double
    var baseColor: Color
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.surfaceFlat)
                Capsule().fill(Palette.usageLevel(percentage, base: baseColor))
                    .frame(width: fillWidth(in: geo.size.width))
            }
        }
        .frame(height: height)
        .animation(.easeInOut(duration: 0.3), value: percentage)
    }

    private func fillWidth(in width: CGFloat) -> CGFloat {
        max(0, min(percentage, 100)) / 100 * width
    }
}
