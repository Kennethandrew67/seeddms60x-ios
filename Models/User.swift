import Foundation

/// Cached user profile — mirrors `StoredUser` from the RN app's `lib/api.ts`.
struct StoredUser: Codable, Equatable {
    let id: Int
    let name: String
    let fullName: String
    let isAdmin: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, fullName = "full_name", isAdmin = "is_admin"
    }
}

/// Login response — three discriminated shapes returned by `op.Login.php?format=json`.
enum LoginResult {
    case ok(user: StoredUser, sessionCookie: String)
    case needs2FA(token: String)
    case error(message: String)
}
