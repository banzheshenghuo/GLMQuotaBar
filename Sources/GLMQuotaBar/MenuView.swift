import SwiftUI

struct MenuView: View {
    @ObservedObject var service: UsageService

    @State private var showSettings = false
    @State private var keyInput = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if showSettings {
                settings
            } else {
                content
            }
            Divider()
            HStack {
                Button("刷新") { service.refreshNow() }
                Spacer()
                Button(showSettings ? "完成" : "设置") {
                    keyInput = ""
                    showSettings.toggle()
                }
                Button("退出") { NSApp.terminate(nil) }
            }
        }
        .padding(12)
        .frame(width: 280)
        .onAppear { service.start() }
    }

    // MARK: - 主面板

    @ViewBuilder
    private var content: some View {
        switch service.state {
        case .noKey:
            Text("尚未配置 API Key，请点击「设置」")
                .font(.callout)
                .foregroundStyle(.secondary)
        case .loading:
            HStack {
                ProgressView().controlSize(.small)
                Text("加载中…").font(.callout).foregroundStyle(.secondary)
            }
        case .failed(let message):
            VStack(alignment: .leading, spacing: 4) {
                Text("获取失败").font(.headline)
                Text(message).font(.caption).foregroundStyle(.secondary).lineLimit(3)
            }
        case .loaded(let snapshot):
            usageRow(title: "Token 额度（5 小时窗口）", percentage: snapshot.fiveHourPercentage, resetTime: snapshot.fiveHourResetTime)
            usageRow(title: "Token 额度（周限额）", percentage: snapshot.weeklyPercentage, resetTime: snapshot.weeklyResetTime)
            Text("更新于 \(snapshot.fetchedAt.formatted(date: .omitted, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func usageRow(title: String, percentage: Double?, resetTime: Date?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.callout)
                Spacer()
                if let pct = percentage {
                    Text("\(Int(pct.rounded()))%")
                        .font(.callout.monospacedDigit().bold())
                        .foregroundStyle(pct >= 90 ? .red : (pct >= 70 ? .orange : .primary))
                } else {
                    Text("--").font(.callout).foregroundStyle(.secondary)
                }
            }
            ProgressView(value: min(percentage ?? 0, 100), total: 100)
            if let reset = resetTime {
                Text("重置于 \(reset.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    // MARK: - 设置面板

    private var settings: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("API Key").font(.headline)
            SecureField("智谱 API Key", text: $keyInput)
                .textFieldStyle(.roundedBorder)
            Text("即 Claude Code 中配置的 ANTHROPIC_AUTH_TOKEN")
                .font(.caption).foregroundStyle(.secondary)
            Button("保存") {
                service.updateApiKey(keyInput)
                keyInput = ""
                showSettings = false
            }
            .disabled(keyInput.trimmingCharacters(in: .whitespaces).isEmpty)

            if case .loaded = service.state {
                Button("清除已保存的 Key", role: .destructive) {
                    service.removeApiKey()
                }
            }

            Divider()
            Picker("刷新间隔", selection: $service.refreshMinutes) {
                ForEach([1, 5, 10, 30, 60], id: \.self) { m in
                    Text("\(m) 分钟").tag(m)
                }
            }
        }
    }
}
