import SwiftUI
import SwiftData

struct RequestListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DocumentRequest.createdAt, order: .reverse) private var requests: [DocumentRequest]
    @State private var selectedStatus: RequestStatus? = nil
    @State private var searchText = ""

    var filteredRequests: [DocumentRequest] {
        var result = requests
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                ($0.client?.name.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        if let status = selectedStatus {
            result = result.filter { $0.status == status }
        }
        return result
    }

    var pendingCount: Int { requests.filter { $0.status == .pending }.count }
    var inProgressCount: Int { requests.filter { $0.status == .inProgress }.count }
    var overdueCount: Int { requests.filter { $0.status == .overdue || $0.isOverdue }.count }

    var body: some View {
        NavigationStack {
            Group {
                if filteredRequests.isEmpty {
                    EmptyStateView(
                        icon: "doc.text.fill",
                        title: "No Requests Yet",
                        subtitle: "Create a document request to start collecting files from clients"
                    )
                } else {
                    List {
                        if overdueCount > 0 && selectedStatus == nil {
                            Section {
                                ForEach(requests.filter { $0.isOverdue && $0.status != .completed }) { request in
                                    NavigationLink(destination: RequestDetailView(request: request)) {
                                        RequestRowView(request: request)
                                    }
                                }
                            } header: {
                                Label("Overdue (\(overdueCount))", systemImage: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                            }
                        }

                        Section {
                            ForEach(filteredRequests.filter { !$0.isOverdue || $0.status == .completed }) { request in
                                NavigationLink(destination: RequestDetailView(request: request)) {
                                    RequestRowView(request: request)
                                }
                            }
                        } header: {
                            if selectedStatus == nil {
                                Text("All Requests")
                            } else {
                                Text(selectedStatus!.rawValue)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Requests")
            .searchable(text: $searchText, prompt: "Search requests...")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("All Status") { selectedStatus = nil }
                        ForEach(RequestStatus.allCases, id: \.self) { status in
                            Button(status.rawValue) { selectedStatus = status }
                        }
                    } label: {
                        Image(systemName: selectedStatus == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                    }
                }
            }
        }
    }
}
