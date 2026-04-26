import Foundation
import SwiftData

struct TemplateItem: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var itemDescription: String
    var isRequired: Bool

    init(name: String, itemDescription: String = "", isRequired: Bool = true) {
        self.id = UUID()
        self.name = name
        self.itemDescription = itemDescription
        self.isRequired = isRequired
    }
}

@Model
final class RequestTemplate {
    var id: UUID = UUID()
    var name: String = ""
    var industryRaw: String = Industry.other.rawValue
    var itemsData: Data = Data()

    var industry: Industry {
        get { Industry(rawValue: industryRaw) ?? .other }
        set { industryRaw = newValue.rawValue }
    }

    var items: [TemplateItem] {
        get {
            guard let decoded = try? JSONDecoder().decode([TemplateItem].self, from: itemsData) else { return [] }
            return decoded
        }
        set {
            itemsData = (try? JSONEncoder().encode(newValue)) ?? Data()
        }
    }

    init(name: String = "", industry: Industry = .other, items: [TemplateItem] = []) {
        self.id = UUID()
        self.name = name
        self.industryRaw = industry.rawValue
        self.items = items
    }
}
