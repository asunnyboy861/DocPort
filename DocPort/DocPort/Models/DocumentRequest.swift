import Foundation
import SwiftData

enum RequestStatus: String, Codable, CaseIterable {
    case pending = "Pending"
    case inProgress = "In Progress"
    case completed = "Completed"
    case overdue = "Overdue"

    var icon: String {
        switch self {
        case .pending: return "clock.fill"
        case .inProgress: return "arrow.triangle.2.circlepath"
        case .completed: return "checkmark.circle.fill"
        case .overdue: return "exclamationmark.triangle.fill"
        }
    }

    var color: String {
        switch self {
        case .pending: return "gray"
        case .inProgress: return "orange"
        case .completed: return "green"
        case .overdue: return "red"
        }
    }
}

@Model
final class DocumentRequest {
    var id: UUID = UUID()
    var title: String = ""
    var statusRaw: String = RequestStatus.pending.rawValue
    var createdAt: Date = Date()
    var dueDate: Date? = nil
    var lastReminderSent: Date? = nil
    var shareLink: String? = nil
    var shareLinkExpiry: Date? = nil
    var notes: String = ""

    var client: Client?

    @Relationship(deleteRule: .cascade, inverse: \RequiredItem.request)
    var requiredItems: [RequiredItem] = []

    @Relationship(deleteRule: .cascade, inverse: \ClientFile.request)
    var receivedFiles: [ClientFile] = []

    var status: RequestStatus {
        get { RequestStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }

    var progress: Double {
        guard !requiredItems.isEmpty else { return 0 }
        let received = requiredItems.filter { $0.isReceived }.count
        return Double(received) / Double(requiredItems.count)
    }

    var receivedItemCount: Int {
        requiredItems.filter { $0.isReceived }.count
    }

    var isOverdue: Bool {
        if let due = dueDate, status != .completed {
            return due < Date()
        }
        return false
    }

    init(title: String = "", client: Client? = nil, dueDate: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.client = client
        self.dueDate = dueDate
        self.createdAt = Date()
    }
}
