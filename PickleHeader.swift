import SwiftUI

struct PickleHeader: View {
    var body: some View {
        Text("pickle")
            .font(.system(size: 26, weight: .black, design: .rounded))
            .foregroundColor(.yellow)
            .shadow(color: Color.yellow.opacity(0.4), radius: 6, x: 0, y: 3)
            .accessibilityLabel("Pickle")
    }
}
