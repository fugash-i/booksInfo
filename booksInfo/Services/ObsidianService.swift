import Foundation

struct ObsidianService {
    static let bookmarkKey = "obsidianFolderBookmark"

    static func save(book: Book) throws {
        let folderURL = try resolveFolder()
        let filename = sanitizeFilename(book.title) + ".md"
        let fileURL = folderURL.appendingPathComponent(filename)

        guard folderURL.startAccessingSecurityScopedResource() else {
            throw ObsidianError.accessDenied
        }
        defer { folderURL.stopAccessingSecurityScopedResource() }

        let content = makeMarkdown(book: book)
        try content.write(to: fileURL, atomically: true, encoding: .utf8)
    }

    static func saveBookmark(url: URL) throws {
        guard url.startAccessingSecurityScopedResource() else {
            throw ObsidianError.accessDenied
        }
        defer { url.stopAccessingSecurityScopedResource() }

        let data = try url.bookmarkData(
            options: .minimalBookmark,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )
        UserDefaults.standard.set(data, forKey: bookmarkKey)
    }

    static func hasFolder() -> Bool {
        UserDefaults.standard.data(forKey: bookmarkKey) != nil
    }

    private static func resolveFolder() throws -> URL {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else {
            throw ObsidianError.noFolderSelected
        }
        var isStale = false
        let url = try URL(resolvingBookmarkData: data,
                          options: .withoutUI,
                          relativeTo: nil,
                          bookmarkDataIsStale: &isStale)
        if isStale {
            // Re-save fresh bookmark
            if let fresh = try? url.bookmarkData(options: .minimalBookmark,
                                                  includingResourceValuesForKeys: nil,
                                                  relativeTo: nil) {
                UserDefaults.standard.set(fresh, forKey: bookmarkKey)
            }
        }
        return url
    }

    private static func sanitizeFilename(_ name: String) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\:*?\"<>|")
        return name.components(separatedBy: forbidden).joined(separator: "_")
    }

    private static func makeMarkdown(book: Book) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        let createdAt = formatter.string(from: Date())

        let coverURL = book.displayCoverURL

        return """
        ---
        title: "\(book.title)"
        tags:
          - "bookshelf"
        status: \(book.status.rawValue)
        Author: "\(book.author)"
        Category: \(book.category.rawValue)
        Date: "\(book.publishedYYYYMM)"
        ISBN: "\(book.isbn)"
        Publisher: \(book.publisher)
        作成日時: "\(createdAt)"
        書影: "\(coverURL)"
        ---

        # \(book.title)
        """
    }

    enum ObsidianError: LocalizedError {
        case noFolderSelected
        case accessDenied

        var errorDescription: String? {
            switch self {
            case .noFolderSelected: return "Obsidianフォルダが設定されていません"
            case .accessDenied: return "フォルダへのアクセスが拒否されました"
            }
        }
    }
}
