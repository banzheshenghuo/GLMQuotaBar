import Foundation
import Combine

struct UsageSnapshot {
    /// 5 小时窗口 Token 额度使用百分比（TOKENS_LIMIT, unit=3）
    var fiveHourPercentage: Double?
    var fiveHourResetTime: Date?
    /// 周 Token 额度使用百分比（TOKENS_LIMIT, unit=6）
    var weeklyPercentage: Double?
    var weeklyResetTime: Date?
    var fetchedAt: Date
}

enum UsageState {
    case noKey
    case loading
    case loaded(UsageSnapshot)
    case failed(String)
}

@MainActor
final class UsageService: ObservableObject {
    @Published private(set) var state: UsageState

    /// 刷新间隔（分钟），持久化到 UserDefaults
    @Published var refreshMinutes: Int {
        didSet { UserDefaults.standard.set(refreshMinutes, forKey: "refreshMinutes") }
    }

    private var refreshTask: Task<Void, Never>?
    private var hasKey: Bool

    // 国内版智谱开放平台
    private let baseURL = URL(string: "https://open.bigmodel.cn")!

    init() {
        let key = Keychain.loadApiKey()
        self.hasKey = (key != nil)
        self.state = key != nil ? .loading : .noKey
        let saved = UserDefaults.standard.integer(forKey: "refreshMinutes")
        self.refreshMinutes = saved > 0 ? saved : 5
    }

    func start() {
        refreshTask?.cancel()
        guard hasKey else { return }
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.fetch()
                guard let self, !Task.isCancelled else { break }
                let seconds = UInt64(max(self.refreshMinutes, 1) * 60)
                try? await Task.sleep(nanoseconds: seconds * 1_000_000_000)
            }
        }
    }

    func refreshNow() {
        guard hasKey else { return }
        Task { await fetch() }
    }

    func updateApiKey(_ newKey: String) {
        let trimmed = newKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        Keychain.saveApiKey(trimmed)
        hasKey = true
        state = .loading
        start()
    }

    func removeApiKey() {
        Keychain.deleteApiKey()
        hasKey = false
        refreshTask?.cancel()
        state = .noKey
    }

    private func fetch() async {
        guard let key = Keychain.loadApiKey() else {
            state = .noKey
            return
        }
        do {
            let snapshot = try await fetchQuotaLimit(token: key)
            state = .loaded(snapshot)
        } catch {
            state = .failed((error as? LocalizedError)?.errorDescription ?? "\(error)")
        }
    }

    // MARK: - 智谱额度接口

    private struct QuotaLimitResponse: Decodable {
        struct LimitData: Decodable {
            let limits: [LimitItem]?
        }
        struct LimitItem: Decodable {
            let type: String?
            let unit: Int?
            let number: Int?
            let percentage: Double?
            /// 毫秒时间戳
            let nextResetTime: Double?
        }
        let data: LimitData?
    }

    private func fetchQuotaLimit(token: String) async throws -> UsageSnapshot {
        var request = URLRequest(url: baseURL.appendingPathComponent("api/monitor/usage/quota/limit"))
        request.httpMethod = "GET"
        // 智谱约定：Authorization 头直接传 token，不加 Bearer 前缀
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw URLError(.badServerResponse, userInfo: [NSLocalizedDescriptionKey: "HTTP \(code)"])
        }
        let decoded = try JSONDecoder().decode(QuotaLimitResponse.self, from: data)
        var snapshot = UsageSnapshot(fetchedAt: Date())
        for item in decoded.data?.limits ?? [] {
            // TOKENS_LIMIT 有两条：unit=3 是 5 小时窗口，unit=6 是周限额；TIME_LIMIT 为 MCP，不展示
            if item.type == "TOKENS_LIMIT" {
                let reset = item.nextResetTime.map { Date(timeIntervalSince1970: $0 / 1000) }
                switch item.unit {
                case 3:
                    snapshot.fiveHourPercentage = item.percentage
                    snapshot.fiveHourResetTime = reset
                case 6:
                    snapshot.weeklyPercentage = item.percentage
                    snapshot.weeklyResetTime = reset
                default:
                    break
                }
            }
        }
        return snapshot
    }
}
