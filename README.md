# Tangent

**"It's okay to wander. Just know how to get back."**

Tangent is a native iPhone app that quietly listens to your conversation, understands the thread of what you're trying to say, detects when you may have unintentionally drifted into a tangent, and gently helps you find your way back.

## Core Principle

Assist, don't police. Tangent never assumes going off-topic is bad and never constantly interrupts. It's a friendly cognitive aid, not a judging productivity tool. The app only intervenes when the probability of *unwanted* conversational drift is significant.

## Features (V1)

- **Live On-Device Transcription**: Uses Apple Speech framework for real-time, privacy-preserving transcription
- **Drift Detection**: Analyzes conversation flow using keyword overlap, topic shifts, and timing patterns
- **Gentle Interventions**: Shows a compass cue when significant drift is detected
- **Recovery Options**: Choose to return to your original thought or acknowledge intentional topic changes
- **Session History**: All conversations stored locally with SwiftData
- **Privacy-First**: No network calls for audio or transcripts. Everything stays on your device.

## Requirements

- **Xcode**: 16.0 or later
- **iOS**: 18.0 or later (for Apple Foundation Models support)
- **Device**: iPhone only (TARGETED_DEVICE_FAMILY = 1)
- **Bundle ID**: `app.formfast.tangent`

## Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/Jorenengbers/Tangent.git
cd Tangent
```

### 2. Open in Xcode

- Open `Tangent.xcodeproj` in Xcode
- Wait for Xcode to index the project

### 3. Configure Code Signing

- Select the `Tangent` target in Xcode
- Go to "Signing & Capabilities"
- Select your development team
- Xcode will automatically manage provisioning profiles

### 4. Run the App

**On iPhone Simulator:**
- Select an iPhone simulator (e.g., iPhone 16 Pro)
- Press `Cmd+R` to build and run
- **Note**: Microphone and Speech Recognition work in the Simulator, but with limitations
- The app uses fallback heuristics in the Simulator since Foundation Models may not be fully available

**On Physical Device:**
- Connect your iPhone via USB
- Select your device from the device menu
- Press `Cmd+R` to build and run
- On first launch, grant microphone and speech recognition permissions when prompted

## Permissions

The app requires two permissions on first launch:

1. **Microphone Access**: To listen to your conversation
2. **Speech Recognition**: To transcribe and understand your conversation

Both are used entirely on-device. No audio or transcription data is sent over the network.

## How to Use

1. **Start a Conversation**: Tap "Start Conversation" on the home screen
2. **Speak Naturally**: The app begins listening and transcribing your first thought
3. **Stay Aware**: The app shows your original thought and conversation status:
   - 🟢 "Conversation focused" = on track
   - 🟡 "May be wandering" = slight drift detected
   - 🟠 "Back to your point?" = significant drift detected
4. **Handle Drift**: When drift is detected, you'll see a compass cue with two options:
   - **Get me back**: Returns to your original thought with a reminder
   - **I'm intentionally talking about this**: Acknowledges the topic change is intentional
5. **End Session**: Tap "Stop Conversation" when done
6. **View History**: Tap the history icon to see past sessions with transcripts and drift analysis

## Architecture

```
Tangent/
├── TangentApp.swift              # App entry point with SwiftData configuration
├── ContentView.swift             # Home screen with session management
├── Models/
│   ├── ConversationState.swift  # Conversation thread and drift state logic
│   └── Session.swift            # SwiftData model for persistent sessions
├── Views/
│   ├── SessionView.swift        # Active conversation session UI
│   ├── DriftSheet.swift         # Drift intervention sheet with recovery options
│   └── HistoryView.swift        # Session history with expandable transcripts
├── Services/
│   ├── TranscriptionService.swift       # AVFoundation + Speech integration
│   └── DriftDetectionService.swift     # Drift analysis with ML/heuristics
├── Assets.xcassets/             # App icons and colors
└── Info.plist                   # Permissions and app configuration
```

## Technical Details

### Drift Detection

The app uses a hybrid approach:

1. **Apple Foundation Models** (iOS 18+, physical devices): Advanced semantic analysis
2. **Fallback Heuristics** (Simulator, older iOS): Keyword overlap, topic shift phrases, conversation length, and timing patterns

Drift is scored 0-100:
- **0-30**: On track
- **30-50**: Possible tangent (monitored)
- **50-70**: Significant drift (subtle cue shown)
- **70-100**: Strong drift (intervention offered)

### Privacy & Data

- All audio processing happens on-device using Apple's Speech framework
- Transcripts stored locally with SwiftData
- No network calls for conversation data
- No analytics or tracking
- No user accounts required

## Known Limitations

### Simulator
- Microphone input works but may have quality limitations
- Apple Foundation Models may not be fully available
- App falls back to heuristic-based drift detection

### Physical Device
- Requires iOS 18.0 or later for full functionality
- Speech Recognition requires an active internet connection for initial setup (one-time only)
- On-device recognition works offline after initial setup

### V1 Scope
Out of scope for V1:
- ❌ Get-to-the-Point mode
- ❌ Two-person conversation mode
- ❌ Cloud accounts or sync
- ❌ Cloud AI integration
- ❌ Android, web, or desktop versions

## Troubleshooting

**Permission Denied Errors:**
- Go to Settings → Tangent
- Enable Microphone and Speech Recognition
- Restart the app

**Speech Recognition Not Working:**
- Ensure you have an internet connection for first-time setup
- Check Settings → Privacy & Security → Speech Recognition
- Make sure Tangent is enabled

**App Won't Build:**
- Verify you're using Xcode 16.0 or later
- Clean build folder: `Cmd+Shift+K`
- Delete derived data: `Cmd+Option+Shift+K`

**Drift Detection Not Triggering:**
- Speak for at least 5 words to establish an original thread
- Wait for the transcript to update (usually 1-2 seconds)
- Try using common tangent phrases like "that reminds me" or "by the way"

## Development

### Code Style
- Swift 5.0+
- SwiftUI for all UI components
- Observation framework (@Observable) for state management
- SwiftData for persistence

### Testing
Since we're on a cloud agent without access to Xcode:
- Manual testing required on physical devices or Simulators
- Run on iPhone simulator with Xcode 16
- Test both permission flows and drift detection scenarios

## Contributing

This is a V1 MVP. Future enhancements welcome:
- Improved drift detection with better ML models
- Multi-speaker support
- Custom intervention thresholds
- Export conversation summaries
- Siri integration

## License

© 2026 FormFast. All rights reserved.

## Contact

For questions or issues, please open a GitHub issue or contact the maintainers.
