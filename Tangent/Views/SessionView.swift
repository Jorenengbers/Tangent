import SwiftUI
import AVFoundation

struct SessionView: View {
    let session: Session
    @Binding var isActive: Bool
    let onEnd: (Session) -> Void
    
    @State private var conversationState = ConversationState()
    @State private var transcriptionService = TranscriptionService()
    @State private var driftDetectionService = DriftDetectionService()
    @State private var sessionStartTime = Date()
    @State private var showDriftSheet = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isInitialized = false
    
    var body: some View {
        VStack(spacing: 0) {
            statusHeader
            
            Spacer()
            
            mainContent
            
            Spacer()
            
            controlSection
        }
        .padding()
        .task {
            await startSession()
        }
        .sheet(isPresented: $showDriftSheet) {
            DriftSheet(
                conversationState: $conversationState,
                onGetMeBack: handleGetMeBack,
                onIntentional: handleIntentional
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var statusHeader: some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(transcriptionService.isRecording ? Color.red : Color.gray)
                    .frame(width: 12, height: 12)
                
                Text(transcriptionService.isRecording ? "Listening..." : "Not recording")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Text(conversationState.getDriftLevel().description)
                .font(.headline)
                .foregroundStyle(colorForDriftLevel(conversationState.getDriftLevel()))
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var mainContent: some View {
        VStack(spacing: 24) {
            if let originalThread = conversationState.originalThread {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your original thought:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(originalThread.text)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
            } else if !transcriptionService.currentTranscript.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Listening to your first thought...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(transcriptionService.currentTranscript)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
            } else {
                Text("Start speaking to begin...")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            
            if conversationState.driftScore > 50 {
                driftIndicator
            }
        }
        .padding()
    }
    
    private var driftIndicator: some View {
        VStack(spacing: 12) {
            Image(systemName: "location.north.circle.fill")
                .font(.system(size: 50))
                .foregroundStyle(.orange)
            
            Text("Back to your point?")
                .font(.headline)
            
            Button {
                showDriftSheet = true
                session.recordIntervention()
            } label: {
                Text("Show me")
                    .font(.subheadline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var controlSection: some View {
        Button {
            endSession()
        } label: {
            Label("Stop Conversation", systemImage: "stop.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(12)
        }
    }
    
    private func startSession() async {
        guard !isInitialized else { return }
        isInitialized = true
        
        let authorized = await transcriptionService.requestAuthorization()
        guard authorized else {
            errorMessage = "Microphone and speech recognition permissions are required"
            showError = true
            return
        }
        
        do {
            try transcriptionService.startRecording { transcript in
                handleTranscriptUpdate(transcript)
            }
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    private func handleTranscriptUpdate(_ transcript: String) {
        session.addTranscript(text: transcript, timestamp: Date())
        
        if conversationState.originalThread == nil && transcript.split(separator: " ").count >= 5 {
            let keywords = extractKeywords(from: transcript)
            conversationState.setOriginalThread(text: transcript, keywords: keywords)
            session.setOriginalThread(transcript)
        }
        
        if let originalText = conversationState.originalThread?.text {
            let driftScore = driftDetectionService.analyzeTranscript(transcript, originalThread: originalText)
            conversationState.updateDriftScore(driftScore)
            session.updateFinalDriftScore(driftScore)
            
            if conversationState.shouldShowIntervention && !showDriftSheet {
                showDriftSheet = true
                session.recordIntervention()
            }
        }
    }
    
    private func handleGetMeBack() {
        conversationState.returnToOriginal()
        showDriftSheet = false
    }
    
    private func handleIntentional() {
        conversationState.acknowledgeIntention()
        showDriftSheet = false
    }
    
    private func endSession() {
        transcriptionService.stopRecording()
        let duration = Date().timeIntervalSince(sessionStartTime)
        session.updateDuration(to: duration)
        isActive = false
        onEnd(session)
    }
    
    private func extractKeywords(from text: String) -> [String] {
        let words = text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 3 }
        return Array(Set(words)).sorted()
    }
    
    private func colorForDriftLevel(_ level: DriftLevel) -> Color {
        switch level {
        case .onTrack, .possibleTangent:
            return .green
        case .significantDrift:
            return .yellow
        case .strongDrift:
            return .orange
        }
    }
}
