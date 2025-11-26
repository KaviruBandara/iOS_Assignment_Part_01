/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Helper type for BERTInput.swift that converts a string into tokens and their IDs.
*/

import NaturalLanguage

/// Struct that converts raw text into BERT-compatible tokens and their vocabulary IDs
/// Tokenization happens in two stages:
/// 1. Word tokenization: Split text into words using NaturalLanguage framework
/// 2. Wordpiece tokenization: Break words into subword units that exist in BERT's vocabulary
///
/// Example: "playing" → ["play", "##ing"] → [2652, 2075]
struct TokenizedString {
    /// Private storage for the token substrings
    /// These are the actual text pieces (words or wordpieces)
    private let _tokens: [Substring]
    
    /// Private storage for the vocabulary IDs corresponding to each token
    /// These are the integer IDs that BERT uses internally
    private let _tokenIDs: [Int]
    
    /// The original input string before tokenization
    /// Preserved so we can map token indices back to character positions
    let original: String
    
    /// Public accessor for the token substrings
    public var tokens: [Substring] { return _tokens }
    
    /// Public accessor for the token vocabulary IDs
    public var tokenIDs: [Int] { return _tokenIDs }
    
    /// Initializes a tokenized string by processing the input text
    /// Performs both word-level and wordpiece-level tokenization
    ///
    /// - Parameter string: The raw text to tokenize
    init(_ string: String) {
        // Store the original string for later reference
        original = string
        
        // Perform the two-stage tokenization process
        let tokenizationResult = TokenizedString.tokenize(string)
        
        // Store the resulting tokens and their IDs
        _tokens = tokenizationResult.tokens
        _tokenIDs = tokenizationResult.tokenIDs
    }
            
    /// Main tokenization method that orchestrates the two-stage process
    /// Stage 1: Split into words (e.g., "Hello world" → ["Hello", "world"])
    /// Stage 2: Split words into wordpieces (e.g., "playing" → ["play", "##ing"])
    ///
    /// - parameters:
    ///     - string: Input text to tokenize
    /// - returns: Tuple containing token substrings and their vocabulary identifier arrays
    private static func tokenize(_ string: String) -> (tokens: [Substring], tokenIDs: [Int]) {
        // Stage 1: Use NaturalLanguage framework to split into words
        let wordLevelTokens = extractWordTokens(from: string)
        
        // Stage 2: Break words into wordpieces and look up vocabulary IDs
        return extractWordpieceTokens(from: wordLevelTokens)
    }
    
    /// Stage 1: Segments raw text into word-level token substrings
    /// Uses Apple's NaturalLanguage framework for language-aware word boundary detection
    /// Handles punctuation, contractions, and various languages correctly
    ///
    /// Example: "Don't worry!" → ["Do", "n't", "worry", "!"]
    ///
    /// - parameters:
    ///     - rawString: Source text for tokenization
    /// - returns: Array of word token substrings
    /// - Tag: WordTokensFromRawString
    private static func extractWordTokens(from rawString: String) -> [Substring] {
        // Array to collect word tokens as we find them
        var extractedWords = [Substring]()

        // Create an NLTagger for linguistic analysis
        // NLTagger is Apple's framework for natural language processing
        let linguisticTagger = NLTagger(tagSchemes: [.tokenType])
        linguisticTagger.string = rawString

        // Enumerate through the string to find word boundaries
        // This handles complex cases like contractions, hyphenated words, etc.
        linguisticTagger.enumerateTags(
            in: rawString.startIndex..<rawString.endIndex,  // Process entire string
            unit: .word,                                      // Split by word boundaries
            scheme: .tokenType,                               // Use token type scheme
            options: [.omitWhitespace]                        // Skip whitespace tokens
        ) { (_, range) -> Bool in
            // Extract the substring at this word boundary
            extractedWords.append(rawString[range])
            
            // Return true to continue enumeration
            return true
        }

        return extractedWords
    }
    
    /// Stage 2: Decomposes word tokens into wordpiece subunits with vocabulary lookup
    /// Wordpiece tokenization handles out-of-vocabulary words by breaking them into smaller pieces
    /// This is a key innovation of BERT that allows it to handle any word
    ///
    /// Algorithm:
    /// 1. Try to find the entire word in vocabulary
    /// 2. If not found, try removing last character and repeat
    /// 3. When a match is found, mark it and continue with the remainder
    /// 4. Suffix pieces get "##" prefix (e.g., "##ing")
    ///
    /// Example: "playing" (not in vocab) → "play" (in vocab) + "##ing" (in vocab)
    ///
    /// - parameters:
    ///     - wordTokens: Array of word-level tokens from stage 1
    /// - returns: Tuple of wordpiece token arrays and their vocabulary identifier arrays
    /// - Tag: WordpieceTokens
    private static func extractWordpieceTokens(from wordTokens: [Substring]) -> (tokens: [Substring], tokenIDs: [Int]) {
        // Arrays to accumulate all wordpiece tokens and their IDs
        var wordpieceSequence = [Substring]()
        var wordpieceIdentifiers = [Int]()
        
        // Process each word token individually
        // Each word may produce one or more wordpieces
        for currentToken in wordTokens {
            // Skip tokens that are unreasonably long (> 100 characters)
            // These are likely errors or special content, mark as unknown
            guard currentToken.count <= 100 else {
                wordpieceSequence.append(currentToken)
                wordpieceIdentifiers.append(BERTVocabulary.unknownTokenIdentifier)
                continue
            }
            
            // Arrays to store wordpieces for this specific word
            var componentTokens = [Substring]()
            var componentIdentifiers = [Int]()

            // Start with the complete word and try to break it down
            var remainingToken = currentToken
            
            // Track whether we've found the first (root) wordpiece
            // This determines whether to add "##" prefix to subsequent pieces
            var hasRootToken = false

            // Keep processing until we've consumed the entire word
            while !remainingToken.isEmpty {
                // Determine if we need the "##" prefix
                // First piece has no prefix, subsequent pieces have "##"
                // Example: "playing" → "play" (no prefix) + "##ing" (with prefix)
                let wordpiecePrefix = hasRootToken ? "##" : ""
                
                // Create the lookup key: prefix + current substring, converted to lowercase
                // BERT vocabulary is case-insensitive (bert-base-uncased)
                let vocabularyLookupKey = Substring(wordpiecePrefix + remainingToken).lowercased()
                
                // Look up this wordpiece in the vocabulary
                let identifierResult = BERTVocabulary.tokenID(of: vocabularyLookupKey)
                
                // Check if we found a match in the vocabulary
                if identifierResult == BERTVocabulary.unknownTokenIdentifier {
                    // Not found - try a shorter version by removing the last character
                    // Example: "playing" not found → try "playin"
                    let shortenedToken = remainingToken.dropLast()

                    if shortenedToken.isEmpty {
                        // We've tried all possible substrings and found nothing
                        // Mark the entire word as unknown
                        componentTokens = [currentToken]
                        componentIdentifiers = [BERTVocabulary.unknownTokenIdentifier]
                        
                        // Exit the while loop for this word
                        break
                    }
                    
                    // Try again with the shortened version
                    remainingToken = shortenedToken
                } else {
                    // Success! We found a match in the vocabulary
                    
                    // Mark that we've found the root (first piece)
                    // Next pieces will need "##" prefix
                    hasRootToken = true
                    
                    // Save this wordpiece and its vocabulary ID
                    componentTokens.append(remainingToken)
                    componentIdentifiers.append(identifierResult)
                    
                    // Continue processing the remainder of the word
                    // Example: if we matched "play" from "playing", now process "ing"
                    remainingToken = currentToken.suffix(from: remainingToken.endIndex)
                }
            } // End of wordpiece decomposition loop for this word
            
            // Add all wordpieces from this word to the overall sequence
            // A single word may contribute multiple wordpieces
            wordpieceSequence += componentTokens
            wordpieceIdentifiers += componentIdentifiers
        } // End of word token iteration
        
        // Safety check: ensure tokens and IDs arrays are parallel
        // Every token must have a corresponding ID
        guard wordpieceSequence.count == wordpieceIdentifiers.count else {
            fatalError("Token and identifier arrays must have matching lengths")
        }
        
        // Return the complete wordpiece tokenization
        return (wordpieceSequence, wordpieceIdentifiers)
    }
}
