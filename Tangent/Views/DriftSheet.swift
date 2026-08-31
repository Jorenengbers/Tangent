import SwiftUI

struct DriftSheet: View {
    @Binding var conversationState: ConversationState
    let onGetMeBack: () -> Void
    let onIntentional: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            handle
            
            header
            
            originalThoughtSection
            
            Spacer()
            
            actionButtons
        }
        .padding()
    }
    
    private var handle: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(Color(.systemGray4))
            .frame(width: 40, height: 5)
    }
    
    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "location.north.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)
            
            Text("Back to your point?")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("It looks like the conversation may have drifted")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var originalThoughtSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("You started with:")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            if let originalThread = conversationState.originalThread {
                Text(originalThread.text)
                    .font(.body)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                
                if let lastRelevantBeat = findLastRelevantBeat() {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Last on track:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Text(lastRelevantBeat)
                            .font(.subheadline)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGray5))
                            .cornerRadius(8)
                    }
                }
            }
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                onGetMeBack()
                dismiss()
            } label: {
                Label("Get me back", systemImage: "arrow.uturn.backward.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            
            Button {
                onIntentional()
                dismiss()
            } label: {
                Text("I'm intentionally talking about this")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray5))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
            }
        }
    }
    
    private func findLastRelevantBeat() -> String? {
        guard let original = conversationState.originalThread else {
            return nil
        }
        
        let recentThreads = conversationState.threadHistory.suffix(3)
        
        for thread in recentThreads.reversed() {
            let originalKeywords = Set(original.keywords)
            let threadKeywords = Set(thread.keywords)
            let overlap = originalKeywords.intersection(threadKeywords)
            
            if overlap.count >= 2 {
                return thread.text
            }
        }
        
        return nil
    }
}
