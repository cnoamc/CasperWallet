//
//  ReceiveView.swift
//  CherryWallet – Address + QR + Copy + Open in Explorer
//

import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

struct ReceiveView: View {
    let address: String
    @Environment(\.dismiss) private var dismiss
    @State private var showCopyAlert = false

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Receive SOL")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Share this address to receive SOL or tokens.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                if let img = qrImage(for: address) {
                    Image(uiImage: img)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220)
                        .padding()
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                Text(address)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(2)
                    .truncationMode(.middle)
                    .padding(.horizontal, 24)
                HStack(spacing: 20) {
                    Button(action: {
                        UIPasteboard.general.string = address
                        showCopyAlert = true
                    }) {
                        Label("Copy", systemImage: "doc.on.doc")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.accentPurple)
                    }
                    if let url = URL(string: "https://solscan.io/account/\(address)") {
                        Link(destination: url) {
                            Label("Open in Explorer", systemImage: "safari")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.accentPurple)
                        }
                    }
                }
                Spacer()
            }
            .padding(.top, 32)
            .alert("Copied", isPresented: $showCopyAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Address copied to clipboard.")
            }
        }
    }

    private func qrImage(for string: String) -> UIImage? {
        let data = Data(string.utf8)
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("H", forKey: "inputCorrectionLevel")
        guard let output = filter.outputImage else { return nil }
        let scale = 220 / output.extent.width
        let scaled = output.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        guard let cg = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}
