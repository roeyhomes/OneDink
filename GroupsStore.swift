import SwiftUI

struct JoinedGroup: Identifiable, Equatable {
    let id = UUID()
    let groupName: String
    let color: Color

    // Lightweight display helpers if needed later
    init(groupName: String, color: Color = .teal) {
        self.groupName = groupName
        self.color = color
    }
}

@MainActor
final class GroupsStore: ObservableObject {
    @Published private(set) var joined: [JoinedGroup] = []

    func isJoined(groupName: String) -> Bool {
        joined.contains { $0.groupName.caseInsensitiveCompare(groupName) == .orderedSame }
    }

    func join(groupName: String, color: Color = .teal) {
        guard !isJoined(groupName: groupName) else { return }
        joined.append(JoinedGroup(groupName: groupName, color: color))
    }

    func leave(groupName: String) {
        joined.removeAll { $0.groupName.caseInsensitiveCompare(groupName) == .orderedSame }
    }
}
