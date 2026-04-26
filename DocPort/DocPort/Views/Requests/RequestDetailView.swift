import SwiftUI
import SwiftData

struct RequestDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let request: DocumentRequest
    @State private var showingShareSheet = false
    @State private var showingFilePicker = false

    var pendingItems: [RequiredItem] {
        request.requiredItems.filter { !$0.isReceived }
    }

    var receivedItems: [RequiredItem] {
        request.requiredItems.filter { $0.isReceived }
    }

    var body: some View {
        List {
            Section {
                HStack {
                    Text("Status")
                    Spacer()
                    StatusBadge(status: request.isOverdue ? .overdue : request.status)
                }

                if let dueDate = request.dueDate {
                    HStack {
                        Text("Due Date")
                        Spacer()
                        Text(dueDate.formattedShort)
                            .foregroundColor(request.isOverdue ? .red : .primary)
                    }
                }

                HStack {
                    Text("Progress")
                    Spacer()
                    Text("\(request.receivedItemCount)/\(request.requiredItems.count)")
                }

                ProgressBar(progress: request.progress)
                    .padding(.vertical, 4)
            } header: {
                Text("Overview")
            }

            Section {
                if pendingItems.isEmpty {
                    Text("All items received")
                        .foregroundColor(.green)
                } else {
                    ForEach(pendingItems) { item in
                        RequiredItemRow(item: item) {
                            toggleItem(item)
                        }
                    }
                }
            } header: {
                Text("Pending (\(pendingItems.count))")
            }

            Section {
                if receivedItems.isEmpty {
                    Text("No items received yet")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(receivedItems) { item in
                        RequiredItemRow(item: item) {
                            toggleItem(item)
                        }
                    }
                }
            } header: {
                Text("Received (\(receivedItems.count))")
            }

            Section {
                if request.receivedFiles.isEmpty {
                    Text("No files uploaded yet")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(request.receivedFiles) { file in
                        FileRowView(file: file)
                    }
                }
            } header: {
                HStack {
                    Text("Files (\(request.receivedFiles.count))")
                    Spacer()
                    Button(action: { showingFilePicker = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }

            Section {
                Button(action: { showingShareSheet = true }) {
                    Label("Share Upload Link", systemImage: "square.and.arrow.up")
                }

                if request.shareLink != nil {
                    Button(action: sendReminder) {
                        Label("Send Reminder", systemImage: "bell.badge.fill")
                    }
                }
            } header: {
                Text("Actions")
            }

            if !request.notes.isEmpty {
                Section {
                    Text(request.notes)
                } header: {
                    Text("Notes")
                }
            }
        }
        .navigationTitle(request.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingShareSheet) {
            ShareLinkView(request: request)
        }
    }

    private func toggleItem(_ item: RequiredItem) {
        item.isReceived.toggle()
        item.receivedAt = item.isReceived ? Date() : nil
        updateRequestStatus()
    }

    private func updateRequestStatus() {
        let total = request.requiredItems.count
        let received = request.receivedItemCount

        if received == 0 {
            request.status = .pending
        } else if received == total {
            request.status = .completed
            ReminderManager.cancelReminders(for: request)
        } else {
            request.status = .inProgress
        }
        request.client?.updatedAt = Date()
    }

    private func sendReminder() {
        guard let client = request.client else { return }
        let message = ShareLinkGenerator.generateShareMessage(for: request, client: client)
        let activityVC = UIActivityViewController(activityItems: [message], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

struct RequiredItemRow: View {
    let item: RequiredItem
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 10) {
                Image(systemName: item.isReceived ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.isReceived ? .green : .gray)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.subheadline)
                        .fontWeight(item.isReceived ? .regular : .medium)
                        .strikethrough(item.isReceived)
                        .foregroundColor(item.isReceived ? .secondary : .primary)

                    if !item.itemDescription.isEmpty {
                        Text(item.itemDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                if item.isRequired && !item.isReceived {
                    Text("Required")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.1))
                        .foregroundColor(.red)
                        .cornerRadius(4)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
