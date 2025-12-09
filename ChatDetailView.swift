import SwiftUI

struct ChatDetailView: View {
    let conversationTitle: String
    @State private var messageText: String = ""
    @State private var messages: [String] = [
        "Hey!", "Ready to play?", "Let's go!"
    ]

    var body: some View {
        VStack {
            List(messages, id: \.self) { msg in
                Text(msg)
            }
            HStack {
                TextField("Message", text: $messageText)
                    .textFieldStyle(.roundedBorder)
                Button("Send") {
                    let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    messages.append(trimmed)
                    messageText = ""
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("pickle")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.primary)
                    .accessibilityLabel("Pickle")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(conversationTitle)
    }
}
