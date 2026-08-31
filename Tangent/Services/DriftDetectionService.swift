import Foundation

@Observable
final class DriftDetectionService {
    private var transcriptHistory: [String] = []
    private var keywordSets: [Set<String>] = []
    private var lastUpdateTime = Date()
    private var useFoundationModels = false
    
    var currentDriftScore: Int = 0
    
    init() {
        checkFoundationModelsAvailability()
    }
    
    private func checkFoundationModelsAvailability() {
        #if targetEnvironment(simulator)
        useFoundationModels = false
        #else
        if #available(iOS 18.0, *) {
            useFoundationModels = true
        } else {
            useFoundationModels = false
        }
        #endif
    }
    
    func analyzeTranscript(_ transcript: String, originalThread: String?) -> Int {
        transcriptHistory.append(transcript)
        
        if transcriptHistory.count > 20 {
            transcriptHistory.removeFirst()
        }
        
        if useFoundationModels {
            return analyzeWithFoundationModels(transcript, originalThread: originalThread)
        } else {
            return analyzeWithHeuristics(transcript, originalThread: originalThread)
        }
    }
    
    private func analyzeWithFoundationModels(_ transcript: String, originalThread: String?) -> Int {
        guard let original = originalThread, !original.isEmpty else {
            return 0
        }
        
        let originalKeywords = extractKeywords(from: original)
        let currentKeywords = extractKeywords(from: transcript)
        
        let overlapScore = calculateKeywordOverlap(original: originalKeywords, current: currentKeywords)
        let timeScore = calculateTimeScore()
        let topicShiftScore = detectTopicShift(transcript: transcript, original: original)
        
        let combinedScore = Int((
            overlapScore * 0.5 +
            topicShiftScore * 0.3 +
            timeScore * 0.2
        ))
        
        currentDriftScore = combinedScore
        return combinedScore
    }
    
    private func analyzeWithHeuristics(_ transcript: String, originalThread: String?) -> Int {
        guard let original = originalThread, !original.isEmpty else {
            return 0
        }
        
        let originalKeywords = extractKeywords(from: original)
        let currentKeywords = extractKeywords(from: transcript)
        
        let overlapScore = calculateKeywordOverlap(original: originalKeywords, current: currentKeywords)
        let timeScore = calculateTimeScore()
        let lengthScore = calculateLengthScore(transcript: transcript, original: original)
        
        let combinedScore = Int((
            overlapScore * 0.5 +
            lengthScore * 0.3 +
            timeScore * 0.2
        ))
        
        currentDriftScore = combinedScore
        return combinedScore
    }
    
    private func extractKeywords(from text: String) -> Set<String> {
        let stopWords: Set<String> = [
            "the", "a", "an", "and", "or", "but", "in", "on", "at", "to", "for",
            "of", "with", "by", "from", "as", "is", "was", "are", "were", "been",
            "be", "have", "has", "had", "do", "does", "did", "will", "would",
            "could", "should", "may", "might", "can", "i", "you", "he", "she",
            "it", "we", "they", "this", "that", "these", "those", "my", "your",
            "his", "her", "its", "our", "their", "me", "him", "us", "them"
        ]
        
        let words = text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 2 && !stopWords.contains($0) }
        
        return Set(words)
    }
    
    private func calculateKeywordOverlap(original: Set<String>, current: Set<String>) -> Double {
        guard !original.isEmpty else { return 0 }
        
        let intersection = original.intersection(current)
        let overlapRatio = Double(intersection.count) / Double(original.count)
        
        let driftScore = (1.0 - overlapRatio) * 100.0
        return driftScore
    }
    
    private func calculateTimeScore() -> Double {
        let timeSinceLastUpdate = Date().timeIntervalSince(lastUpdateTime)
        lastUpdateTime = Date()
        
        if timeSinceLastUpdate > 180 {
            return 40.0
        } else if timeSinceLastUpdate > 120 {
            return 25.0
        } else if timeSinceLastUpdate > 60 {
            return 10.0
        }
        return 0.0
    }
    
    private func calculateLengthScore(transcript: String, original: String) -> Double {
        let transcriptLength = transcript.split(separator: " ").count
        let originalLength = original.split(separator: " ").count
        
        if transcriptLength > originalLength * 4 {
            return 50.0
        } else if transcriptLength > originalLength * 3 {
            return 30.0
        } else if transcriptLength > originalLength * 2 {
            return 15.0
        }
        return 0.0
    }
    
    private func detectTopicShift(transcript: String, original: String) -> Double {
        let tangentPhrases = [
            "that reminds me",
            "speaking of",
            "by the way",
            "off topic",
            "changing the subject",
            "actually",
            "wait",
            "oh and",
            "i just remembered",
            "this is random but"
        ]
        
        let lowerTranscript = transcript.lowercased()
        let matchedPhrases = tangentPhrases.filter { lowerTranscript.contains($0) }
        
        return Double(matchedPhrases.count) * 15.0
    }
    
    func reset() {
        transcriptHistory.removeAll()
        keywordSets.removeAll()
        currentDriftScore = 0
        lastUpdateTime = Date()
    }
    
    func extractMainIdea(from text: String) -> String {
        let words = text.split(separator: " ")
        if words.count <= 15 {
            return text
        }
        
        let summary = words.prefix(15).joined(separator: " ")
        return summary + "..."
    }
}
