import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("defaultLinkExpiryDays") private var defaultLinkExpiryDays = 7
    @AppStorage("enableNotifications") private var enableNotifications = true
    @AppStorage("autoSendReminders") private var autoSendReminders = true
    @AppStorage("reminderDaysBefore") private var reminderDaysBefore = 3

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Constants.appVersion)
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("About")
                }

                Section {
                    Toggle("Enable Notifications", isOn: $enableNotifications)
                        .onChange(of: enableNotifications) { _, newValue in
                            if newValue {
                                Task {
                                    _ = await ReminderManager.requestNotificationPermission()
                                }
                            }
                        }

                    if enableNotifications {
                        Toggle("Auto-send Reminders", isOn: $autoSendReminders)

                        if autoSendReminders {
                            Stepper("Remind \(reminderDaysBefore) days before", value: $reminderDaysBefore, in: 1...14)
                        }
                    }
                } header: {
                    Text("Notifications")
                }

                Section {
                    Stepper("Link expires in \(defaultLinkExpiryDays) days", value: $defaultLinkExpiryDays, in: 1...30)
                } header: {
                    Text("Share Links")
                }

                Section {
                    Link(destination: URL(string: Constants.privacyURL)!) {
                        HStack {
                            Text("Privacy Policy")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                        }
                    }

                    Link(destination: URL(string: Constants.supportURL)!) {
                        HStack {
                            Text("Contact Support")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                        }
                    }

                    Button(action: sendFeedbackEmail) {
                        HStack {
                            Text("Send Feedback")
                            Spacer()
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.secondary)
                        }
                    }

                    if let writeReviewURL = URL(string: "https://apps.apple.com/app/idWRITE_YOUR_APP_ID?action=write-review") {
                        Link(destination: writeReviewURL) {
                            HStack {
                                Text("Rate DocPort")
                                Spacer()
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                            }
                        }
                    }
                } header: {
                    Text("Legal & Support")
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func sendFeedbackEmail() {
        let subject = "DocPort Feedback (v\(Constants.appVersion))"
        let body = "\n\n\n---\nApp Version: \(Constants.appVersion)\niOS: \(UIDevice.current.systemVersion)\nDevice: \(UIDevice.current.model)"
        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "mailto:support@docport.app?subject=\(encodedSubject)&body=\(encodedBody)") {
            UIApplication.shared.open(url)
        }
    }
}
