/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Provides helper types for the BERT model's inputs.
*/

import CoreML

/// Struct responsible for preparing and formatting input data for the BERT model
/// BERT requires a very specific input format:
/// - Fixed length of 384 tokens
/// - Two input arrays: token IDs and token types
/// - Special sentinel tokens to mark boundaries
/// - Sequence format: [CLS] question [SEP] document [SEP] [PAD]...
struct BERTInput {
    /// Maximum token capacity for BERT model processing
    /// This is a fixed constraint of the BERT architecture
    /// Inputs longer than this must be truncated or rejected
    static let maxTokens = 384
    
    /// Number of sentinel tokens before the document begins
    /// These are: [CLS] (classification token) and [SEP] (separator after question)
    static private let preDocumentTokens = 2
    
    /// Total number of special sentinel tokens in the entire sequence
    /// These are: [CLS] at start, [SEP] after question, [SEP] after document
    static private let sentinelTokenCount = 3

    /// The prepared input ready for the Core ML model
    /// Contains both token IDs and token types as MLMultiArrays
    /// Will be nil if input exceeds token limit
    var modelInput: BERTQAFP16Input?

    /// Tokenized version of the user's question
    let question: TokenizedString
    
    /// Tokenized version of the document to search
    let document: TokenizedString

    /// Index position where document tokens begin in the full sequence
    /// Used to identify which part of the output corresponds to the document
    private let documentStartPosition: Int

    /// Range of indices corresponding to document tokens in the sequence
    /// This is used to restrict answer search to only the document portion
    /// (we don't want to extract answers from the question itself)
    var documentRange: Range<Int> {
        return documentStartPosition..<documentStartPosition + document.tokens.count
    }
    
    /// Total number of tokens needed for this input
    /// Includes: sentinel tokens + question tokens + document tokens
    /// Does NOT include padding (padding is added to reach maxTokens)
    var totalTokenSize: Int {
        return BERTInput.sentinelTokenCount + document.tokens.count + question.tokens.count
    }
    
    /// Initializes BERT input by tokenizing and formatting the question and document
    /// This performs the complete input preparation pipeline:
    /// 1. Tokenize text into wordpieces
    /// 2. Convert tokens to vocabulary IDs
    /// 3. Add sentinel tokens ([CLS], [SEP])
    /// 4. Create token type array (0 for question, 1 for document)
    /// 5. Pad to fixed length (384 tokens)
    /// 6. Convert to MLMultiArray format for Core ML
    ///
    /// - Tag: BERTInputInitializer
    init(documentString: String, questionString: String) {
        // Step 1: Tokenize the document text
        // This breaks it into words, then into wordpieces, then into vocabulary IDs
        document = TokenizedString(documentString)
        
        // Step 2: Tokenize the question text
        question = TokenizedString(questionString)

        // Step 3: Calculate where document tokens will start in the final sequence
        // Position = [CLS] (1) + question tokens (n) + [SEP] (1)
        documentStartPosition = BERTInput.preDocumentTokens + question.tokens.count
        
        // Step 4: Check if input is too long
        // If so, exit early and leave modelInput as nil
        guard totalTokenSize < BERTInput.maxTokens else {
            return
        }
        
        // Step 5: Build the token ID array
        // This array tells BERT which vocabulary words are in the input
        // Format: [CLS] question_tokens [SEP] document_tokens [SEP] [PAD] [PAD] ...
        
        // Start with the [CLS] classification token (required by BERT)
        var tokenIdentifiers = [BERTVocabulary.classificationStartIdentifier]
        
        // Add all question token IDs
        tokenIdentifiers += question.tokenIDs
        
        // Add separator token to mark end of question
        tokenIdentifiers += [BERTVocabulary.separatorTokenIdentifier]
        
        // Add all document token IDs
        tokenIdentifiers += document.tokenIDs
        
        // Add separator token to mark end of document
        tokenIdentifiers += [BERTVocabulary.separatorTokenIdentifier]
        
        // Fill remaining positions with padding tokens to reach exactly 384 tokens
        // Padding tokens are ignored by the model
        let paddingCount = BERTInput.maxTokens - tokenIdentifiers.count
        tokenIdentifiers += Array(repeating: BERTVocabulary.paddingTokenIdentifier, count: paddingCount)

        // Verify we have exactly 384 tokens (safety check)
        guard tokenIdentifiers.count == BERTInput.maxTokens else {
            fatalError("Token identifier array has incorrect length")
        }
        
        // Step 6: Build the token type array (also called segment IDs)
        // This array tells BERT which tokens belong to the question vs. document
        // Type 0 = question/special tokens, Type 1 = document tokens
        // This helps BERT distinguish between the two text segments
        
        // Set type 0 for: [CLS] + question tokens + [SEP]
        var tokenTypeArray = Array(repeating: 0, count: documentStartPosition)
        
        // Set type 1 for all document tokens
        // This is the key distinction that helps BERT understand the input structure
        tokenTypeArray += Array(repeating: 1, count: document.tokens.count)
        
        // Set type 0 for: [SEP] after document + all padding tokens
        let typePaddingCount = BERTInput.maxTokens - tokenTypeArray.count
        tokenTypeArray += Array(repeating: 0, count: typePaddingCount)

        // Verify we have exactly 384 type values (safety check)
        guard tokenTypeArray.count == BERTInput.maxTokens else {
            fatalError("Token type array has incorrect length")
        }

        // Step 7: Convert Swift arrays to Core ML's MLMultiArray format
        // MLMultiArray is the data structure Core ML models expect
        let identifierMultiArray = try? MLMultiArray(tokenIdentifiers)
        let typeMultiArray = try? MLMultiArray(tokenTypeArray)
        
        // Step 8: Validate that MLMultiArray creation succeeded
        // These should never fail, but we check to be safe
        guard let identifierInput = identifierMultiArray else {
            fatalError("Failed to create token identifier MLMultiArray")
        }
        
        guard let typeInput = typeMultiArray else {
            fatalError("Failed to create token type MLMultiArray")
        }

        // Step 9: Package both arrays into the BERT input structure
        // The model requires both arrays to understand the input:
        // - wordIDs: which vocabulary tokens are present
        // - wordTypes: which tokens are question (0) vs document (1)
        let preparedInput = BERTQAFP16Input(wordIDs: identifierInput,
                                            wordTypes: typeInput)
        self.modelInput = preparedInput
    }
}
