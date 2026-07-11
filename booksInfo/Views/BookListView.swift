import SwiftUI

struct BookListView: View {
    @Binding var recentBooks: [Book]

    var body: some View {
        NavigationStack {
            if recentBooks.isEmpty {
                ContentUnavailableView(
                    "まだ登録した本はありません",
                    systemImage: "books.vertical",
                    description: Text("バーコードをスキャンして本を登録しましょう")
                )
            } else {
                List(recentBooks) { book in
                    HStack(spacing: 12) {
                        AsyncImage(url: URL(string: book.displayCoverURL)) { image in
                            image.resizable().scaledToFit()
                        } placeholder: {
                            Color.gray.opacity(0.2)
                        }
                        .frame(width: 40, height: 60)
                        .cornerRadius(3)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(book.title).font(.body)
                            Text(book.author).font(.caption).foregroundStyle(.secondary)
                            HStack(spacing: 4) {
                                Text(book.status.rawValue)
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(statusColor(book.status).opacity(0.2),
                                                in: Capsule())
                                Text(book.category.rawValue)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("登録履歴")
    }

    private func statusColor(_ status: ReadStatus) -> Color {
        switch status {
        case .tsundoku: return .orange
        case .reading: return .blue
        case .finished: return .green
        }
    }
}
