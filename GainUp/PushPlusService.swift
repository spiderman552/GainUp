// 微信强提醒：pushplus 推送到微信
import Foundation

enum PushPlusService {

    /// 发送消息到微信（需要先在 pushplus.plus 获取 token）
    static func send(token: String, title: String, content: String) async -> Bool {
        guard !token.isEmpty,
              let url = URL(string: "https://www.pushplus.plus/send") else { return false }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15
        let body: [String: Any] = [
            "token": token,
            "title": title,
            "content": content,
            "template": "txt",
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: body) else { return false }
        request.httpBody = data
        do {
            let (respData, _) = try await URLSession.shared.data(for: request)
            if let json = try? JSONSerialization.jsonObject(with: respData) as? [String: Any],
               let code = json["code"] as? Int {
                return code == 200
            }
            return false
        } catch {
            return false
        }
    }
}
