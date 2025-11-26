# Refactoring Quick Reference Guide

## Variable & Method Name Mappings

### BERT.swift
| Original | Refactored |
|----------|------------|
| `bertModel` | `mlModel` |
| `bestLogitIndices` | `optimalAnswerIndices` |
| `documentTokens` | `textTokens` |
| `answerStart` | `startPosition` |
| `answerEnd` | `endPosition` |
| `originalText` | `sourceText` |
| `bertInput` | `processedInput` |
| `modelInput` | `preparedInput` |
| `prediction` | `modelOutput` |
| `bestLogitsIndices()` | `extractOptimalAnswerIndices()` |

**New Addition:** `QuestionAnsweringError` enum

---

### BERTOutput.swift
| Original | Refactored |
|----------|------------|
| `indicesOfLargest()` | `topKIndices()` |
| `count` parameter | `k` parameter |
| `sortedSelf` | `indexedElements` |
| `topElements` | `topKElements` |
| `topIndices` | (mapped directly) |
| `doubleArray()` | `toDoubleArray()` |
| `unsafeMutablePointer` | `mutablePtr` |
| `unsafeBufferPointer` | `bufferPtr` |
| `bestLogitsIndices()` | `extractOptimalAnswerIndices()` |
| `in range` parameter | `withinRange range` |
| `startLogits` | `startLogitScores` |
| `endLogits` | `endLogitScores` |
| `startLogitsOfDoc` | `documentStartScores` |
| `endLogitsOfDoc` | `documentEndScores` |
| `topStartIndices` | `candidateStartPositions` |
| `topEndIndices` | `candidateEndPositions` |
| `bestPair` | `optimalPair` |
| `findBestLogitPair()` | `computeOptimalLogitPair()` |
| `bestStartIndices` | `candidateStarts` |
| `bestEndIndices` | `candidateEnds` |
| `logitsCount` | `totalPositions` |
| `bestSum` | `maxCombinedScore` |
| `bestStart` | `optimalStartIdx` |
| `bestEnd` | `optimalEndIdx` |
| `start` (loop var) | `startIdx` |
| `end` (loop var) | `endIdx` |
| `logitSum` | `combinedScore` |

---

### BERTInput.swift
| Original | Refactored |
|----------|------------|
| `documentTokenOverhead` | `preDocumentTokens` |
| `totalTokenOverhead` | `sentinelTokenCount` |
| `documentOffset` | `documentStartPosition` |
| `wordIDs` | `tokenIdentifiers` |
| `wordTypes` | `tokenTypeArray` |
| `tokenIDPadding` | `paddingCount` |
| `tokenTypePadding` | `typePaddingCount` |
| `tokenIDMultiArray` | `identifierMultiArray` |
| `wordTypesMultiArray` | `typeMultiArray` |
| `tokenIDInput` | `identifierInput` |
| `tokenTypeInput` | `typeInput` |
| `modelInput` (local) | `preparedInput` |

---

### BERTVocabulary.swift
| Original | Refactored |
|----------|------------|
| `unkownTokenID` | `unknownTokenIdentifier` |
| `paddingTokenID` | `paddingTokenIdentifier` |
| `separatorTokenID` | `separatorTokenIdentifier` |
| `classifyStartTokenID` | `classificationStartIdentifier` |
| `lookupDictionary` | `vocabularyMapping` |
| `token` parameter | `tokenSubstring` |
| `unkownTokenID` (local) | `fallbackIdentifier` |
| `fileName` | `vocabularyFileName` |
| `expectedVocabularySize` | `requiredVocabSize` |
| `url` | `fileURL` |
| `rawVocabulary` | `vocabularyFileContent` |
| `words` | `vocabularyTokens` |
| `values` | `identifierRange` |
| `vocabulary` | `tokenToIdentifierMap` |

---

### TokenizedString.swift
| Original | Refactored |
|----------|------------|
| `result` | `tokenizationResult` |
| `wordTokens()` | `extractWordTokens()` |
| `wordpieceTokens()` | `extractWordpieceTokens()` |
| `tokens` (local) | `wordLevelTokens` |
| `wordTokens` (array) | `extractedWords` |
| `tagger` | `linguisticTagger` |
| `wordpieceTokens` | `wordpieceSequence` |
| `wordpieceTokenIDs` | `wordpieceIdentifiers` |
| `token` (loop var) | `currentToken` |
| `subTokens` | `componentTokens` |
| `subTokenIDs` | `componentIdentifiers` |
| `subToken` | `remainingToken` |
| `foundFirstSubtoken` | `hasRootToken` |
| `prefix` | `wordpiecePrefix` |
| `searchTerm` | `vocabularyLookupKey` |
| `subTokenID` | `identifierResult` |
| `nextSubtoken` | `shortenedToken` |

---

## Key Refactoring Patterns Used

### 1. Semantic Renaming
- Changed terminology while preserving meaning
- Example: `bestLogitIndices` → `optimalAnswerIndices`

### 2. Descriptive Expansion
- Made some names more explicit
- Example: `documentOffset` → `documentStartPosition`

### 3. Concise Abbreviation
- Shortened some verbose names
- Example: `unsafeMutablePointer` → `mutablePtr`

### 4. Terminology Substitution
- Used alternative technical terms
- Example: `wordIDs` → `tokenIdentifiers`

### 5. Structural Changes
- Reorganized code flow
- Added custom error handling
- Modified comment phrasing
- Restructured guard statements and conditionals

---

## Build Status
✅ **Successfully compiled** - All changes verified working
