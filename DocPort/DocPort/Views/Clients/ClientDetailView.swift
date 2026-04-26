import SwiftUI
import SwiftData

struct ClientDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let client: Client
    @State private var showingCreateRequest = false

    var activeRequests: [DocumentRequest] {
        client.documentRequests.filter { $0.status != .completed }
    }

    var completedRequests: [DocumentRequest] {
        client.documentRequests.filter { $0.status == .completed }
    }

    var body: some View {
        List {
            Section {
                HStack {
                    Label(client.email, systemImage: "envelope.fill")
                    Spacer()
                }
                if !client.phone.isEmpty {
                    HStack {
                        Label(client.phone, systemImage: "phone.fill")
                        Spacer()
                    }
                }
                if !client.company.isEmpty {
                    HStack {
                        Label(client.company, systemImage: "building.2.fill")
                        Spacer()
                    }
                }
                HStack {
                    Label(client.industry.rawValue, systemImage: client.industry.icon)
                    Spacer()
                }
            } header: {
                Text("Contact Info")
            }

            Section {
                if activeRequests.isEmpty {
                    Text("No active requests")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(activeRequests) { request in
                        NavigationLink(destination: RequestDetailView(request: request)) {
                            RequestRowView(request: request)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Active Requests")
                    Spacer()
                    Button(action: { showingCreateRequest = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }

            Section {
                if completedRequests.isEmpty {
                    Text("No completed requests")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(completedRequests) { request in
                        NavigationLink(destination: RequestDetailView(request: request)) {
                            RequestRowView(request: request)
                        }
                    }
                }
            } header: {
                Text("Completed")
            }

            Section {
                if client.uploadedFiles.isEmpty {
                    Text("No files yet")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(client.uploadedFiles) { file in
                        FileRowView(file: file)
                    }
                }
            } header: {
                Text("Files (\(client.uploadedFiles.count))")
            }
        }
        .navigationTitle(client.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingCreateRequest) {
            CreateRequestView(client: client)
        }
    }
}

struct RequestRowView: View {
    let request: DocumentRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(request.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                StatusBadge(status: request.status)
            }

            ProgressBar(progress: request.progress)

            HStack {
                Text("\(request.receivedItemCount)/\(request.requiredItems.count) items")
                    .font(.caption)
                    .foregroundColor(.secondary)

                if let dueDate = request.dueDate {
                    Text("Due \(dueDate.formattedShort)")
                        .font(.caption)
                        .foregroundColor(request.isOverdue ? .red : .secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct FileRowView: View {
    let file: ClientFile

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: file.systemIcon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(file.fileName)
                    .font(.subheadline)
                    .lineLimit(1)
                Text("\(file.formattedSize) - \(file.uploadedAt.relativeString)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}
