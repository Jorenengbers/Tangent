import Foundation

struct ConversationState {
    var originalThread: ConversationThread?
    var currentThread: ConversationThread
    var threadHistory: [ConversationThread]
    var driftScore: Int
    var timeSinceOriginalThread: TimeInterval
    var shouldShowIntervention: Bool
    
    init() {
        self.currentThread = ConversationThread(
            id: UUID(),
            text: "",
            startTime: Date(),
            keywords: []
        )
        self.threadHistory = []
        self.driftScore = 0
        self.timeSinceOriginalThread = 0
        self.shouldShowIntervention = false
    }
    
    mutating func setOriginalThread(text: String, keywords: [String]) {
        let thread = ConversationThread(
            id: UUID(),
            text: text,
            startTime: Date(),
            keywords: keywords
        )
        self.originalThread = thread
        self.currentThread = thread
        self.threadHistory.append(thread)
    }
    
    mutating func updateCurrentThread(text: String, keywords: [String]) {
        self.currentThread = ConversationThread(
            id: UUID(),
            text: text,
            startTime: Date(),
            keywords: keywords
        )
        self.threadHistory.append(currentThread)
    }
    
    mutating func updateDriftScore(_ score: Int) {
        self.driftScore = max(0, min(100, score))
        self.shouldShowIntervention = driftScore >= 70
        
        if let originalStart = originalThread?.startTime {
            self.timeSinceOriginalThread = Date().timeIntervalSince(originalStart)
        }
    }
    
    mutating func acknowledgeIntention() {
        self.shouldShowIntervention = false
        self.driftScore = max(0, driftScore - 30)
        if let current = originalThread {
            self.originalThread = self.currentThread
            self.threadHistory.append(self.currentThread)
        }
    }
    
    mutating func returnToOriginal() {
        self.shouldShowIntervention = false
        self.driftScore = 0
        if let original = originalThread {
            self.currentThread = original
        }
    }
    
    func getDriftLevel() -> DriftLevel {
        switch driftScore {
        case 0..<30:
            return .onTrack
        case 30..<50:
            return .possibleTangent
        case 50..<70:
            return .significantDrift
        default:
            return .strongDrift
        }
    }
}

struct ConversationThread: Identifiable, Codable {
    let id: UUID
    let text: String
    let startTime: Date
    let keywords: [String]
}

enum DriftLevel {
    case onTrack
    case possibleTangent
    case significantDrift
    case strongDrift
    
    var description: String {
        switch self {
        case .onTrack:
            return "Conversation focused"
        case .possibleTangent:
            return "Still on track"
        case .significantDrift:
            return "May be wandering"
        case .strongDrift:
            return "Back to your point?"
        }
    }
    
    var color: String {
        switch self {
        case .onTrack, .possibleTangent:
            return "green"
        case .significantDrift:
            return "yellow"
        case .strongDrift:
            return "orange"
        }
    }
}
