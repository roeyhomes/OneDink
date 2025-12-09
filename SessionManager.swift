import Foundation

@MainActor
final class SessionManager: ObservableObject {
    @Published var isAuthenticated: Bool = false

    func login(email: String, password: String) async throws {
        // Simulate network delay off the main actor
        try await Task.sleep(nanoseconds: 300_000_000)
        // Since we're @MainActor, we can assign directly
        self.isAuthenticated = true
    }

    func signUp(email: String, password: String, name: String) async throws {
        // Simulate network delay off the main actor
        try await Task.sleep(nanoseconds: 500_000_000)
        // Since we're @MainActor, we can assign directly
        self.isAuthenticated = true
    }

    func logout() {
        isAuthenticated = false
    }
}
