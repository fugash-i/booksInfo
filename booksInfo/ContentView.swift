import SwiftUI

struct ContentView: View {
    @State private var showScanner = false
    @State private var scannedISBN: String?
    @State private var fetchedBook: Book?
    @State private var showBookDetail = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var recentBooks: [Book] = []
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            scanTab
                .tabItem { Label("スキャン", systemImage: "barcode.viewfinder") }
                .tag(0)

            BookListView(recentBooks: $recentBooks)
                .tabItem { Label("履歴", systemImage: "list.bullet") }
                .tag(1)

            SettingsView()
                .tabItem { Label("設定", systemImage: "gear") }
                .tag(2)
        }
        .sheet(isPresented: $showScanner) {
            ScannerView(scannedISBN: $scannedISBN)
        }
        .sheet(item: $fetchedBook) { book in
            BookDetailView(book: book) {
                recentBooks.insert(book, at: 0)
            }
        }
        .onChange(of: scannedISBN) { _, isbn in
            guard let isbn else { return }
            scannedISBN = nil
            Task { await fetchBook(isbn: isbn) }
        }
    }

    private var scanTab: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "books.vertical.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.secondary)

                Button {
                    if ObsidianService.hasFolder() {
                        showScanner = true
                    } else {
                        errorMessage = "先に設定タブでObsidianフォルダを選択してください"
                    }
                } label: {
                    Label("バーコードをスキャン", systemImage: "barcode.viewfinder")
                        .font(.title3)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 32)

                if isLoading {
                    ProgressView("書籍情報を取得中…")
                }

                if let error = errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.callout)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()
            }
            .navigationTitle("BooksInfo")
        }
    }

    private func fetchBook(isbn: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let book = try await BookAPIService.fetch(isbn: isbn)
            fetchedBook = book
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
