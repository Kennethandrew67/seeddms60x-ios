import Foundation
import Observation

/// Global auth state. Uses the iOS 17 @Observable macro — inject via `.environment(authStore)`
/// at the App root and read via `@Environment(AuthStore.self)` in any view.
@Observable
@MainActor
final class AuthStore {
    enum Phase: Equatable {
        case loading
        case signedOut
        case signedIn(StoredUser)
        case needsTwoFactor(jwt: String, hasSecret: Bool)
    }

    private(set) var phase: Phase = .loading

    private let userKey    = "user_profile"
    private let cookieKey  = "mydms_session"

    init() {}

    // MARK: - Lifecycle

    /// Call once at app launch to rehydrate the session from the keychain.
    func bootstrap() {
        if let raw = Keychain.get(userKey),
           let data = raw.data(using: .utf8),
           let user = try? JSONDecoder().decode(StoredUser.self, from: data),
           Keychain.get(cookieKey) != nil {
            phase = .signedIn(user)
        } else {
            phase = .signedOut
        }
    }

    // MARK: - Sign-in / sign-out

    /// Calls the backend, persists the cookie + user, and updates `phase`.
    /// Throws on transport / decoding errors; "wrong password" returns `.error(message)` and is surfaced via `phase` is NOT updated — the caller decides what to render.
    func signIn(name: String, password: String) async throws -> LoginResult {
        let result = try await APIClient.shared.login(name: name, password: password)
        switch result {
        case .ok(let user, let sessionToken):
            try persist(user: user, sessionToken: sessionToken)
            phase = .signedIn(user)
        case .needs2FA(let jwt, let hasSecret):
            phase = .needsTwoFactor(jwt: jwt, hasSecret: hasSecret)
        case .error:
            // Don't change phase — let LoginView render the error inline.
            break
        }
        return result
    }

    func signOut() {
        Keychain.delete(userKey)
        Keychain.delete(cookieKey)
        phase = .signedOut
    }

    // MARK: - Persistence

    private func persist(user: StoredUser, sessionToken: String) throws {
        let data = try JSONEncoder().encode(user)
        let raw = String(data: data, encoding: .utf8) ?? ""
        try Keychain.set(raw, for: userKey)
        try Keychain.set(sessionToken, for: cookieKey)
    }
}
