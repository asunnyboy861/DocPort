import SwiftUI
import SwiftData

struct TemplateListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RequestTemplate.name) private var templates: [RequestTemplate]
    @State private var searchText = ""

    var filteredTemplates: [RequestTemplate] {
        if searchText.isEmpty { return templates }
        return templates.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.industry.rawValue.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredTemplates.isEmpty {
                    EmptyStateView(
                        icon: "doc.text.fill",
                        title: "No Templates",
                        subtitle: "Templates help you quickly create document requests with predefined checklists"
                    )
                } else {
                    List {
                        ForEach(filteredTemplates) { template in
                            NavigationLink(destination: TemplateDetailView(template: template)) {
                                TemplateRowView(template: template)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Templates")
            .searchable(text: $searchText, prompt: "Search templates...")
            .onAppear {
                TemplateManager.createDefaultTemplates(context: modelContext)
            }
        }
    }
}

struct TemplateRowView: View {
    let template: RequestTemplate

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: template.industry.icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 36, height: 36)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 2) {
                Text(template.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack(spacing: 8) {
                    Text(template.industry.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("\(template.items.count) items")
                        .font(.caption)
                        .foregroundColor(.secondary)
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
