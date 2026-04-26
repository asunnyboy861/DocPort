import SwiftUI

struct ShareLinkView: View {
    let request: DocumentRequest
    @Environment(\.dismiss) private var dismiss
    @State private var shareLink = ""
    @State private var shareMessage = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "link.circle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.accentColor)

                Text("Share Upload Link")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Send this link to your client so they can upload documents securely.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Upload Link")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    HStack {
                        Text(shareLink)
                            .font(.caption)
                            .lineLimit(2)
                            .textSelection(.enabled)

                        Spacer()

                        Button(action: copyLink) {
                            Image(systemName: "doc.on.doc.fill")
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                .padding(.horizontal)

                if let expiry = request.shareLinkExpiry {
                    Text("Link expires \(expiry.formattedShort)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                ShareLink(item: shareMessage) {
                    Label("Share via Messages", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                Button(action: copyLink) {
                    Label("Copy Link", systemImage: "doc.on.doc")
                }
                .buttonStyle(.bordered)
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 30)
            .navigationTitle("Share Link")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                if request.shareLink == nil {
                    shareLink = ShareLinkGenerator.generateUploadLink(for: request)
                } else {
                    shareLink = "docport://upload/\(request.shareLink ?? "")"
                }
                if let client = request.client {
                    shareMessage = ShareLinkGenerator.generateShareMessage(for: request, client: client)
                }
            }
        }
    }

    private func copyLink() {
        UIPasteboard.general.string = shareLink
    }
}
