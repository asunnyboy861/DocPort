import Foundation
import UserNotifications

struct ReminderManager {
    static func requestNotificationPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            return false
        }
    }

    static func scheduleReminders(for request: DocumentRequest) {
        let center = UNUserNotificationCenter.current()
        guard let dueDate = request.dueDate else { return }

        let reminderConfigs: [(String, String, String, Int)] = [
            ("\(request.id.uuidString)-7d", "Documents Due Soon", "\(request.title) - due in 7 days", -7),
            ("\(request.id.uuidString)-3d", "Documents Due in 3 Days", "\(request.title) - due in 3 days", -3),
            ("\(request.id.uuidString)-1d", "Urgent: Documents Due Tomorrow", "\(request.title) - due tomorrow!", -1),
            ("\(request.id.uuidString)-overdue", "Documents Overdue", "\(request.title) is now overdue", 0),
        ]

        for (identifier, title, body, dayOffset) in reminderConfigs {
            if let reminderDate = Calendar.current.date(byAdding: .day, value: dayOffset, to: dueDate),
               reminderDate > Date() {
                scheduleNotification(title: title, body: body, at: reminderDate, identifier: identifier, center: center)
            }
        }
    }

    static func cancelReminders(for request: DocumentRequest) {
        let center = UNUserNotificationCenter.current()
        let identifiers = [
            "\(request.id.uuidString)-7d",
            "\(request.id.uuidString)-3d",
            "\(request.id.uuidString)-1d",
            "\(request.id.uuidString)-overdue",
        ]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    private static func scheduleNotification(title: String, body: String, at date: Date, identifier: String, center: UNUserNotificationCenter) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = "DOCUMENT_REMINDER"

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let notifRequest = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(notifRequest)
    }
}
