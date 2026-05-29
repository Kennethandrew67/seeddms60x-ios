import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case transport(underlying: Error)
    case nonHTTPResponse
    case server(status: Int, body: String?)
    case decoding(underlying: Error)
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL:                       return "URL backend tidak valid."
        case .transport(let e):                 return "Gagal terhubung ke server: \(e.localizedDescription)"
        case .nonHTTPResponse:                  return "Respons server tidak dikenali."
        case .server(let status, let body):     return "Server error (HTTP \(status))\(body.map { ": \($0)" } ?? "")."
        case .decoding(let e):                  return "Gagal membaca respons server: \(e.localizedDescription)"
        case .unauthorized:                     return "Sesi berakhir. Silakan login ulang."
        }
    }
}
