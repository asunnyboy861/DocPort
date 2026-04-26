import SwiftUI
import SwiftData

struct ClientListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Client.updatedAt, order: .reverse) private var clients: [Client]
    @State private var searchText = ""
    @State private var selectedIndustry: Industry? = nil
    @State private var showingAddClient = false

    var filteredClients: [Client] {
        var result = clients
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.company.localizedCaseInsensitiveContains(searchText) ||
                $0.email.localizedCaseInsensitiveContains(searchText)
            }
        }
        if let industry = selectedIndustry {
            result = result.filter { $0.industry == industry }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredClients.isEmpty {
                    EmptyStateView(
                        icon: "person.2.fill",
                        title: "No Clients Yet",
                        subtitle: "Add your first client to start collecting documents",
                        actionTitle: "Add Client",
                        action: { showingAddClient = true }
                    )
                } else {
                    List {
                        ForEach(filteredClients) { client in
                            NavigationLink(destination: ClientDetailView(client: client)) {
                                ClientRowView(client: client)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deleteClient(client)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Clients")
            .searchable(text: $searchText, prompt: "Search clients...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddClient = true }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("All Industries") { selectedIndustry = nil }
                        ForEach(Industry.allCases, id: \.self) { industry in
                            Button(industry.rawValue) { selectedIndustry = industry }
                        }
                    } label: {
                        Image(systemName: selectedIndustry == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddClient) {
                AddClientView()
            }
        }
    }

    private func deleteClient(_ client: Client) {
        modelContext.delete(client)
    }
}

struct ClientRowView: View {
    let client: Client

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: client.industry.icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 36, height: 36)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 2) {
                Text(client.name)
                    .font(.headline)

                if !client.company.isEmpty {
                    Text(client.company)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 8) {
                    if client.pendingRequestCount > 0 {
                        Text("\(client.pendingRequestCount) pending")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    if client.completedRequestCount > 0 {
                        Text("\(client.completedRequestCount) done")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
