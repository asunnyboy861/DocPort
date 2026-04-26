import Foundation
import SwiftData

@Model
final class RequiredItem {
    var id: UUID = UUID()
    var name: String = ""
    var itemDescription: String = ""
    var isRequired: Bool = true
    var isReceived: Bool = false
    var receivedAt: Date? = nil

    var request: DocumentRequest?

    init(name: String = "", itemDescription: String = "", isRequired: Bool = true) {
        self.id = UUID()
        self.name = name
        self.itemDescription = itemDescription
        self.isRequired = isRequired
    }
}
