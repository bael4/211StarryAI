//
//  GeneratePhotoFromPrompt.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//


import SwiftUI

struct GeneratePhotoFromPrompt: View, KeyboardReadable {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel
    
    @FocusState private var isFocused: Bool
    @Binding var prompt: String
    @State private var copied: Bool = false
    @State private var showStyle: Bool = false
    @State private var isKeyboardVisible: Bool = false
    @State private var keyboardHeight: CGFloat = 0
    @State private var hasClipboardContent: Bool = false
    @State private var selectedEffect: ImageTemplateEffect?
    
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
                    }
                    
                    stylesView
                    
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
        .background(Colors.background_primary.onTapGesture {
            isFocused.toggle()
            updateClipboardContent()
        })
        .hideKeyboardOnTap()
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
                    .padding(.bottom, keyboardHeight)
            }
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
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(promptCount <= Constants.maxCharacters ? Colors.white.opacity(0.4) : Color(hex: "#FF4D4D"))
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
    
    private var stylesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Style")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Colors.label_primary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button {
                        selectedEffect = nil
                    } label: {
                        VStack(spacing: 2) {
                            Group {
                                Image("circle.slash")
                            }
                            .frame(width: 80, height: 80)
                            .background(Colors.accent_secondary)
                            .overlay(content: {
                                if selectedEffect == nil {
                                    borderStyle
                                } else {
                                    Color.clear
                                }
                            })
                            .cornerRadius(14)
                            Text("No style")
                                .foregroundColor(Colors.label_primary)
                                .font(.system(size: 13, weight: .regular))
                        }
                    }
                    ForEach(photoGenerationViewModel.allTemplates) { effect in
                        let isSelected = selectedEffect == effect
                        Button {
                            selectedEffect = effect
                            photoGenerationViewModel.prompt.append(contentsOf: " \(effect.title)")
                        } label: {
                            VStack(spacing: 2) {
                                ImageTemplatePreview(effect: effect, isSelected: isSelected)
                                    .frame(width: 80, height: 80, alignment: .top)
                                    .overlay(content: {
                                        if isSelected {
                                            borderStyle
                                        } else {
                                            Color.clear
                                        }
                                    })
                                    .cornerRadius(14)
                                Text(effect.title)
                                    .lineLimit(1)
                                    .fixedSize()
                                    .foregroundColor(Colors.label_primary)
                                    .font(.system(size: 13, weight: .regular))
                            }
                        }
                    }
                }
            }
        }
    }

    private var keyboardToolbar: some View {
        HStack(spacing: 8) {
            Button(action: { isFocused.toggle() }) {
                Image(systemName: "chevron.down")
                    .frame(width: 32, height: 32)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Colors.white)
            }
            .padding(.horizontal, 8)
            .frame(height: 48)
            .background(Color(hex: "#565455"))
            .cornerRadius(4.6)
            
            GenerateButton(isEnabled: isEnable, action: {
                isFocused = false
                handleGenerate()
            }, tokenCost: 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Colors.background_primary)
    }

    private var borderStyle: some View {
        RoundedRectangle(cornerRadius: 14)
            .stroke(style: StrokeStyle(
                lineWidth: 2,
                dash: [8,8]
            ))
            .foregroundColor(Colors.accent_primary)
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
    
    func handleGenerate() {
        guard isEnable else { return }
        
        if !iapViewModel.isSubscribed {
            navigationManager.showSubView = true
            return
        }
        
        guard tokenManager.imageTokens > 2 else {
            navigationManager.showTokenView = true
            return
        }
        
        Task {
            await handleGeneration()
        }
    }

    private func handleGeneration() async {
        // Генерируем только по тексту
        await photoGenerationViewModel.generationWithPrompt()
    }

}

struct ImageTemplatePreview: View {

    let effect: ImageTemplateEffect
    let isSelected: Bool
    
    @State private var image: UIImage?
    @State private var isLoading = true
    
    var body: some View {
        GeometryReader { geo in
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .clipped()
            } else if isLoading {
                ProgressView()
            } else {
                Color.gray.opacity(0.2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cornerRadius(14)
        .onAppear {
            guard let url = URL(string: effect.preview) else {
                isLoading = false
                return
            }
            Task {
                if let cached = MediaCacheManager.shared.cachedImage(for: url) {
                    image = cached
                    isLoading = false
                } else {
                    _ = await MediaCacheManager.shared.fetchMedia(from: url)
                    image = MediaCacheManager.shared.cachedImage(for: url)
                    isLoading = false
                }
            }
        }
    }
}
