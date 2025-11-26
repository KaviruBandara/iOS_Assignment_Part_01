/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Abstracts the BERT vocabulary setup to two tokenID methods and four constants.
*/

import Foundation

/// Struct managing BERT's vocabulary system
/// BERT uses a fixed vocabulary of 30,522 tokens (words and wordpieces)
/// Each token has a unique integer ID that the model uses for processing
/// This struct provides lookup functionality to convert text tokens to IDs
struct BERTVocabulary {
    /// Token ID for unknown/out-of-vocabulary words
    /// Used when a word is not found in BERT's vocabulary
    /// Value: 100
    static let unknownTokenIdentifier = vocabularyMapping["[UNK]"]!
    
    /// Token ID for padding tokens
    /// Used to fill unused positions in the fixed-length input (384 tokens)
    /// Value: 0
    static let paddingTokenIdentifier = vocabularyMapping["[PAD]"]!
    
    /// Token ID for separator tokens
    /// Used to mark boundaries between question and document segments
    /// Value: 102
    static let separatorTokenIdentifier = vocabularyMapping["[SEP]"]!
    
    /// Token ID for classification start token
    /// Always placed at the beginning of every BERT input sequence
    /// Value: 101
    static let classificationStartIdentifier = vocabularyMapping["[CLS]"]!

    /// Retrieves token identifier for a given word or wordpiece string
    /// This is a convenience wrapper that converts String to Substring
    /// and calls the main tokenID lookup method
    ///
    /// - parameters:
    ///     - string: Word or wordpiece as String (e.g., "hello" or "##ing")
    /// - returns: Corresponding token identifier (0-30521), or unknownTokenIdentifier if not found
    static func tokenID(of string: String) -> Int {
        // Convert to Substring for efficient processing
        let tokenSubstring = Substring(string)
        return tokenID(of: tokenSubstring)
    }

    /// Retrieves token identifier for a given word or wordpiece substring
    /// This is the main lookup method that searches the vocabulary dictionary
    /// Returns the unknown token ID if the token is not in the vocabulary
    ///
    /// - parameters:
    ///     - token: Word or wordpiece as Substring (e.g., "hello" or "##ing")
    /// - returns: Corresponding token identifier (0-30521), or unknownTokenIdentifier (100) if not found
    static func tokenID(of token: Substring) -> Int {
        // Use unknown token ID as fallback for out-of-vocabulary words
        let fallbackIdentifier = BERTVocabulary.unknownTokenIdentifier
        
        // Look up the token in the vocabulary dictionary
        // Returns the ID if found, otherwise returns the unknown token ID
        return BERTVocabulary.vocabularyMapping[token] ?? fallbackIdentifier
    }

    /// Private initializer to prevent instantiation
    /// This struct only provides static methods and properties
    private init() { }
    
    /// The main vocabulary dictionary loaded at app startup
    /// Maps each token (word or wordpiece) to its unique integer ID
    /// This is loaded once and cached for the lifetime of the app
    private static let vocabularyMapping = loadVocabulary()
    
    /// Loads BERT's vocabulary from the bundled text file into memory
    /// The vocabulary file contains 30,522 lines, one token per line
    /// Line number corresponds to token ID (0-indexed)
    /// Format: [PAD], [UNK], [CLS], [SEP], then regular words and wordpieces
    ///
    /// - returns: Dictionary mapping token substrings to integer identifiers (0-30521)
    /// - Tag: LoadVocabulary
    private static func loadVocabulary() -> [Substring: Int] {
        // Name of the vocabulary file in the app bundle
        let vocabularyFileName = "bert-base-uncased-vocab"
        
        // Expected number of tokens in BERT's vocabulary
        // This is a fixed size for the bert-base-uncased model
        let requiredVocabSize = 30_522
        
        // Step 1: Locate the vocabulary file in the app bundle
        guard let fileURL = Bundle.main.url(forResource: vocabularyFileName, withExtension: "txt") else {
            fatalError("Vocabulary resource file not found")
        }
        
        // Step 2: Read the entire file contents as a string
        guard let vocabularyFileContent = try? String(contentsOf: fileURL) else {
            fatalError("Unable to read vocabulary file contents")
        }
        
        // Step 3: Split the file into individual tokens (one per line)
        let vocabularyTokens = vocabularyFileContent.split(separator: "\n")
        
        // Step 4: Validate that we have the correct number of tokens
        guard vocabularyTokens.count == requiredVocabSize else {
            fatalError("Vocabulary size mismatch: expected \(requiredVocabSize)")
        }
        
        // Step 5: Validate file format by checking first and last tokens
        // First token should be [PAD] (ID 0)
        // Last token should be ##～ (a Japanese wordpiece, ID 30521)
        guard vocabularyTokens.first! == "[PAD]" && vocabularyTokens.last! == "##～" else {
            fatalError("Vocabulary file format validation failed")
        }

        // Step 6: Create a range of IDs from 0 to 30521
        let identifierRange = 0..<vocabularyTokens.count
        
        // Step 7: Create dictionary by zipping tokens with their IDs
        // This creates pairs like ("[PAD]", 0), ("[UNK]", 100), ("hello", 7592), etc.
        let tokenToIdentifierMap = Dictionary(uniqueKeysWithValues: zip(vocabularyTokens, identifierRange))
        return tokenToIdentifierMap
    }
}
