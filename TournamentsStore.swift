// TournamentsStore.swift
import SwiftUI

@MainActor
final class TournamentsStore: ObservableObject {
    @Published private(set) var joined: [Event] = []

    func isJoined(id: UUID) -> Bool {
        joined.contains { $0.id == id }
    }

    func join(_ event: Event) {
        guard !isJoined(id: event.id) else { return }
        joined.append(event)
    }

    func leave(id: UUID) {
        joined.removeAll { $0.id == id }
    }
}
