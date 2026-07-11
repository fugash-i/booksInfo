import Foundation

struct Book: Identifiable {
    let id = UUID()
    var isbn: String
    var title: String
    var author: String
    var publisher: String
    var publishedDate: String  // YYYYMM or YYYYMMDD format from API
    var coverURL: String?
    var status: ReadStatus = .tsundoku
    var category: BookCategory = .novel

    var isbn10: String? {
        guard isbn.count == 13, isbn.hasPrefix("978") else { return nil }
        let base = String(isbn.dropFirst(3).dropLast())
        var sum = 0
        for (i, c) in base.enumerated() {
            guard let d = c.wholeNumberValue else { return nil }
            sum += d * (10 - i)
        }
        let check = (11 - (sum % 11)) % 11
        let checkChar = check == 10 ? "X" : "\(check)"
        return base + checkChar
    }

    var amazonCoverURL: String {
        guard let isbn10 else { return "" }
        return "https://images-na.ssl-images-amazon.com/images/P/\(isbn10).09.LZZZZZZZ.jpg"
    }

    var displayCoverURL: String {
        if let url = coverURL, !url.isEmpty { return url }
        return amazonCoverURL
    }

    var publishedYYYYMM: String {
        // Normalize various date formats to YYYYMM
        let digits = publishedDate.filter(\.isNumber)
        if digits.count >= 6 { return String(digits.prefix(6)) }
        return digits
    }
}

enum ReadStatus: String, CaseIterable {
    case tsundoku = "積読"
    case reading = "読書中"
    case finished = "読了"
}

enum BookCategory: String, CaseIterable {
    case novel = "小説"
    case nonfiction = "新書・実用書"
    case essay = "エッセイ"
    case manga = "漫画"
    case poetry = "詩集"
    case recipe = "レシピ"
}
