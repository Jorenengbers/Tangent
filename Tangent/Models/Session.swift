import Foundation
import SwiftData

@Model
final class Session {
    var id: UUID
    var timestamp: Date
    var duration: TimeInterval
    var transcriptSnippets: [TranscriptSnippet]
    var originalThreadText: String?
    var finalDriftScore: Int
    var interventionsShown: Int
    
    init() {
        self.id = UUID()
        self.timestamp = Date()
        self.duration = 0
        self.transcriptSnippets = []
        self.originalThreadText = nil
        self.finalDriftScore = 0
        self.interventionsShown = 0
    }
    
    func addTranscript(text: String, timestamp: Date) {
        let snippet = TranscriptSnippet(text: text, timestamp: timestamp)
        transcriptSnippets.append(snippet)
    }
    
    func updateDuration(to newDuration: TimeInterval) {
        self.duration = newDuration
    }
    
    func setOriginalThread(_ text: String) {
        self.originalThreadText = text
    }
    
    func recordIntervention() {
        self.interventionsShown += 1
    }
    
    func updateFinalDriftScore(_ score: Int) {
        self.finalDriftScore = score
    }
}

struct TranscriptSnippet: Codable {
    let text: String
    let timestamp: Date
    
    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}
