//
//  ConfigScreen.swift
//  Falcon
//
//  Created by Arif Ashraf on 24/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import SwiftUI
import UIKit
import HelpshiftX

struct ConfigScreen: View {
    @Binding var config: [String: Any]
    @State private var tags = ""
    @State private var configKey = ""
    @State private var configValue = ""
    @State private var cifKey = ""
    @State private var cifValue = ""
    @State private var selectedCifType = ""

    static let defaultConfig: [String: Any] = [
        "fullPrivacy": false,
        "tags": "",
        "enableContactUs": "ALWAYS",
        "enableFullPrivacy": false,
        "initiateChatOnLoad": false,
        "presentFullScreenOniPad": true,
        "conversationPrefillText": "Hi...!",
        "initialUserMessage": "Hello world..!",
        "cifs": defaultCifs,
        kHsLoadingConfig: defaultLoadingConfig,
    ]

    private static let defaultLoadingConfig: [String: Any] = [
        kHsLoadingThemePortraitImageSource: "hs_bg_portrait",
        kHsLoadingThemeLandscapeImageSource:"hs_bg_landscape",
        kHsLoadingThemeImageBlurRadius: 8,
        kHsLoadingThemeBackgroundGradientColors: ["#1B1F3B", "#4A3F8C"],
        kHsLoadingThemeIconColor: "#123123",
        kHsLoadingThemeActionColor: "#FF0000",
        kHsLoadingThemeImageOverlayColor: "#00000059",
    ]

    private static let defaultCifs: [String: Any] = [
        "joining_date": ["type": "date", "value": 1_505_927_361_535] as [String: Any],
        "stock_level": ["type": "number", "value": "667"],
        "employee_name": ["type": "singleline", "value": "Sweeney Todd"],
        "employee_address": ["type": "multiline", "value": "Sweeney Todd\nDemon Barber\nFleet Street"],
        "is_pro": ["type": "checkbox", "value": "true"],
    ]

    private static let cifTypes = ["singleline", "multiline", "number", "dropdown", "date", "checkbox"]
    private static let contactUsValues = ["ALWAYS", "AFTER_MARKING_ANSWER_UNHELPFUL", "AFTER_VIEWING_FAQS", "NEVER"]

    var body: some View {
        List {
            ConfigSetupCard(
                tags: $tags,
                config: $config,
                binding: binding
            )
            LoadingScreenConfigCard(
                config: $config,
                defaultLoadingConfig: Self.defaultLoadingConfig
            )
            CustomConfigSetupCard(
                configKey: $configKey,
                configValue: $configValue,
                config: $config,
                parseConfigValues: parseConfigValues
            )
            CustomIssueFieldCard(
                cifKey: $cifKey,
                cifValue: $cifValue,
                selectedCifType: $selectedCifType,
                config: $config,
                cifTypes: Self.cifTypes,
                parseConfigValues: parseConfigValues
            )
            ConfigPreviewCard(config: config) {
                tags = ""
                configKey = ""
                configValue = ""
                cifKey = ""
                cifValue = ""
                selectedCifType = ""
                config = [:]
            }
        }
        .tint(.indigo)
        .navigationTitle("Helpshift Config")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            tags = (config["tags"] as? [String])?.joined(separator: ",") ?? ""
            ensureLoadingConfigPresent()
        }
    }

    private func ensureLoadingConfigPresent() {
        if config[kHsLoadingConfig] == nil {
            config[kHsLoadingConfig] = Self.defaultLoadingConfig
        }
    }

    private func parseConfigValues(value: String) -> Any {
        if value.lowercased() == "true" { return true }
        if value.lowercased() == "false" { return false }
        if let intValue = Int(value) { return intValue }
        return value
    }

    func binding(for key: String) -> Binding<Bool> {
        Binding(
            get: { config[key] as? Bool ?? false },
            set: { config[key] = $0 }
        )
    }

    func binding(for key: String) -> Binding<String> {
        Binding(
            get: { config[key] as? String ?? "" },
            set: { config[key] = $0 }
        )
    }
}

private struct LoadingScreenConfigCard: View {
    @Binding var config: [String: Any]
    let defaultLoadingConfig: [String: Any]

    @State private var activeImagePicker: ImagePickerOrientation?
    @State private var imageImportError: String?
    @State private var portraitImageName = ""
    @State private var landscapeImageName = ""
    @State private var portraitImageSourceType: LoadingImageSourceType = .name
    @State private var landscapeImageSourceType: LoadingImageSourceType = .name

    private enum LoadingImageSourceType: String, CaseIterable, Identifiable {
        case name = "Name"
        case uiImage = "UIImage"
        case nsData = "NSData"
        case byteArray = "Byte Array"
        case fileURL = "File URL"

        var id: Self {
            self
        }
    }

    private enum ImagePickerOrientation: Identifiable, Equatable {
        case portrait
        case landscape

        var id: Self {
            self
        }

        var configKey: String {
            switch self {
            case .portrait: return kHsLoadingThemePortraitImageSource
            case .landscape: return kHsLoadingThemeLandscapeImageSource
            }
        }
    }

    private var loadingConfig: [String: Any] {
        config[kHsLoadingConfig] as? [String: Any] ?? defaultLoadingConfig
    }

    private var gradientColors: [String] {
        loadingConfig[kHsLoadingThemeBackgroundGradientColors] as? [String] ?? []
    }

    var body: some View {
        Section {
            orientationImageRow(
                title: "Portrait Background",
                source: loadingConfig[kHsLoadingThemePortraitImageSource],
                imageName: $portraitImageName,
                sourceType: $portraitImageSourceType,
                sourceTypeChanged: { updateSourceType(orientation: kHsLoadingThemePortraitImageSource,
                                                      sourceType: portraitImageSourceType) },
                pickAction: { presentImagePicker(for: .portrait) },
                applyNameAction: { updateImageSourceName(orientation: kHsLoadingThemePortraitImageSource,
                                                         imageName: portraitImageName) },
                clearAction: { updateImageSource(orientation: kHsLoadingThemePortraitImageSource, value: nil) }
            )
            orientationImageRow(
                title: "Landscape Background",
                source: loadingConfig[kHsLoadingThemeLandscapeImageSource],
                imageName: $landscapeImageName,
                sourceType: $landscapeImageSourceType,
                sourceTypeChanged: { updateSourceType(orientation: kHsLoadingThemeLandscapeImageSource,
                                                      sourceType: landscapeImageSourceType) },
                pickAction: { presentImagePicker(for: .landscape) },
                applyNameAction: { updateImageSourceName(orientation: kHsLoadingThemeLandscapeImageSource,
                                                         imageName: landscapeImageName) },
                clearAction: { updateImageSource(orientation: kHsLoadingThemeLandscapeImageSource, value: nil) }
            )

            if let imageImportError {
                Text(imageImportError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            colorPickerRow(
                title: "Gradient Start",
                hex: gradientColors.first ?? "#1B1F3B",
                onChange: { updateGradientColor(at: 0, hex: $0) }
            )
            colorPickerRow(
                title: "Gradient End",
                hex: gradientColors.count > 1 ? gradientColors[1] : "#4A3F8C",
                onChange: { updateGradientColor(at: 1, hex: $0) }
            )
            colorPickerRow(
                title: "Icon Color",
                hex: loadingConfig[kHsLoadingThemeIconColor] as? String ?? "#FFFFFF",
                onChange: { updateLoadingConfigValue(key: kHsLoadingThemeIconColor, value: $0) }
            )
            colorPickerRow(
                title: "Action Color",
                hex: loadingConfig[kHsLoadingThemeActionColor] as? String ?? "#000000",
                onChange: { updateLoadingConfigValue(key: kHsLoadingThemeActionColor, value: $0) }
            )
            colorPickerRow(
                title: "Image Overlay",
                hex: loadingConfig[kHsLoadingThemeImageOverlayColor] as? String ?? "#00000059",
                onChange: { updateLoadingConfigValue(key: kHsLoadingThemeImageOverlayColor, value: $0) }
            )

            HStack {
                Text("Blur Radius")
                Spacer()
                Stepper(
                    value: blurRadiusBinding,
                    in: 0 ... 50,
                    step: 1
                ) {
                    Text("\(Int(blurRadiusBinding.wrappedValue))")
                        .monospacedDigit()
                }
            }
            Button("Remove Loading Config", role: .destructive) {
                config.removeValue(forKey: kHsLoadingConfig)
                imageImportError = nil
                syncImageNameInputs()
            }
        } header: {
            SectionTitle(title: "Loading Screen", systemImage: "photo.on.rectangle.angled")
        }
        .sheet(item: $activeImagePicker) { picker in
            PhotoLibraryImagePicker(
                onImagePicked: { image in
                    handlePickedImage(image,
                                      orientation: picker.configKey,
                                      sourceType: picker == .portrait
                                          ? portraitImageSourceType
                                          : landscapeImageSourceType)
                    activeImagePicker = nil
                },
                onCancel: {
                    activeImagePicker = nil
                }
            )
        }
        .onAppear {
            syncImageNameInputs()
        }
    }

    private var blurRadiusBinding: Binding<Double> {
        Binding(
            get: {
                if let value = loadingConfig[kHsLoadingThemeImageBlurRadius] as? NSNumber {
                    return value.doubleValue
                }
                if let value = loadingConfig[kHsLoadingThemeImageBlurRadius] as? Double {
                    return value
                }
                if let value = loadingConfig[kHsLoadingThemeImageBlurRadius] as? Int {
                    return Double(value)
                }
                return 8
            },
            set: { updateLoadingConfigValue(key: kHsLoadingThemeImageBlurRadius, value: Int($0)) }
        )
    }

    private func orientationImageRow(
        title: String,
        source: Any?,
        imageName: Binding<String>,
        sourceType: Binding<LoadingImageSourceType>,
        sourceTypeChanged: @escaping () -> Void,
        pickAction: @escaping () -> Void,
        applyNameAction: @escaping () -> Void,
        clearAction: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))

            Picker("Source Type", selection: sourceType) {
                ForEach(LoadingImageSourceType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .onChange(of: sourceType.wrappedValue) { _ in
                sourceTypeChanged()
            }

            HStack(spacing: 12) {
                if let preview = LoadingScreenImageStore.previewImage(for: source) {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.15))
                        .frame(width: 56, height: 56)
                        .overlay {
                            Image(systemName: "photo")
                                .foregroundStyle(.secondary)
                        }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(LoadingScreenImageStore.displayName(for: source))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    if let sourceDescription = LoadingScreenImageStore.sourceDescription(for: source),
                       !sourceDescription.isBlank
                    {
                        Text(sourceDescription)
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundStyle(.tertiary)
                            .lineLimit(2)
                    }
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 8) {
                    if sourceType.wrappedValue != .name {
                        Button("Pick", action: pickAction)
                            .adaptiveProminentButtonStyle()
                    }
                    if source != nil {
                        Button("Clear", role: .destructive, action: clearAction)
                    }
                }
            }
            if sourceType.wrappedValue == .name {
                HStack {
                    TextField("Image name", text: imageName)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Button("Use Name", action: applyNameAction)
                        .adaptiveProminentButtonStyle()
                        .disabled(imageName.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func colorPickerRow(
        title: String,
        hex: String,
        onChange: @escaping (String) -> Void
    ) -> some View {
        let color = Color(hex: hex) ?? .white
        HStack {
            Text(title)
            Spacer()
            Text(hex)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
            ColorPicker("", selection: Binding(
                get: { color },
                set: { onChange($0.hexString) }
            ), supportsOpacity: true)
                .labelsHidden()
        }
    }

    private func handlePickedImage(
        _ image: UIImage,
        orientation: String,
        sourceType: LoadingImageSourceType
    ) {
        imageImportError = nil
        switch sourceType {
        case .name:
            return
        case .uiImage:
            updateImageSource(orientation: orientation, value: image)
        case .nsData:
            guard let imageData = pluginImageData(from: image) else {
                imageImportError = "Could not encode the selected image as NSData."
                return
            }
            updateImageSource(orientation: orientation, value: imageData)
        case .byteArray:
            guard let imageData = pluginImageData(from: image) else {
                imageImportError = "Could not encode the selected image as byte array."
                return
            }
            let byteArray: [NSNumber] = [UInt8](imageData).map { NSNumber(value: $0) }
            updateImageSource(orientation: orientation, value: byteArray)
        case .fileURL:
            guard let localPath = LoadingScreenImageStore.persistImage(image, orientation: orientation) else {
                imageImportError = "Could not save the selected image."
                return
            }
            updateImageSource(orientation: orientation,
                              value: URL(fileURLWithPath: localPath).absoluteString)
        }
    }

    private func pluginImageData(from image: UIImage) -> Data? {
        let maxDimension: CGFloat = 2048
        let scale = min(1, maxDimension / max(image.size.width, image.size.height))
        let targetSize = CGSize(width: image.size.width * scale,
                                height: image.size.height * scale)

        UIGraphicsBeginImageContextWithOptions(targetSize, true, 1)
        image.draw(in: CGRect(origin: .zero, size: targetSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return resizedImage?.jpegData(compressionQuality: 0.8)
    }

    private func presentImagePicker(for orientation: ImagePickerOrientation) {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
        DispatchQueue.main.async {
            activeImagePicker = orientation
        }
    }

    private func updateSourceType(orientation: String, sourceType: LoadingImageSourceType) {
        updateImageSource(orientation: orientation, value: nil)
        if orientation == kHsLoadingThemePortraitImageSource {
            portraitImageName = ""
            portraitImageSourceType = sourceType
        } else {
            landscapeImageName = ""
            landscapeImageSourceType = sourceType
        }
    }

    private func updateImageSourceName(orientation: String, imageName: String) {
        let trimmedName = imageName.trimmingCharacters(in: .whitespacesAndNewlines)
        updateImageSource(orientation: orientation, value: trimmedName.isEmpty ? nil : trimmedName)
    }

    private func updateImageSource(orientation: String, value: Any?) {
        var updatedLoadingConfig = loadingConfig
        if let value {
            updatedLoadingConfig[orientation] = value
        } else {
            updatedLoadingConfig.removeValue(forKey: orientation)
        }
        config[kHsLoadingConfig] = updatedLoadingConfig
        syncImageNameInputs()
    }

    private func syncImageNameInputs() {
        let portraitSource = loadingConfig[kHsLoadingThemePortraitImageSource]
        let landscapeSource = loadingConfig[kHsLoadingThemeLandscapeImageSource]
        portraitImageName = portraitSource as? String ?? ""
        landscapeImageName = landscapeSource as? String ?? ""
        portraitImageSourceType = sourceType(for: portraitSource)
        landscapeImageSourceType = sourceType(for: landscapeSource)
    }

    private func sourceType(for source: Any?) -> LoadingImageSourceType {
        if source is UIImage {
            return .uiImage
        }
        if source is Data {
            return .nsData
        }
        if source is [NSNumber] {
            return .byteArray
        }
        if let sourceURL = source as? URL, sourceURL.isFileURL {
            return .fileURL
        }
        if let source = source as? String,
           source.hasPrefix("/") || (URL(string: source)?.isFileURL == true)
        {
            return .fileURL
        }
        return .name
    }

    private func updateGradientColor(at index: Int, hex: String) {
        var colors = gradientColors
        if colors.count <= index {
            colors.append(contentsOf: Array(repeating: "#000000", count: index - colors.count + 1))
        }
        colors[index] = hex
        updateLoadingConfigValue(key: kHsLoadingThemeBackgroundGradientColors, value: colors)
    }

    private func updateLoadingConfigValue(key: String, value: Any) {
        var updatedLoadingConfig = loadingConfig
        updatedLoadingConfig[key] = value
        config[kHsLoadingConfig] = updatedLoadingConfig
    }
}

private struct SectionTitle: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
    }
}

private struct ConfigSetupCard: View {
    @Binding var tags: String
    @Binding var config: [String: Any]
    let binding: (String) -> Binding<String>

    var body: some View {
        Section {
            TextField("comma, separated, tags", text: $tags)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .onChange(of: tags) { newValue in
                    config["tags"] = newValue.components(separatedBy: ",").filter { !$0.isBlank }
                }
            TextField("Enter first message (auto send)", text: binding("initialUserMessage"))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            TextField("Conversation prefilled text (allow user editing)", text: binding("conversationPrefillText"))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            HStack {
                Toggle(isOn: Binding(
                    get: { config["fullPrivacy"] as? Bool ?? false },
                    set: { config["fullPrivacy"] = $0 }
                )) {
                    Text("Full Privacy")
                }.fixedSize()
                Spacer()
                Toggle(isOn: Binding(
                    get: { config["initiateChatOnLoad"] as? Bool ?? false },
                    set: { config["initiateChatOnLoad"] = $0 }
                )) {
                    Text("Chat On Load")
                }.fixedSize()
            }
            .font(.footnote)
        } header: {
            SectionTitle(title: "Config Setup", systemImage: "ticket.fill")
        }
    }
}

private struct CustomConfigSetupCard: View {
    @Binding var configKey: String
    @Binding var configValue: String
    @Binding var config: [String: Any]
    let parseConfigValues: (String) -> Any

    var body: some View {
        Section {
            HStack {
                TextField("key", text: $configKey)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                TextField("value", text: $configValue)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Add") {
                    config[configKey] = parseConfigValues(configValue)
                    configKey = ""
                    configValue = ""
                }
                .adaptiveProminentButtonStyle()
                .disabled(configKey.isEmpty || configValue.isEmpty)
            }
        } header: {
            SectionTitle(title: "Custom Config Setup", systemImage: "arrow.trianglehead.2.clockwise")
        }
    }
}

private struct CustomIssueFieldCard: View {
    @Binding var cifKey: String
    @Binding var cifValue: String
    @Binding var selectedCifType: String
    @Binding var config: [String: Any]
    let cifTypes: [String]
    let parseConfigValues: (String) -> Any
    @ScaledMetric private var cornerRadius: CGFloat = 8

    var body: some View {
        Section {
            HStack {
                Menu {
                    ForEach(cifTypes, id: \.self) { type in
                        Button(type) { selectedCifType = type }
                    }
                } label: {
                    HStack {
                        Text(selectedCifType.isEmpty ? "type" : selectedCifType)
                        Image(systemName: "chevron.down")
                            .font(.caption)
                    }
                    .fixedSize()
                }
                TextField("key", text: $cifKey)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                TextField("value", text: $cifValue)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Add") {
                    let entry: [String: Any] = ["type": selectedCifType, "value": parseConfigValues(cifValue)]
                    if var cifs = config["cifs"] as? [String: Any] {
                        cifs[cifKey] = entry
                        config["cifs"] = cifs
                    } else {
                        config["cifs"] = [cifKey: entry]
                    }
                    cifKey = ""
                    cifValue = ""
                }
                .adaptiveProminentButtonStyle()
                .disabled(cifKey.isEmpty || cifValue.isEmpty || selectedCifType.isBlank)
            }
        } header: {
            SectionTitle(title: "Custom Issue Field", systemImage: "arrow.trianglehead.2.clockwise")
        }
    }
}

private struct ConfigPreviewCard: View {
    let config: [String: Any]
    let onReset: () -> Void

    private var configJson: String {
        let previewConfig = jsonPreviewValue(config) as? [String: Any] ?? [:]
        return previewConfig.toJSONString() ?? "{}"
    }

    var body: some View {
        Section {
            Text(configJson)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
            Button("Reset Config", action: onReset)
                .frame(maxWidth: .infinity)
                .adaptiveProminentButtonStyle()
        } header: {
            HStack {
                SectionTitle(title: "Config Preview", systemImage: "play.display")
                Spacer()
                Button {
                    UIPasteboard.general.string = configJson
                } label: {
                    Image(systemName: "doc.on.doc")
                }
            }
        }
    }
}

private func jsonPreviewValue(_ value: Any) -> Any {
    switch value {
    case let image as UIImage:
        return "<UIImage>"
    case let dictionary as [String: Any]:
        return dictionary.mapValues(jsonPreviewValue)
    case let array as [Any]:
        return array.map(jsonPreviewValue)
    case is String, is NSNumber, is NSNull:
        return value
    default:
        return String(describing: value)
    }
}

#Preview {
    struct ConfigScreenWrapper: View {
        @State var config = [String: Any]()

        var body: some View {
            ConfigScreen(config: $config)
        }
    }
    return NavigationView { ConfigScreenWrapper() }
}
