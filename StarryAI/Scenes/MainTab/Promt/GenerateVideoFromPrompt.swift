//
//  GenerateVideoFromPrompt.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//


import SwiftUI

struct GenerateVideoFromPrompt: View, KeyboardReadable {
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    
    @FocusState private var isFocused: Bool
    @Binding var prompt: String
    @State private var copied: Bool = false
    @State private var selectedQuality: Quality = .medium
    @State private var isKeyboardVisible: Bool = false
    @State private var keyboardHeight: CGFloat = 0
    @State private var hasClipboardContent: Bool = false
    
    private enum Constants {
        static let maxCharacters = 200
    }
    
    private var trimmedPrompt: String {
        prompt.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var isEmpty: Bool {
        trimmedPrompt.isEmpty
    }
    
    private var promptCount: Int {
        trimmedPrompt.count
    }
    
    private var isEnable: Bool {
        !isEmpty && prompt.count <= Constants.maxCharacters
    }

    private var selectedImage: UIImage? {
        videoGenerationViewModel.selectedGalleryImageForPrompt ?? videoGenerationViewModel.selectedCameraImageForPrompt
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ScrollView(.vertical, showsIndicators: false) {
                TextField("", text: $prompt, axis: .vertical)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Colors.label_primary)
                    .focused($isFocused)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .frame(height: 232)
                    .placeholder(when: isEmpty, alignment: .topLeading) {
                        Text("Enter a description to start creating your video")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundColor(Colors.label_primary.opacity(0.4))
                            .background(
                                Colors.background_primary.onTapGesture {
                                    isFocused.toggle()
                                    updateClipboardContent()
                                }
                            )
                    }
                    .hideKeyboardOnTap()
                    .background(
                        Colors.background_primary.onTapGesture {
                            isFocused.toggle()
                            updateClipboardContent()
                        }
                    )
                
                VStack(alignment: .leading, spacing: 20) {
                    
                    HStack {
                        characterCounter
                        Spacer()
                    }
                    
                    HStack {
                        actionButtons
                        Spacer()
                        resolutionButtons
                    }
                    
                    imagePreview(image: selectedImage)
                    
                    if !isKeyboardVisible {
                        HStack {
                            AppButton(title: "") {}.opacity(0)
                            Spacer()
                            GenerateButton(isEnabled: isEnable, action: {
                                isFocused = false
                                handleGenerate()
                            }, tokenCost: 1)
                        }
                    }
                    
                }
                
            }
            
        }
        .padding(.horizontal, 16)
        .overlay(alignment: .top) {
            if copied { Image("notificationSnack") }
        }
        .onReceive(keyboardPublisher) { newValue in
            isKeyboardVisible = newValue 
        }
        .onReceive(keyboardHeightPublisher) { height in
            keyboardHeight = height
        }
        .overlay(alignment: .bottom) {
            if isKeyboardVisible {
                keyboardToolbar
            }
        }
    }
    
    private func imagePreview(image: UIImage?) -> some View {
        VStack(spacing: 4) {
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .cornerRadius(8)
                    .clipped()
                    .overlay(alignment: .topTrailing) {
                        Button {
                            videoGenerationViewModel.selectedGalleryImageForPrompt = nil
                            videoGenerationViewModel.selectedCameraImageForPrompt = nil
                        } label: {
                            Image(systemName: "multiply")
                                .foregroundColor(Colors.white)
                                .font(.system(size: 18, weight: .regular))
                                .frame(width: 24, height: 24)
                                .padding(2)
                        }
                    }
            } else {
                Button {
                    navigationManager.showPhotoRecommendationForVideo = true
                } label: {
                    VStack(spacing: 4) {
                        Image("tray.and.arrow.down.fill")
                        Text("Add Photo")
                            .foregroundColor(Colors.label_primary.opacity(0.8))
                            .font(.system(size: 13, weight: .semibold))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 140)
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(style: StrokeStyle(
                    lineWidth: 1,
                    dash: [8,8]
                ))
                .foregroundColor(Colors.accent_primary.opacity(0.4))
        }
    }
    
    private func iconButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .foregroundColor(Colors.white)
                .font(.system(size: 12, weight: .regular))
                .frame(width: 32, height: 32)
                .background(Colors.background_primary.opacity(0.4))
                .clipShape(.circle)
        }
    }
    
    private var characterCounter: some View {
        HStack(spacing: .zero) {
            Text("\(promptCount)/\(Constants.maxCharacters)")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(promptCount <= Constants.maxCharacters ? Colors.label_primary.opacity(0.4) : Color(hex: "#FF4D4D"))
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 10) {
            if hasClipboardContent {
                pasteButton
            }
            if !isEmpty {
                RemoveButton(isEnable: true) {
                    prompt = ""
                    isFocused = false
                }
                CopyButton(isEnable: true) { handleCopy() }
            }
        }
    }
    
    private var pasteButton: some View {
        Button(action: handlePaste) {
            Text("Paste")
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Colors.label_primary)
                .padding(.horizontal, 8)
                .frame(height: 32)
                .background(Colors.accent_secondary)
                .cornerRadius(40)
        }
    }
    
    private var resolutionButtons: some View {
        HStack(alignment: .center, spacing: 8) {
            ForEach(Quality.allCases, id: \.self) { quality in
                QualityButton(quality: quality, isSelected: selectedQuality == quality) {
                    selectedQuality = quality
                }
            }
        }
    }

    private var keyboardToolbar: some View {
        HStack(spacing: 8) {
            Button(action: { isFocused.toggle() }) {
                Image(systemName: "chevron.down")
                    .frame(width: 32, height: 32)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Colors.label_primary)
            }
            .frame(width: 48, height: 48)
            .background(Color(hex: "#EBEDF0"))
            .clipShape(.circle)
            GenerateButton(isEnabled: isEnable, action: {
                isFocused = false
                handleGenerate()
            }, tokenCost: 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Colors.background_primary)
    }
    
    private func updateClipboardContent() {
        hasClipboardContent = UIPasteboard.general.hasStrings && !(UIPasteboard.general.string?.isEmpty ?? true)
    }
    
    private func handleCopy() {
        guard !prompt.isEmpty else { return }
        UIPasteboard.general.string = prompt
        withAnimation { copied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                copied = false
                updateClipboardContent()
            }
        }
    }
    
    private func handlePaste() {
        guard let clipboardText = UIPasteboard.general.string, !clipboardText.isEmpty else { return }
        let remainingChars = Constants.maxCharacters - prompt.count
        let textToAdd = remainingChars > 0 ? String(clipboardText.prefix(remainingChars)) : ""
        guard !textToAdd.isEmpty else { return }
        withAnimation(.easeInOut) {
            prompt += textToAdd
        }
    }
    
    private func handleGenerate() {
        guard isEnable else { return }
        guard iapViewModel.isSubscribed else {
            navigationManager.showSubView = true
            return
        }
        guard tokenManager.videoTokens >= selectedQuality.tokenCost else {
            navigationManager.showTokenView = true
            return
        }
        Task {
            if let image = selectedImage {
                await videoGenerationViewModel.generateFromPromptAndImage(selectedImage: image, quality: selectedQuality)
            } else {
                await videoGenerationViewModel.generateWithPrompt(quality: selectedQuality)
            }
        }
    }
}
