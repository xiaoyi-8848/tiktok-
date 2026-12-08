import SwiftUI
import WebKit

struct WebAlertItem: Identifiable {
    enum Kind {
        case alert
        case confirm
    }

    let id = UUID()
    let kind: Kind
    let message: String
    let onConfirm: ((Bool) -> Void)?
}

final class WebViewStore: NSObject, ObservableObject {
    @Published var isLoading: Bool = false
    @Published var estimatedProgress: Double = 0
    @Published var canGoBack: Bool = false
    @Published var alertItem: WebAlertItem?

    let webView: WKWebView
    let initialURL: URL
    let blockExternalAppSchemes: Bool

    private var observations: [NSKeyValueObservation] = []

    init(initialURL: URL, blockExternalAppSchemes: Bool) {
        self.initialURL = initialURL
        self.blockExternalAppSchemes = blockExternalAppSchemes

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.customUserAgent = AppConfig.mobileUserAgent
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.bounces = true
        self.webView = webView

        super.init()

        webView.navigationDelegate = self
        webView.uiDelegate = self

        setupObservers()
        webView.load(URLRequest(url: initialURL))
    }

    private func setupObservers() {
        observations = [
            webView.observe(\.isLoading, options: [.new]) { [weak self] view, _ in
                DispatchQueue.main.async {
                    self?.isLoading = view.isLoading
                }
            },
            webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                DispatchQueue.main.async {
                    self?.estimatedProgress = view.estimatedProgress
                }
            },
            webView.observe(\.canGoBack, options: [.new]) { [weak self] view, _ in
                DispatchQueue.main.async {
                    self?.canGoBack = view.canGoBack
                }
            }
        ]
    }

    func goBack() {
        if webView.canGoBack {
            webView.goBack()
        }
    }

    func reload() {
        if webView.url == nil {
            webView.load(URLRequest(url: initialURL))
        } else {
            webView.reload()
        }
    }
}

extension WebViewStore: WKNavigationDelegate {
    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        let scheme = (url.scheme ?? "").lowercased()

        // 拦截诱导跳转官方 TikTok / App Store 的自定义协议
        if blockExternalAppSchemes && AppConfig.blockedSchemes.contains(scheme) {
            decisionHandler(.cancel)
            return
        }

        // 允许常见网页协议
        if scheme == "http" || scheme == "https" || scheme == "about" || scheme == "blob" || scheme == "data" {
            // 处理 target="_blank" 在当前 WebView 打开，避免无响应
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
            return
        }

        // 其他非 http 协议（例如商城可能用到的支付/拨号/邮件协议）交给系统处理
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        decisionHandler(.cancel)
    }
}

extension WebViewStore: WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping () -> Void
    ) {
        DispatchQueue.main.async {
            self.alertItem = WebAlertItem(kind: .alert, message: message) { _ in
                completionHandler()
            }
        }
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        DispatchQueue.main.async {
            self.alertItem = WebAlertItem(kind: .confirm, message: message) { confirmed in
                completionHandler(confirmed)
            }
        }
    }
}

struct WebViewContainer: UIViewRepresentable {
    @ObservedObject var store: WebViewStore

    func makeUIView(context: Context) -> WKWebView {
        store.webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
