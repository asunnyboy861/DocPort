import SwiftUI

struct TemplateDetailView: View {
    let template: RequestTemplate

    var requiredItems: [TemplateItem] {
        template.items.filter { $0.isRequired }
    }

    var optionalItems: [TemplateItem] {
        template.items.filter { !$0.isRequired }
    }

    var body: some View {
        List {
            Section {
                HStack {
                    Image(systemName: template.industry.icon)
                        .foregroundColor(.accentColor)
                    Text(template.industry.rawValue)
                }
            } header: {
                Text("Industry")
            }

            Section {
                ForEach(requiredItems) { item in
                    HStack {
                        Image(systemName: "asterisk.circle.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                        Text(item.name)
                        Spacer()
                    }
                }
            } header: {
                Text("Required (\(requiredItems.count))")
            }

            Section {
                ForEach(optionalItems) { item in
                    HStack {
                        Image(systemName: "circle")
                            .foregroundColor(.gray)
                            .font(.caption)
                        Text(item.name)
                        Spacer()
                    }
                }
            } header: {
                Text("Optional (\(optionalItems.count))")
            }
        }
        .navigationTitle(template.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
