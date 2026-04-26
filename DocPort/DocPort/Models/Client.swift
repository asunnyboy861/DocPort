import Foundation
import SwiftData

enum Industry: String, Codable, CaseIterable {
    case accounting = "Accounting"
    case legal = "Legal"
    case realEstate = "Real Estate"
    case insurance = "Insurance"
    case other = "Other"

    var icon: String {
        switch self {
        case .accounting: return "dollarsign.circle.fill"
        case .legal: return "scale.3.fill"
        case .realEstate: return "house.fill"
        case .insurance: return "shield.fill"
        case .other: return "briefcase.fill"
        }
    }
}

@Model
final class Client {
    var id: UUID = UUID()
    var name: String = ""
    var email: String = ""
    var phone: String = ""
    var company: String = ""
    var industryRaw: String = Industry.other.rawValue
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    @Relationship(deleteRule: .cascade, inverse: \DocumentRequest.client)
    var documentRequests: [DocumentRequest] = []

    @Relationship(deleteRule: .cascade, inverse: \ClientFile.client)
    var uploadedFiles: [ClientFile] = []

    var industry: Industry {
        get { Industry(rawValue: industryRaw) ?? .other }
        set { industryRaw = newValue.rawValue }
    }

    var pendingRequestCount: Int {
        documentRequests.filter { $0.status == .pending || $0.status == .inProgress }.count
    }

    var completedRequestCount: Int {
        documentRequests.filter { $0.status == .completed }.count
    }

    init(name: String = "", email: String = "", phone: String = "", company: String = "", industry: Industry = .other) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.phone = phone
        self.company = company
        self.industryRaw = industry.rawValue
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
