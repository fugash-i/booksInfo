import Foundation

struct BookAPIService {
    static func fetch(isbn: String) async throws -> Book {
        if let book = try? await fetchFromOpenBD(isbn: isbn) {
            return book
        }
        return try await fetchFromGoogleBooks(isbn: isbn)
    }

    // MARK: - OpenBD

    private static func fetchFromOpenBD(isbn: String) async throws -> Book {
        let url = URL(string: "https://api.openbd.jp/v1/get?isbn=\(isbn)")!
        let (data, _) = try await URLSession.shared.data(from: url)

        guard let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              let first = json.first,
              !(first is NSNull),
              let summary = first["summary"] as? [String: Any] else {
            throw APIError.notFound
        }

        let title = summary["title"] as? String ?? ""
        let author = summary["author"] as? String ?? ""
        let publisher = summary["publisher"] as? String ?? ""
        let date = summary["pubdate"] as? String ?? ""
        let coverURL = summary["cover"] as? String

        guard !title.isEmpty else { throw APIError.notFound }

        return Book(isbn: isbn, title: title, author: author,
                    publisher: publisher, publishedDate: date, coverURL: coverURL)
    }

    // MARK: - Google Books

    private static func fetchFromGoogleBooks(isbn: String) async throws -> Book {
        let urlStr = "https://www.googleapis.com/books/v1/volumes?q=isbn:\(isbn)"
        let url = URL(string: urlStr)!
        let (data, _) = try await URLSession.shared.data(from: url)

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = json["items"] as? [[String: Any]],
              let info = items.first?["volumeInfo"] as? [String: Any] else {
            throw APIError.notFound
        }

        let title = info["title"] as? String ?? ""
        let authors = (info["authors"] as? [String])?.joined(separator: ", ") ?? ""
        let publisher = info["publisher"] as? String ?? ""
        let date = info["publishedDate"] as? String ?? ""
        let imageLinks = info["imageLinks"] as? [String: String]
        let coverURL = imageLinks?["thumbnail"]

        guard !title.isEmpty else { throw APIError.notFound }

        return Book(isbn: isbn, title: title, author: authors,
                    publisher: publisher, publishedDate: date, coverURL: coverURL)
    }

    enum APIError: LocalizedError {
        case notFound
        var errorDescription: String? {
            switch self {
            case .notFound: return "この本の情報が見つかりませんでした"
            }
        }
    }
}
