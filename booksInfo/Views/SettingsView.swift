import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @State private var hasFolder = ObsidianService.hasFolder()
    @State private var showPicker = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Obsidianフォルダ") {
                    HStack {
                        Image(systemName: hasFolder ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(hasFolder ? .green : .red)
                        Text(hasFolder ? "設定済み" : "未設定")
                        Spacer()
                        Button("選択") { showPicker = true }
                    }
                    Text("ObsidianのbookshelfフォルダをiCloud Drive内から選択してください")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let error = errorMessage {
                    Section {
                        Text(error).foregroundStyle(.red).font(.caption)
                    }
                }
            }
            .navigationTitle("設定")
            .sheet(isPresented: $showPicker) {
                FolderPickerView { url in
                    do {
                        try ObsidianService.saveBookmark(url: url)
                        hasFolder = true
                        errorMessage = nil
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
}

// MARK: - UIDocumentPickerViewController wrapper

struct FolderPickerView: UIViewControllerRepresentable {
    var onPicked: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPicked: onPicked) }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        var onPicked: (URL) -> Void
        init(onPicked: @escaping (URL) -> Void) { self.onPicked = onPicked }

        func documentPicker(_ controller: UIDocumentPickerViewController,
                            didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            onPicked(url)
        }
    }
}
