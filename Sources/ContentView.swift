import SwiftUI

enum MainTab: Int, CaseIterable {
    case tiktok = 0
    case shop = 1

    var title: String {
        switch self {
        case .tiktok: return "TikTok"
        case .shop: return "商城"
        }
    }

    var iconName: String {
        switch self {
        case .tiktok: return "play.rectangle.fill"
        case .shop: return "bag.fill"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: MainTab = .tiktok
    @StateObject private var tiktokStore = WebViewStore(
        initialURL: AppConfig.tiktokURL,
        blockExternalAppSchemes: true
    )
    @StateObject private var shopStore = WebViewStore(
        initialURL: AppConfig.shopURL,
        blockExternalAppSchemes: false
    )

    var body: some View {
        VStack(spacing: 0) {
            // 顶部加载进度条
            if activeStore.isLoading && activeStore.estimatedProgress < 1.0 {
                ProgressView(value: activeStore.estimatedProgress)
                    .progressViewStyle(.linear)
                    .tint(selectedTab == .tiktok ? .pink : .blue)
                    .frame(height: 2)
            }

            // 双 WebView 保活容器：切换 Tab 不重新加载页面
            ZStack {
                WebViewContainer(store: tiktokStore)
                    .opacity(selectedTab == .tiktok ? 1 : 0)
                    .allowsHitTesting(selectedTab == .tiktok)

                WebViewContainer(store: shopStore)
                    .opacity(selectedTab == .shop ? 1 : 0)
                    .allowsHitTesting(selectedTab == .shop)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider()

            // 底部自定义导航栏
            HStack(spacing: 0) {
                // 左侧快捷返回按钮（仅当前页面可返回时高亮）
                Button {
                    activeStore.goBack()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(activeStore.canGoBack ? .primary : .gray.opacity(0.35))
                        .frame(width: 44, height: 48)
                }
                .disabled(!activeStore.canGoBack)

                ForEach(MainTab.allCases, id: \.rawValue) { tab in
                    Button {
                        if selectedTab == tab {
                            // 再次点击当前 Tab 可快速刷新
                            activeStore.reload()
                        } else {
                            selectedTab = tab
                        }
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: tab.iconName)
                                .font(.system(size: 19))
                            Text(tab.title)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(selectedTab == tab ? .primary : .secondary)
                        .frame(maxWidth: .infinity, minHeight: 48)
                    }
                }

                // 右侧刷新按钮
                Button {
                    activeStore.reload()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 44, height: 48)
                }
            }
            .padding(.horizontal, 6)
            .background(Color(.systemBackground))
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .alert(item: activeAlertBinding) { alertItem in
            switch alertItem.kind {
            case .alert:
                return Alert(
                    title: Text(AppConfig.appName),
                    message: Text(alertItem.message),
                    dismissButton: .default(Text("确定")) {
                        alertItem.onConfirm?(true)
                    }
                )
            case .confirm:
                return Alert(
                    title: Text(AppConfig.appName),
                    message: Text(alertItem.message),
                    primaryButton: .default(Text("确定")) {
                        alertItem.onConfirm?(true)
                    },
                    secondaryButton: .cancel(Text("取消")) {
                        alertItem.onConfirm?(false)
                    }
                )
            }
        }
    }

    private var activeStore: WebViewStore {
        selectedTab == .tiktok ? tiktokStore : shopStore
    }

    private var activeAlertBinding: Binding<WebAlertItem?> {
        Binding(
            get: { activeStore.alertItem },
            set: { activeStore.alertItem = $0 }
        )
    }
}
