import SwiftUI
import AppKit

@main
struct zFloatingBallApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @StateObject private var service = UsageService()

    var body: some Scene {
        MenuBarExtra {
            MenuView(service: service)
        } label: {
            switch service.state {
            case .loaded(let snapshot):
                let pct = snapshot.fiveHourPercentage.map { Int($0.rounded()) }
                Text("GLM \(pct.map { "\($0)%" } ?? "--%")")
            case .loading:
                Text("GLM …")
            case .failed:
                Text("GLM --%")
            case .noKey:
                Text("GLM ⚠︎")
            }
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 纯菜单栏应用，不显示 Dock 图标
        NSApp.setActivationPolicy(.accessory)
    }
}
