import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Session.timestamp, order: .reverse) private var sessions: [Session]
    @State private var isSessionActive = false
    @State private var currentSession: Session?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if isSessionActive, let session = currentSession {
                    SessionView(
                        session: session,
                        isActive: $isSessionActive,
                        onEnd: { endedSession in
                            isSessionActive = false
                            currentSession = nil
                            modelContext.insert(endedSession)
                            try? modelContext.save()
                        }
                    )
                } else {
                    welcomeView
                }
            }
            .navigationTitle("Tangent")
            .toolbar {
                if !isSessionActive && !sessions.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        NavigationLink {
                            HistoryView()
                        } label: {
                            Image(systemName: "clock.arrow.circlepath")
                        }
                    }
                }
            }
        }
    }
    
    private var welcomeView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 12) {
                Image(systemName: "bubble.left.and.text.bubble.right")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)
                
                Text("It's okay to wander")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Just know how to get back")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 40)
            
            Button {
                startNewSession()
            } label: {
                Label("Start Conversation", systemImage: "mic.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    private func startNewSession() {
        let session = Session()
        currentSession = session
        isSessionActive = true
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Session.self, inMemory: true)
}
