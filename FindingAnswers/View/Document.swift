/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
A struct that represents the contents of a textual document with a body and title.
*/

import Foundation

struct Document: Codable, Identifiable {
    var id = UUID()
    var title = "New Document"
    var body = "Type or paste document body here"
    var createdAt: Date = Date()
    var lastModified: Date = Date()
    var source: DocumentSource = .manual
    var isFavorite: Bool = false
    var questionCount: Int = 0
    var flashcardCount: Int = 0
    var userId: String?
    
    enum DocumentSource: String, Codable {
        case manual, camera, gallery, ocr
    }
    
    enum CodingKeys: String, CodingKey {
        case id, title, body, createdAt, lastModified, source, isFavorite, questionCount, flashcardCount, userId
    }
}
