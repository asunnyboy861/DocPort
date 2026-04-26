import SwiftUI

struct ProgressBar: View {
    let progress: Double
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: height)
                    .cornerRadius(height / 2)

                Rectangle()
                    .fill(progress >= 1.0 ? Color.green : Color.accentColor)
                    .frame(width: geometry.size.width * min(progress, 1.0), height: height)
                    .cornerRadius(height / 2)
                    .animation(.easeInOut(duration: 0.3), value: progress)
            }
        }
        .frame(height: height)
    }
}
