import SwiftUI

struct MenuView: View {
    @ObservedObject var service: UsageService

    @State private var showSettings = false
    @State private var keyInput = ""
    @FocusState private var keyFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                if showSettings {
                    settings
                        .transition(settingsTransition)
                } else {
                    content
                        .transition(contentTransition)
                }
            }
            Divider().overlay(Palette.whisper)
            HStack(spacing: 12) {
                flatButton("刷新", color: Palette.steel) { service.refreshNow() }
                Spacer()
                flatButton(showSettings ? "完成" : "设置", color: Palette.steel) {
                    keyInput = ""
                    showSettings.toggle()
                }
                flatButton("退出", color: Palette.steel) { NSApp.terminate(nil) }
            }
        }
        .padding(12)
        .frame(width: 280)
        .animation(.easeInOut(duration: 0.2), value: showSettings)
        .onAppear { service.start() }
    }

    // MARK: - 主面板

    @ViewBuilder
    private var content: some View {
        switch service.state {
        case .noKey:
            Text("尚未配置 API Key，请点击「设置」")
                .font(.callout)
                .foregroundStyle(Palette.steel)
        case .loading:
            placeholderRows
        case .failed(let message):
            VStack(alignment: .leading, spacing: 4) {
                Text("获取失败")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Palette.softRed)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(Palette.steel)
                    .lineLimit(3)
            }
        case .loaded(let snapshot):
            VStack(alignment: .leading, spacing: 10) {
                usageRow(title: "Token 额度（5 小时窗口）", percentage: snapshot.fiveHourPercentage, resetTime: snapshot.fiveHourResetTime, baseColor: Palette.softBlue)
                usageRow(title: "Token 额度（周限额）", percentage: snapshot.weeklyPercentage, resetTime: snapshot.weeklyResetTime, baseColor: Palette.teal)
                Text("更新于 \(snapshot.fetchedAt.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(Palette.steel)
            }
        }
    }

    private func usageRow(title: String, percentage: Double?, resetTime: Date?, baseColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                Spacer()
                if let pct = percentage {
                    Text("\(Int(pct.rounded()))%")
                        .font(.callout.weight(.bold).monospacedDigit())
                        .foregroundStyle(Palette.usageLevel(pct, base: baseColor))
                } else {
                    Text("--")
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(Palette.steel)
                }
            }
            FlatProgressBar(percentage: percentage ?? 0, baseColor: baseColor)
            if let reset = resetTime {
                Text("重置于 \(reset.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(Palette.steel)
            }
        }
    }

    /// 加载占位：保持与真实内容一致的布局尺寸（DESIGN.md §4）
    private var placeholderRows: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(0..<2, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 4) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Palette.surfaceFlat)
                        .frame(width: 150, height: 12)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Palette.surfaceFlat)
                        .frame(height: 6)
                }
            }
            Text("加载中…")
                .font(.caption)
                .foregroundStyle(Palette.steel)
        }
    }

    // MARK: - 设置面板

    private var settings: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("API Key")
                .font(.callout.weight(.semibold))
                .foregroundStyle(Palette.ink)
            SecureField("智谱 API Key", text: $keyInput)
                .textFieldStyle(.plain)
                .font(.callout.monospacedDigit())
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Palette.surfaceFlat)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(
                            keyFieldFocused ? Palette.teal : Palette.whisper,
                            lineWidth: 1
                        )
                )
                .focused($keyFieldFocused)

            Text("即 Claude Code 中配置的 ANTHROPIC_AUTH_TOKEN")
                .font(.caption)
                .foregroundStyle(Palette.steel)

            primaryButton("保存") {
                keyFieldFocused = false
                service.updateApiKey(keyInput)
                keyInput = ""
                showSettings = false
            }
            .disabled(keyInput.trimmingCharacters(in: .whitespaces).isEmpty)

            if case .loaded = service.state {
                flatButton("清除已保存的 Key", color: Palette.softRed) {
                    service.removeApiKey()
                }
            }

            Divider().overlay(Palette.whisper)
            Picker("刷新间隔", selection: $service.refreshMinutes) {
                ForEach([1, 5, 10, 30, 60], id: \.self) { m in
                    Text("\(m) 分钟").tag(m)
                }
            }
            .labelsHidden()
        }
    }

    // MARK: - 扁平按钮（DESIGN.md §4：无描边无阴影）

    private func flatButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.callout)
                .foregroundStyle(color)
        }
        .buttonStyle(.plain)
    }

    /// 主操作：teal 色块按钮，按下加深而非位移
    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Palette.teal)
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Palette.teal.opacity(0.12))
                )
        }
        .buttonStyle(.plain)
        .disabledOpacity()
    }

    private var settingsTransition: AnyTransition {
        .opacity.combined(with: .offset(x: 4))
    }

    private var contentTransition: AnyTransition {
        .opacity.combined(with: .offset(x: -4))
    }
}

extension View {
    /// 禁用时降低透明度（替代系统禁用样式）
    func disabledOpacity() -> some View {
        modifier(DisabledOpacity())
    }
}

private struct DisabledOpacity: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled
    func body(content: Content) -> some View {
        content.opacity(isEnabled ? 1 : 0.4)
    }
}
