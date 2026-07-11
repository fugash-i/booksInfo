import SwiftUI
import AVFoundation

struct ScannerView: View {
    @Binding var scannedISBN: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            BarcodeCameraView(scannedISBN: $scannedISBN)
                .ignoresSafeArea()

            VStack {
                Spacer()
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.white, lineWidth: 2)
                    .frame(width: 280, height: 120)
                Spacer()
                Text("バーコードを枠内に合わせてください")
                    .foregroundStyle(.white)
                    .padding(.bottom, 40)
            }

            VStack {
                HStack {
                    Button("キャンセル") { dismiss() }
                        .foregroundStyle(.white)
                        .padding()
                    Spacer()
                }
                Spacer()
            }
        }
        .onChange(of: scannedISBN) { _, value in
            if value != nil { dismiss() }
        }
    }
}

// MARK: - UIViewRepresentable camera

struct BarcodeCameraView: UIViewRepresentable {
    @Binding var scannedISBN: String?

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let session = AVCaptureSession()

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else { return view }
        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { return view }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(context.coordinator, queue: .main)
        output.metadataObjectTypes = [.ean13, .ean8, .upce]

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        view.layer.addSublayer(preview)
        context.coordinator.previewLayer = preview
        context.coordinator.session = session

        DispatchQueue.global(qos: .userInitiated).async { session.startRunning() }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
    }

    func makeCoordinator() -> Coordinator { Coordinator(scannedISBN: $scannedISBN) }

    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        var scannedISBN: Binding<String?>
        var previewLayer: AVCaptureVideoPreviewLayer?
        var session: AVCaptureSession?

        init(scannedISBN: Binding<String?>) {
            self.scannedISBN = scannedISBN
        }

        func metadataOutput(_ output: AVCaptureMetadataOutput,
                            didOutput objects: [AVMetadataObject],
                            from connection: AVCaptureConnection) {
            guard scannedISBN.wrappedValue == nil,
                  let obj = objects.first as? AVMetadataMachineReadableCodeObject,
                  let value = obj.stringValue else { return }
            session?.stopRunning()
            scannedISBN.wrappedValue = value
        }
    }
}
