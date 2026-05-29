import Foundation

/// Cached user profile — mirrors `StoredUser` from the RN app's `lib/api.ts`.
/// Backend keys (op.Login.php → JSON): `id`, `login`, `fullName`, `isAdmin`.
struct StoredUser: Codable, Equatable {
    let id: Int
    let login: String
    let fullName: String
    let isAdmin: Bool
}

/// Login response — three discriminated shapes returned by `op.Login.php?format=json`.
enum LoginResult {
    case ok(user: StoredUser, sessionToken: String)
    case needs2FA(jwt: String, hasSecret: Bool)
    case error(message: String)
}
