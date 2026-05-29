import Foundation

/// Thin URLSession wrapper that mirrors the RN `lib/api.ts` patterns:
/// - Base URL: `https://eo.mantap.val.id`
/// - Auth via `Cookie: mydms_session=<value>` header (read from Keychain on each request)
/// - JSON responses; SeedDMS endpoints accept `?format=json` for many ops.
///
/// Endpoints used by the pilot:
///   POST /op/op.Login.php?format=json   (login)
@MainActor
final class APIClient {
    static let shared = APIClient()

    /// Hardcoded for now — matches Expo `apiBase`. Move to Info.plist later if you want per-build override.
    let baseURL = URL(string: "https://eo.mantap.val.id")!

    private let session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.httpCookieStorage = nil               // we manage the cookie ourselves
        cfg.httpShouldSetCookies = false
        cfg.requestCachePolicy = .reloadIgnoringLocalCacheData
        cfg.timeoutIntervalForRequest = 20
        return URLSession(configuration: cfg)
    }()

    private let jsonDecoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .useDefaultKeys
        return d
    }()

    // MARK: - Public API

    /// POST `op/op.Login.php` with `format=json`. Returns one of three shapes (ok / needs2fa / error).
    func login(name: String, password: String) async throws -> LoginResult {
        let url = baseURL
            .appendingPathComponent("op")
            .appendingPathComponent("op.Login.php")
            .appending(queryItems: [URLQueryItem(name: "format", value: "json")])

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.httpBody = formEncode(["login": name, "pwd": password, "lang": "id_ID"])

        let (data, response) = try await perform(req)
        let cookie = sessionCookie(from: response)

        struct LoginEnvelope: Decodable {
            let status: String?
            let user: StoredUser?
            let token2fa: String?
            let message: String?
            let needs_2fa: Bool?
        }

        do {
            let env = try jsonDecoder.decode(LoginEnvelope.self, from: data)
            // Backend returns one of:
            //   { status:"ok", user:{...} }                  → cookie carries session
            //   { status:"needs_2fa", token2fa:"..." }       (or needs_2fa:true)
            //   { status:"error", message:"..." }
            if env.status == "ok", let u = env.user, let c = cookie {
                return .ok(user: u, sessionCookie: c)
            }
            if env.status == "needs_2fa" || env.needs_2fa == true {
                return .needs2FA(token: env.token2fa ?? "")
            }
            return .error(message: env.message ?? "Login gagal. Periksa username dan password.")
        } catch {
            throw APIError.decoding(underlying: error)
        }
    }

    // MARK: - Generic request plumbing (used by future screens)

    @discardableResult
    func get<T: Decodable>(path: String, query: [URLQueryItem] = [], as: T.Type) async throws -> T {
        let url = baseURL.appendingPathComponent(path).appending(queryItems: query)
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        attachSessionCookie(to: &req)

        let (data, _) = try await perform(req)
        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(underlying: error)
        }
    }

    // MARK: - Internals

    private func perform(_ req: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: req)
        } catch {
            throw APIError.transport(underlying: error)
        }
        guard let http = response as? HTTPURLResponse else {
            throw APIError.nonHTTPResponse
        }
        if http.statusCode == 401 || http.statusCode == 403 {
            throw APIError.unauthorized
        }
        if !(200..<300).contains(http.statusCode) {
            let body = String(data: data, encoding: .utf8)
            throw APIError.server(status: http.statusCode, body: body)
        }
        return (data, http)
    }

    private func sessionCookie(from response: HTTPURLResponse) -> String? {
        // SeedDMS sets `mydms_session=…` on successful login.
        guard let setCookie = response.value(forHTTPHeaderField: "Set-Cookie") else { return nil }
        for chunk in setCookie.split(separator: ",") {
            let pair = chunk.split(separator: ";").first ?? ""
            let kv = pair.split(separator: "=", maxSplits: 1).map { String($0).trimmingCharacters(in: .whitespaces) }
            if kv.count == 2, kv[0] == "mydms_session" {
                return kv[1]
            }
        }
        return nil
    }

    private func attachSessionCookie(to req: inout URLRequest) {
        if let token = Keychain.get("mydms_session") {
            req.setValue("mydms_session=\(token)", forHTTPHeaderField: "Cookie")
        }
    }

    private func formEncode(_ pairs: [String: String]) -> Data {
        var comps = URLComponents()
        comps.queryItems = pairs.map { URLQueryItem(name: $0.key, value: $0.value) }
        return Data((comps.percentEncodedQuery ?? "").utf8)
    }
}

// MARK: - URL convenience (iOS 16+)
private extension URL {
    func appending(queryItems items: [URLQueryItem]) -> URL {
        guard !items.isEmpty,
              var comps = URLComponents(url: self, resolvingAgainstBaseURL: false)
        else { return self }
        comps.queryItems = (comps.queryItems ?? []) + items
        return comps.url ?? self
    }
}
