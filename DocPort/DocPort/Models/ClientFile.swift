import Foundation
import SwiftData

@Model
final class ClientFile {
    var id: UUID = UUID()
    var fileName: String = ""
    var fileType: String = ""
    var fileSize: Int64 = 0
    var uploadedAt: Date = Date()
    var uploadedBy: String = ""
    var localURL: String? = nil
    var thumbnailData: Data? = nil

    var client: Client?
    var request: DocumentRequest?
    var requiredItem: RequiredItem?

    var fileExtension: String {
        (fileName as NSString).pathExtension.lowercased()
    }

    var isViewable: Bool {
        ["pdf", "jpg", "jpeg", "png", "doc", "docx", "xls", "xlsx", "txt", "rtf"]
            .contains(fileExtension)
    }

    var isImage: Bool {
        ["jpg", "jpeg", "png", "gif", "heic", "tiff", "bmp"]
            .contains(fileExtension)
    }

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }

    var systemIcon: String {
        switch fileExtension {
        case "pdf": return "doc.fill"
        case "jpg", "jpeg", "png", "gif", "heic", "tiff", "bmp": return "photo.fill"
        case "doc", "docx": return "doc.text.fill"
        case "xls", "xlsx": return "chart.bar.fill"
        case "txt", "rtf": return "doc.plaintext.fill"
        default: return "doc.fill"
        }
    }

    init(fileName: String = "", fileType: String = "", fileSize: Int64 = 0, uploadedBy: String = "") {
        self.id = UUID()
        self.fileName = fileName
        self.fileType = fileType
        self.fileSize = fileSize
        self.uploadedBy = uploadedBy
        self.uploadedAt = Date()
    }
}
