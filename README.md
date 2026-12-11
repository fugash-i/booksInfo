# booksInfo

書籍のISBNバーコードをiPhoneで読み取り、書誌情報を取得して Obsidian の読書ノートとして書き出す iOS アプリ(SwiftUI)。

- 書誌情報は OpenBD と Google Books API から取得する。
- Obsidian への書き出しは、ノートを置くフォルダを選んで行う。
- 構成は MVVM(`Models` / `Views` / `Services`)。

## ビルド

`booksInfo.xcodeproj` を Xcode で開き、実機を選んで実行する(バーコードの読み取りにカメラを使うため)。
