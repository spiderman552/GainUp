// 外卖平台深度链接：根据饮食计划一键拉起美团/饿了么/淘宝/京东搜索
import UIKit
import Foundation

struct DeliveryPlatform: Identifiable {
    let id: String
    let name: String
    let emoji: String
    /// App 内 scheme 模板，{enc}=URL编码关键词
    let schemeTemplate: String?
    /// 兜底 H5 链接模板，{enc}=URL编码关键词
    let webTemplate: String

    static let all: [DeliveryPlatform] = [
        DeliveryPlatform(id: "meituan", name: "美团外卖", emoji: "🛵",
                         schemeTemplate: "imeituan://www.meituan.com/web?url={enc}",
                         webTemplate: "https://h5.waimai.meituan.com/waimai/msearch/list?query={enc}"),
        DeliveryPlatform(id: "eleme", name: "饿了么", emoji: "🐘",
                         schemeTemplate: "eleme://web?url={enc}",
                         webTemplate: "https://h5.ele.me/search?keyword={enc}"),
        DeliveryPlatform(id: "taobao", name: "淘宝", emoji: "🛒",
                         schemeTemplate: "taobao://s.taobao.com/search?q={enc}",
                         webTemplate: "https://s.taobao.com/search?q={enc}"),
        DeliveryPlatform(id: "jd", name: "京东", emoji: "🐶",
                         schemeTemplate: "openapp.jdmobile://virtual?params={jd}",
                         webTemplate: "https://so.m.jd.com/ware/search.action?keyword={enc}"),
    ]
}

enum DeliveryService {

    /// 把菜品名清洗成搜索关键词（去掉数量、克重、括号）
    static func keyword(for items: [String]) -> String {
        let parenRegex = try! NSRegularExpression(pattern: "（[^）]*）|\\([^)]*\\)")
        let qtyRegex = try! NSRegularExpression(pattern: "[0-9]+[-~—]?[0-9]*[个片根碗瓶份杯只块颗袋盒串扎克gG毫升mlLl升包张]*|[一二两三四五六七八九十]+[个片根碗瓶份只盒串扎包]")
        let cleaned = items.prefix(3).map { item -> String in
            var s = item
            for regex in [parenRegex, qtyRegex] {
                let range = NSRange(s.startIndex..., in: s)
                s = regex.stringByReplacingMatches(in: s, range: range, withTemplate: "")
            }
            return s.trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty }
        return cleaned.joined(separator: " ")
    }

    private static func buildURL(template: String, keyword: String) -> URL? {
        let enc = keyword.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? keyword
        var s = template.replacingOccurrences(of: "{enc}", with: enc)
        if s.contains("{jd}") {
            let jd = "{\"category\":\"search\",\"keyword\":\"\(keyword)\"}"
            let jdEnc = jd.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? jd
            s = s.replacingOccurrences(of: "{jd}", with: jdEnc)
        }
        return URL(string: s)
    }

    /// 优先拉起 App，失败则打开 H5
    @MainActor
    static func open(platform: DeliveryPlatform, keyword: String) {
        let webURL = buildURL(template: platform.webTemplate, keyword: keyword)
        if let scheme = platform.schemeTemplate,
           let schemeURL = buildURL(template: scheme, keyword: keyword),
           UIApplication.shared.canOpenURL(schemeURL) {
            UIApplication.shared.open(schemeURL, options: [:], completionHandler: { ok in
                if !ok, let webURL { Task { @MainActor in UIApplication.shared.open(webURL) } }
            })
        } else if let webURL {
            UIApplication.shared.open(webURL)
        }
    }
}
