import SwiftUI

struct StatusBadge: View {
    let status: RequestStatus

    var color: Color {
        switch status {
        case .pending: return .gray
        case .inProgress: return .orange
        case .completed: return .green
        case .overdue: return .red
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.caption2)
            Text(status.rawValue)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.15))
        .foregroundColor(color)
        .cornerRadius(8)
    }
}
