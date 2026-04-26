import SwiftUI
import SwiftData

struct CreateRequestView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let client: Client?

    @State private var title = ""
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
    @State private var hasDueDate = true
    @State private var notes = ""
    @State private var selectedTemplate: RequestTemplate? = nil
    @State private var customItems: [RequiredItem] = []
    @State private var newItemName = ""
    @State private var newItemDescription = ""
    @State private var newItemRequired = true

    @Query private var templates: [RequestTemplate]

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        (!customItems.isEmpty || selectedTemplate != nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Request Title", text: $title)
                    if let client {
                        HStack {
                            Text("Client")
                            Spacer()
                            Text(client.name)
                                .foregroundColor(.secondary)
                        }
                    }
                    Toggle("Set Due Date", isOn: $hasDueDate)
                    if hasDueDate {
                        DatePicker("Due Date", selection: $dueDate, in: Date()..., displayedComponents: .date)
                    }
                } header: {
                    Text("Details")
                }

                Section {
                    if templates.isEmpty {
                        Text("No templates available")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(templates) { template in
                            Button(action: { selectedTemplate = template }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(template.name)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.primary)
                                        Text("\(template.industry.rawValue) - \(template.items.count) items")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    if selectedTemplate?.id == template.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.accentColor)
                                    }
                                }
                            }
                        }
                    }
                } header: {
                    Text("Use Template")
                }

                Section {
                    ForEach(customItems) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(.subheadline)
                                if !item.itemDescription.isEmpty {
                                    Text(item.itemDescription)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            if item.isRequired {
                                Text("Req")
                                    .font(.caption2)
                                    .padding(.horizontal, 4)
                                    .background(Color.red.opacity(0.1))
                                    .foregroundColor(.red)
                                    .cornerRadius(3)
                            }
                            Button(action: { customItems.removeAll { $0.id == item.id } }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                    }

                    HStack {
                        TextField("Item name", text: $newItemName)
                        Button(action: addCustomItem) {
                            Image(systemName: "plus.circle.fill")
                        }
                        .disabled(newItemName.isEmpty)
                    }
                } header: {
                    Text("Custom Items")
                }

                Section {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("Notes")
                }
            }
            .navigationTitle("New Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createRequest()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private func addCustomItem() {
        let item = RequiredItem(
            name: newItemName.trimmingCharacters(in: .whitespaces),
            itemDescription: newItemDescription.trimmingCharacters(in: .whitespaces),
            isRequired: newItemRequired
        )
        customItems.append(item)
        newItemName = ""
        newItemDescription = ""
        newItemRequired = true
    }

    private func createRequest() {
        let request = DocumentRequest(
            title: title.trimmingCharacters(in: .whitespaces),
            client: client,
            dueDate: hasDueDate ? dueDate : nil
        )
        request.notes = notes

        if let template = selectedTemplate {
            for templateItem in template.items {
                let item = RequiredItem(
                    name: templateItem.name,
                    itemDescription: templateItem.itemDescription,
                    isRequired: templateItem.isRequired
                )
                item.request = request
                request.requiredItems.append(item)
            }
        }

        for item in customItems {
            item.request = request
            request.requiredItems.append(item)
        }

        modelContext.insert(request)

        if hasDueDate {
            ReminderManager.scheduleReminders(for: request)
        }

        client?.updatedAt = Date()
        dismiss()
    }
}
