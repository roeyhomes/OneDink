import SwiftUI

struct MyGroupsView: View {
    var body: some View {
        List {
            ForEach(0..<3) { i in
                Text("My Group \(i + 1)")
            }
        }
        .navigationTitle("My Groups")
    }
}
