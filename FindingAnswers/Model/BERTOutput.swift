/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Provides helper types for the BERT model's outputs.
*/

import CoreML

/// Extension to Array for finding indices of largest elements
/// This is used to efficiently identify the most promising answer positions
/// without having to sort the entire array
extension Array where Element: Comparable {
    /// Retrieves indices of the top K largest elements in the array
    /// This is more efficient than fully sorting when we only need a few top elements
    /// Used to find the most likely start and end positions for answers
    ///
    /// - parameters:
    ///     - k: Maximum number of indices to return (default: 10)
    /// - returns: Array of integer indices corresponding to the largest elements
    func topKIndices(_ k: Int = 10) -> [Int] {
        // Ensure we don't request more elements than exist in the array
        let limitedCount = Swift.min(k, self.count)
        
        // Create (index, value) pairs and sort by value in descending order
        // This preserves the original indices while sorting by element values
        let indexedElements = enumerated().sorted { $0.element > $1.element }
        
        // Take only the top K elements after sorting
        let topKElements = indexedElements[0..<limitedCount]
        
        // Extract just the indices, discarding the values
        return topKElements.map { $0.offset }
    }
}

/// Extension to MLMultiArray for convenient conversion to Swift arrays
/// MLMultiArray is Core ML's container for multi-dimensional data
/// This extension makes it easier to work with the data in Swift
extension MLMultiArray {
    /// Converts multi-array data to native Swift Double array
    /// This is necessary because BERT model outputs are MLMultiArrays,
    /// but we need standard Swift arrays for processing
    ///
    /// - returns: Array of Double values containing all elements from the MLMultiArray
    func toDoubleArray() -> [Double] {
        // Access the underlying memory buffer of the MLMultiArray
        // bindMemory interprets the raw bytes as Double values
        let mutablePtr = dataPointer.bindMemory(to: Double.self, capacity: count)
        
        // Create a safe buffer pointer for reading the data
        // UnsafeBufferPointer provides bounds-checked access
        let bufferPtr = UnsafeBufferPointer(start: mutablePtr, count: count)
        
        // Convert the buffer to a standard Swift array
        return Array(bufferPtr)
    }
}

/// Extension to BERT class for processing model output
/// These methods analyze the logit scores to determine answer boundaries
extension BERT {
    /// Extracts optimal answer span indices from model prediction output
    /// BERT outputs two arrays of logits (log probabilities):
    /// - startLogits: probability that each token is the START of the answer
    /// - endLogits: probability that each token is the END of the answer
    /// This method finds the best valid start-end pair
    ///
    /// - parameters:
    ///     - prediction: Model output containing start and end logit arrays (384 values each)
    ///     - withinRange: Valid token range to search within (excludes question tokens)
    /// - returns: Tuple containing start and end token indices, or nil if no valid answer found
    /// - Tag: BestLogitIndices
    func extractOptimalAnswerIndices(from prediction: BERTQAFP16Output, withinRange range: Range<Int>) -> (start: Int, end: Int)? {
        // Step 1: Convert Core ML's MLMultiArray format to Swift arrays
        // This makes the data easier to work with in Swift
        let startLogitScores = prediction.startLogits.toDoubleArray()
        let endLogitScores = prediction.endLogits.toDoubleArray()
        
        // Step 2: Extract only the logits corresponding to document tokens
        // The full arrays include question tokens and padding, which we ignore
        // We only want to find answers within the document portion
        let documentStartScores = Array(startLogitScores[range])
        let documentEndScores = Array(endLogitScores[range])
        
        // Step 3: Pre-filter to top 20 candidates for efficiency
        // Instead of checking all ~380 possible positions, we only check the most promising ones
        // This reduces computation from O(n²) to O(20²) = 400 comparisons
        let candidateStartPositions = documentStartScores.topKIndices(20)
        let candidateEndPositions = documentEndScores.topKIndices(20)
        
        // Step 4: Find the optimal start-end combination
        // This searches through all valid pairs of candidate positions
        // and selects the one with the highest combined score
        let optimalPair = computeOptimalLogitPair(
            startScores: documentStartScores,
            candidateStarts: candidateStartPositions,
            endScores: documentEndScores,
            candidateEnds: candidateEndPositions
        )
        
        // Step 5: Validate the result
        // Negative indices indicate that no valid answer was found
        guard optimalPair.start >= 0 && optimalPair.end >= 0 else {
            return nil
        }
        
        return optimalPair
    }
    
    /// Computes the optimal start-end index pair with maximum combined logit score
    /// This implements a greedy search algorithm to find the best answer span
    /// The score for a span is the sum of its start logit and end logit
    ///
    /// Algorithm:
    /// 1. Only consider pre-filtered candidate positions (top 20 for each)
    /// 2. Ensure end comes after start (valid span constraint)
    /// 3. Select the pair with the highest combined score
    ///
    /// - parameters:
    ///     - startScores: Complete array of start position logits for all document tokens
    ///     - candidateStarts: Pre-filtered high-scoring start indices (top 20)
    ///     - endScores: Complete array of end position logits for all document tokens
    ///     - candidateEnds: Pre-filtered high-scoring end indices (top 20)
    /// - returns: Tuple with optimal start and end indices (or -1, -1 if none found)
    private func computeOptimalLogitPair(
        startScores: [Double],
        candidateStarts: [Int],
        endScores: [Double],
        candidateEnds: [Int]
    ) -> (start: Int, end: Int) {
        
        // Total number of token positions in the document
        let totalPositions = startScores.count
        
        // Initialize tracking variables for the best answer found so far
        var maxCombinedScore = -Double.infinity  // Start with worst possible score
        var optimalStartIdx = -1  // -1 indicates no answer found yet
        var optimalEndIdx = -1
                
        // Outer loop: iterate through all candidate start positions
        for startIdx in 0..<totalPositions where candidateStarts.contains(startIdx) {
            // Inner loop: iterate through all candidate end positions
            // Constraint: end must come at or after start (startIdx..<totalPositions)
            for endIdx in startIdx..<totalPositions where candidateEnds.contains(endIdx) {
                // Calculate combined score for this start-end pair
                // Higher scores indicate more confident predictions
                let combinedScore = startScores[startIdx] + endScores[endIdx]
                
                // Update our best answer if this pair has a higher score
                if combinedScore > maxCombinedScore {
                    maxCombinedScore = combinedScore
                    optimalStartIdx = startIdx
                    optimalEndIdx = endIdx
                }
            }
        }
        
        // Return the best start-end pair found
        // Will be (-1, -1) if no valid candidates were found
        return (optimalStartIdx, optimalEndIdx)
    }
}
