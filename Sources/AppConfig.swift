import Foundation

enum AppConfig {
    /// App 显示名称
    static let appName = "TikTok商家版"

    /// Tab 1: TikTok 网页版地址
    static let tiktokURL = URL(string: "https://www.tiktok.com/")!

    /// Tab 2: 自有 H5 商城地址
    static let shopURL = URL(string: "https://mesh.tikshop7.com/home")!

    /// 模拟移动端 Safari 的 User-Agent，减少网页端兼容性问题
    static let mobileUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1"

    /// 需要拦截的外部 App 跳转协议（防止频繁弹窗诱导跳转官方 App）
    static let blockedSchemes: Set<String> = [
        "tiktok",
        "snssdk1180",
        "snssdk1233",
        "musically",
        "itms-apps",
        "itms-appss"
    ]
}
