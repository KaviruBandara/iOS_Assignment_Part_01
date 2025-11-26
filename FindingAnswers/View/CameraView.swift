/*
StudyPal AI - Camera View with OCR

Abstract:
Camera interface with Vision framework for text extraction from images.
*/

import SwiftUI
import Vision
import VisionKit

struct CameraView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var selectedImage: UIImage?
    @State private var extractedText: String = ""
    @State private var isProcessing: Bool = false
    @State private var showingTextEditor = false
    @State private var documentTitle: String = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.appDarkNavy, Color.appDarkTeal, Color.appMidTeal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 70))
                            .foregroundColor(.appNeonGreen)
                            .shadow(color: .appNeonGreen.opacity(0.5), radius: 20)
                        
                        Text("Scan Document")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.appTextPrimary)
                        
                        Text("Capture text from images using AI")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                    }
                    .padding(.top, 40)
                    
                    // Options
                    VStack(spacing: 16) {
                        // Camera button
                        Button(action: { showingCamera = true }) {
                            HStack {
                                Image(systemName: "camera.fill")
                                    .font(.title2)
                                Text("Take Photo")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.appDarkNavy)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color.appLimeGreen, Color.appNeonGreen],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: .appNeonGreen.opacity(0.3), radius: 10, y: 5)
                        }
                        
                        // Gallery button
                        Button(action: { showingImagePicker = true }) {
                            HStack {
                                Image(systemName: "photo.fill")
                                    .font(.title2)
                                Text("Choose from Library")
                                    .font(.headline)
                            }
                            .foregroundColor(.appTextPrimary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.appCardDark)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.appNeonGreen.opacity(0.3), lineWidth: 1.5)
                            )
                            .shadow(color: Color.black.opacity(0.4), radius: 6, x: 0, y: 3)
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    // Preview if image selected
                    if let image = selectedImage {
                        VStack(spacing: 16) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 200)
                                .cornerRadius(12)
                                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                            
                            if isProcessing {
                                HStack {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .appNeonGreen))
                                    Text("Extracting text...")
                                        .foregroundColor(.appTextPrimary)
                                }
                            } else if !extractedText.isEmpty {
                                Button(action: { showingTextEditor = true }) {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                        Text("Text Extracted - Review")
                                            .font(.headline)
                                    }
                                    .foregroundColor(.appDarkNavy)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        LinearGradient(
                                            colors: [Color.appLimeGreen, Color.appNeonGreen],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(12)
                                    .shadow(color: .appNeonGreen.opacity(0.3), radius: 10, y: 5)
                                }
                            }
                        }
                        .padding(.horizontal, 30)
                    }
                    
                    Spacer()
                    
                    // Info
                    VStack(spacing: 8) {
                        HStack(spacing: 12) {
                            Image(systemName: "sparkles")
                                .foregroundColor(.appNeonGreen)
                            Text("AI-powered text recognition")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        HStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.appLimeGreen)
                            Text("All processing happens on your device")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.appNeonGreen)
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: .photoLibrary)
                    .onDisappear {
                        if selectedImage != nil {
                            extractText()
                        }
                    }
            }
            .sheet(isPresented: $showingCamera) {
                ImagePicker(image: $selectedImage, sourceType: .camera)
                    .onDisappear {
                        if selectedImage != nil {
                            extractText()
                        }
                    }
            }
            .sheet(isPresented: $showingTextEditor) {
                ExtractedTextEditorView(
                    extractedText: $extractedText,
                    documentTitle: $documentTitle,
                    onSave: saveDocument
                )
            }
        }
    }
    
    private func extractText() {
        guard let image = selectedImage else { return }
        
        isProcessing = true
        extractedText = ""
        
        guard let cgImage = image.cgImage else {
            isProcessing = false
            return
        }
        
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                DispatchQueue.main.async {
                    isProcessing = false
                }
                return
            }
            
            let recognizedStrings = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }
            
            DispatchQueue.main.async {
                extractedText = recognizedStrings.joined(separator: "\n")
                isProcessing = false
                
                if !extractedText.isEmpty {
                    // Auto-generate title from first line
                    let firstLine = extractedText.components(separatedBy: "\n").first ?? "Scanned Document"
                    documentTitle = String(firstLine.prefix(50))
                }
            }
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("Failed to perform text recognition: \(error)")
                DispatchQueue.main.async {
                    isProcessing = false
                }
            }
        }
    }
    
    private func saveDocument() {
        var newDocument = Document(
            title: documentTitle.isEmpty ? "Scanned Document" : documentTitle,
            body: extractedText
        )
        newDocument.source = .ocr
        
        dataManager.addDocument(newDocument)
        dismiss()
    }
}

// Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// Extracted Text Editor
struct ExtractedTextEditorView: View {
    @Binding var extractedText: String
    @Binding var documentTitle: String
    @Environment(\.dismiss) private var dismiss
    let onSave: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Title field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Document Title")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.secondary)
                    
                    TextField("Enter title", text: $documentTitle)
                        .textFieldStyle(.plain)
                        .font(.title3.bold())
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                        )
                }
                .padding(.horizontal)
                
                // Extracted text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Extracted Text")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.secondary)
                    
                    TextEditor(text: $extractedText)
                        .font(.body)
                        .frame(minHeight: 300)
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                        )
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.top)
            .navigationTitle("Review & Save")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                    }
                    .font(.body.weight(.semibold))
                    .disabled(extractedText.isEmpty)
                }
            }
        }
    }
}

#Preview {
    CameraView()
        .environmentObject(DataManager.shared)
}
