import SwiftUI
import QuickLook

struct FilePreviewView: View {
    let file: ClientFile
    @State private var previewURL: URL?

    var body: some View {
        VStack {
            if let url = previewURL {
                QuickLookPreview(url: url)
                    .ignoresSafeArea()
            } else {
                VStack(spacing: 16) {
                    Image(systemName: file.systemIcon)
                        .font(.system(size: 64))
                        .foregroundColor(.accentColor)

                    Text(file.fileName)
                        .font(.headline)

                    Text(file.formattedSize)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("Uploaded \(file.uploadedAt.relativeString)")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if !file.isViewable {
                        Text("Preview not available for this file type")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top)
                    }
                }
                .padding()
            }
        }
        .navigationTitle(file.fileName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let url = previewURL {
                ShareLink(item: url) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .onAppear {
            loadPreviewFile()
        }
    }

    private func loadPreviewFile() {
        guard file.isViewable else { return }

        if let localPath = file.localURL {
            let url = URL(fileURLWithPath: localPath)
            if FileManager.default.fileExists(atPath: url.path) {
                previewURL = url
                return
            }
        }

        let tempDir = FileManager.default.temporaryDirectory
        let tempURL = tempDir.appendingPathComponent(file.fileName)
        previewURL = tempURL
    }
}

struct QuickLookPreview: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        let dataSource = PreviewDataSource(url: url)
        context.coordinator.dataSource = dataSource
        controller.dataSource = dataSource
        return controller
    }

    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        var dataSource: PreviewDataSource?
    }
}

class PreviewDataSource: NSObject, QLPreviewControllerDataSource {
    let url: URL

    init(url: URL) {
        self.url = url
    }

    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        1
    }

    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        url as QLPreviewItem
    }
}
