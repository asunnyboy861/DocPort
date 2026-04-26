import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("selectedTab") private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ClientListView()
                .tabItem {
                    Label("Clients", systemImage: "person.2.fill")
                }
                .tag(0)

            RequestListView()
                .tabItem {
                    Label("Requests", systemImage: "doc.text.fill")
                }
                .tag(1)

            TemplateListView()
                .tabItem {
                    Label("Templates", systemImage: "list.bullet.clipboard.fill")
                }
                .tag(2)

            FileListView()
                .tabItem {
                    Label("Files", systemImage: "folder.fill")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
    }
}
