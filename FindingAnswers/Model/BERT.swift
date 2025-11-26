/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
Wrapper class for the BERT model that handles its input and output.
*/

import CoreML

/// Custom error types for question answering operations
/// Provides structured error handling with descriptive messages for different failure scenarios
enum QuestionAnsweringError: Error {
    /// Error when the Core ML model fails to load or initialize
    /// - Parameter String: Detailed error message from the system
    case modelLoadFailure(String)
    
    /// Error when input text exceeds BERT's maximum token capacity (384 tokens)
    /// - Parameter current: The actual number of tokens in the input
    /// - Parameter maximum: The maximum allowed token count
    case tokenLimitExceeded(current: Int, maximum: Int)
    
    /// Error when the model fails to generate a prediction
    /// This can occur due to invalid input format or model execution issues
    case predictionFailure
    
    /// Error when the model cannot identify a valid answer span in the document
    /// This happens when no suitable answer boundaries are found
    case invalidAnswerRange
    
    /// Human-readable error descriptions for each error case
    var description: String {
        switch self {
        case .modelLoadFailure(let details):
            return "Failed to initialize model: \(details)"
        case .tokenLimitExceeded(let current, let maximum):
            return "Input exceeds token limit (\(current)/\(maximum) tokens)"
        case .predictionFailure:
            return "Model prediction unsuccessful"
        case .invalidAnswerRange:
            return "Unable to locate valid answer"
        }
    }
}

/// Main wrapper class for BERT (Bidirectional Encoder Representations from Transformers) model
/// This class handles all interactions with the Core ML BERT model for question answering tasks
/// The model analyzes a document and extracts answers to specific questions
class BERT {
    /// Lazy-loaded Core ML BERT model instance
    /// The model is loaded on first access and cached for subsequent uses
    /// Uses BERTQAFP16 which is a 16-bit floating point optimized version for better performance
    private var mlModel: BERTQAFP16 {
        do {
            // Create default configuration for the Core ML model
            // This sets up compute units (CPU/GPU/Neural Engine) automatically
            let modelConfig = MLModelConfiguration()
            
            // Initialize and return the BERT model with the configuration
            return try BERTQAFP16(configuration: modelConfig)
        } catch {
            // Fatal error if model cannot be loaded - app cannot function without it
            fatalError("Model initialization failed: \(error.localizedDescription)")
        }
    }

    /// Main method to extract an answer from document text based on a provided question
    /// This implements the complete question-answering pipeline:
    /// 1. Tokenize and prepare input
    /// 2. Validate token limits
    /// 3. Run BERT model inference
    /// 4. Extract answer span from predictions
    /// 5. Map back to original text
    ///
    /// - parameters:
    ///     - question: The user's question as a natural language string
    ///     - document: The source document text that should contain the answer
    /// - returns: A substring containing the extracted answer, or an error message if extraction fails
    /// - Tag: FindAnswerForQuestionInDocument
    func findAnswer(for question: String, in document: String) -> Substring {
        // Step 1: Convert raw text into BERT-compatible token format
        // This involves word tokenization, wordpiece tokenization, and creating token IDs
        let processedInput = BERTInput(documentString: document, questionString: question)
        
        // Step 2: Validate that the combined input doesn't exceed BERT's 384 token limit
        // BERT has a fixed input size, so we must check before processing
        if processedInput.totalTokenSize > BERTInput.maxTokens {
            // Create a descriptive error with actual vs. maximum token counts
            let error = QuestionAnsweringError.tokenLimitExceeded(
                current: processedInput.totalTokenSize,
                maximum: BERTInput.maxTokens
            )
            return Substring(error.description)
        }
        
        // Step 3: Extract the prepared MLMultiArray inputs for the model
        // These are the tokenIDs and tokenTypes arrays formatted for Core ML
        guard let preparedInput = processedInput.modelInput else {
            // Return error if input preparation failed
            return Substring(QuestionAnsweringError.predictionFailure.description)
        }
        
        // Step 4: Execute the BERT model to get start and end logits
        // The model outputs probability distributions over all token positions
        // indicating where the answer likely starts and ends
        guard let modelOutput = try? mlModel.prediction(input: preparedInput) else {
            // Return error if model execution failed
            return Substring(QuestionAnsweringError.predictionFailure.description)
        }

        // Step 5: Analyze the logit outputs to find the most likely answer span
        // This searches for the highest-scoring valid start-end token pair
        guard let optimalAnswerIndices = extractOptimalAnswerIndices(
            from: modelOutput,
            withinRange: processedInput.documentRange
        ) else {
            // Return error if no valid answer span was found
            return Substring(QuestionAnsweringError.invalidAnswerRange.description)
        }

        // Step 6: Convert token indices back to character positions in the original text
        // Tokens are subword units, so we need to map back to the actual string indices
        let textTokens = processedInput.document.tokens
        let startPosition = textTokens[optimalAnswerIndices.start].startIndex
        let endPosition = textTokens[optimalAnswerIndices.end].endIndex
        
        // Step 7: Extract the final answer substring from the original document
        // This preserves the original formatting and capitalization
        let sourceText = processedInput.document.original
        return sourceText[startPosition..<endPosition]
    }
}
