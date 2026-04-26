import Foundation
import CryptoKit
import SwiftData

struct ShareLinkGenerator {
    static func generateUploadLink(for request: DocumentRequest) -> String {
        let token = generateSecureToken()
        request.shareLink = token
        request.shareLinkExpiry = Calendar.current.date(byAdding: .day, value: 7, to: Date())
        return "docport://upload/\(token)"
    }

    static func generateShareMessage(for request: DocumentRequest, client: Client) -> String {
        let pendingItems = request.requiredItems.filter { !$0.isReceived }
        let itemList = pendingItems.map { "- \($0.name)\($0.isRequired ? " (Required)" : "")" }.joined(separator: "\n")
        let dueString = request.dueDate?.formatted(date: .abbreviated, time: .omitted) ?? "No deadline"

        return """
        Hi \(client.name),

        We need the following documents for "\(request.title)":

        \(itemList)

        Due: \(dueString)

        Please upload at your earliest convenience.
        """
    }

    static func isValidLink(_ token: String, request: DocumentRequest) -> Bool {
        guard let link = request.shareLink,
              let expiry = request.shareLinkExpiry else { return false }
        return link == token && expiry > Date()
    }

    private static func generateSecureToken() -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = bytes.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!) }
        return Data(bytes).base64EncodedString()
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "=", with: "")
    }
}
