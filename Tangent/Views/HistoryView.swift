import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Session.timestamp, order: .reverse) private var sessions: [Session]
    
    var body: some View {
        List {
            if sessions.isEmpty {
                ContentUnavailableView(
                    "No Sessions Yet",
                    systemImage: "clock.arrow.circlepath",
                    description: Text("Your conversation history will appear here")
                )
            } else {
                ForEach(sessions) { session in
                    SessionRow(session: session)
                }
                .onDelete(perform: deleteSessions)
            }
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func deleteSessions(at offsets: IndexSet) {
        for index in offsets {
            let session = sessions[index]
            modelContext.delete(session)
        }
        
        try? modelContext.save()
    }
}

struct SessionRow: View {
    let session: Session
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.timestamp.formatted(date: .abbreviated, time: .shortened))
                        .font(.headline)
                    
                    Text(formattedDuration)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                driftBadge
            }
            
            if let originalThread = session.originalThreadText {
                Text(originalThread)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(isExpanded ? nil : 2)
            }
            
            if session.interventionsShown > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "location.north.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                    
                    Text("\(session.interventionsShown) intervention\(session.interventionsShown == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            if isExpanded && !session.transcriptSnippets.isEmpty {
                Divider()
                    .padding(.vertical, 4)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Transcript")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    ForEach(session.transcriptSnippets.indices, id: \.self) { index in
                        let snippet = session.transcriptSnippets[index]
                        HStack(alignment: .top, spacing: 8) {
                            Text(snippet.formattedTimestamp)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .frame(width: 50, alignment: .leading)
                            
                            Text(snippet.text)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            
            Button {
                withAnimation {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Text(isExpanded ? "Show less" : "Show more")
                        .font(.caption)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                }
                .foregroundStyle(.blue)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
    
    private var formattedDuration: String {
        let minutes = Int(session.duration) / 60
        let seconds = Int(session.duration) % 60
        
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
    
    private var driftBadge: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(driftColor)
                .frame(width: 8, height: 8)
            
            Text(driftLevel)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(driftColor.opacity(0.1))
        .cornerRadius(8)
    }
    
    private var driftColor: Color {
        if session.finalDriftScore < 30 {
            return .green
        } else if session.finalDriftScore < 70 {
            return .yellow
        } else {
            return .orange
        }
    }
    
    private var driftLevel: String {
        if session.finalDriftScore < 30 {
            return "Focused"
        } else if session.finalDriftScore < 70 {
            return "Some drift"
        } else {
            return "Wandered"
        }
    }
}

#Preview {
    NavigationStack {
        HistoryView()
            .modelContainer(for: Session.self, inMemory: true)
    }
}
