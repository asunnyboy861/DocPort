import Foundation

enum Constants {
    static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    static let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

    static let supportURL = "https://asunnyboy861.github.io/DocPort-pages/support.html"
    static let privacyURL = "https://asunnyboy861.github.io/DocPort-pages/privacy.html"

    static let defaultLinkExpiryDays = 7
    static let maxFileSize: Int64 = 100 * 1024 * 1024

    enum Industry {
        static let allCases = ["Accounting", "Legal", "Real Estate", "Insurance", "Other"]
    }
}
