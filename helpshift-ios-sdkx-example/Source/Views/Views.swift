//
//  Views.swift
//  Falcon
//
//  Created by Jaydeep Joshi on 01/07/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import PhotosUI
import SwiftUI
import UIKit

struct PhotoLibraryImagePicker: UIViewControllerRepresentable {
    let onImagePicked: (UIImage) -> Void
    let onCancel: (() -> Void)?

    init(onImagePicked: @escaping (UIImage) -> Void, onCancel: (() -> Void)? = nil) {
        self.onImagePicked = onImagePicked
        self.onCancel = onCancel
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        private let parent: PhotoLibraryImagePicker

        init(parent: PhotoLibraryImagePicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            guard let provider = results.first?.itemProvider,
                  provider.canLoadObject(ofClass: UIImage.self) else {
                picker.dismiss(animated: true) {
                    self.parent.onCancel?()
                }
                return
            }

            provider.loadObject(ofClass: UIImage.self) { image, _ in
                DispatchQueue.main.async {
                    picker.dismiss(animated: true) {
                        if let image = image as? UIImage {
                            self.parent.onImagePicked(image)
                        } else {
                            self.parent.onCancel?()
                        }
                    }
                }
            }
        }
    }
}

struct AdaptiveProminentButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.buttonStyle(.borderedProminent)
    }
}

extension View {
    func adaptiveProminentButtonStyle() -> some View {
        modifier(AdaptiveProminentButtonModifier())
    }
}

struct SafeLabeledContent<Label: View, Content: View>: View {
    @ViewBuilder let content: () -> Content
    @ViewBuilder let label: () -> Label

    var body: some View {
        if #available(iOS 16.0, *) {
            LabeledContent {
                content()
            } label: {
                label()
            }
        } else {
            HStack {
                label()
                    .foregroundColor(.secondary)

                Spacer(minLength: 16)

                content()
                    .multilineTextAlignment(.trailing)
            }
        }
    }
}

struct CheckmarkToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack {
                Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                    .foregroundStyle(configuration.isOn ? Color.indigo : Color(.systemGray3))
                    .font(.title3)
                configuration.label
            }
        }
        .buttonStyle(.plain)
    }
}

extension ToggleStyle where Self == CheckmarkToggleStyle {
    static var checkmark: CheckmarkToggleStyle { .init() }
}
