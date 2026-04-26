import SwiftUI
import SwiftData

struct FileListView: View {
    @Query(sort: \ClientFile.uploadedAt, order: .reverse) private var files: [ClientFile]
    @State private var searchText = ""

    var filteredFiles: [ClientFile] {
        if searchText.isEmpty { return files }
        return files.filter {
            $0.fileName.localizedCaseInsensitiveContains(searchText) ||
            ($0.client?.name.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredFiles.isEmpty {
                    EmptyStateView(
                        icon: "folder.fill",
                        title: "No Files Yet",
                        subtitle: "Files will appear here once clients upload documents"
                    )
                } else {
                    List {
                        ForEach(filteredFiles) { file in
                            NavigationLink(destination: FilePreviewView(file: file)) {
                                FileRowView(file: file)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Files")
            .searchable(text: $searchText, prompt: "Search files...")
        }
    }
}
