/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
Modern SwiftUI view that displays the list of documents in a beautiful card-based layout.
*/

import SwiftUI

struct DocumentsView: View {
    @StateObject private var viewModel = DocumentsViewModel()
    @State private var showingAddDocument = false
    
    var body: some View {
        NavigationView {
            ZStack {
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(UIColor.systemBackground),
                            Color(UIColor.secondarySystemBackground)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                }
                
                if viewModel.documents.isEmpty {
                    emptyStateView
                } else {
                    documentsListView
                }
            }
            .navigationTitle("Documents")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                        .font(.body.weight(.medium))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddDocument = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingAddDocument) {
                AddDocumentView()
                    .environmentObject(DataManager.shared)
            }
            
            // Detail placeholder for iPad split view
            WelcomeView()
        }
        .navigationViewStyle(.automatic)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 80))
                .foregroundColor(.blue.opacity(0.6))
            
            Text("No Documents Yet")
                .font(.title.bold())
                .foregroundColor(.primary)
            
            Text("Tap + to create your first document\nand start asking questions")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                showingAddDocument = true
            }) {
                Label("Create Document", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 15)
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(15)
            }
            .padding(.top, 10)
        }
        .padding()
    }
    
    private var documentsListView: some View {
        ScrollView(.vertical, showsIndicators: true) {
            LazyVStack(spacing: 16) {
                ForEach(Array(viewModel.documents.enumerated()), id: \.element.id) { index, document in
                    NavigationLink(destination: DocumentDetailView(
                        document: binding(for: document),
                        onDelete: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                if let idx = viewModel.documents.firstIndex(where: { $0.id == document.id }) {
                                    viewModel.documents.remove(at: idx)
                                }
                            }
                        }
                    )) {
                        DocumentCardView(document: document)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding()
        }
    }
    
    private func binding(for document: Document) -> Binding<Document> {
        guard let index = viewModel.documents.firstIndex(where: { $0.id == document.id }) else {
            fatalError("Document not found")
        }
        return $viewModel.documents[index]
    }
}

struct DocumentCardView: View {
    let document: Document
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
                
                Text(document.title)
                    .font(.title3.bold())
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.secondary)
            }
            
            Text(document.body)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

struct WelcomeView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.97, blue: 1.0),
                    Color.white
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "text.magnifyingglass")
                    .font(.system(size: 80))
                    .foregroundColor(.blue.opacity(0.6))
                
                Text("Select a Document")
                    .font(.title.bold())
                    .foregroundColor(.primary)
                
                Text("Choose a document from the list\nto ask questions about it")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}

class DocumentsViewModel: ObservableObject {
    @Published var documents: [Document] = [
        Document(title: "Fox & Dog", body: "The quick brown fox jumps over the lethargic dog.")
    ]
}

#Preview {
    DocumentsView()
}
