# CursorHub

A native iOS app for managing Cursor Cloud Agents — create, monitor, and track your AI coding agents from your phone.

## Features

- **Agent Dashboard**: View all your cloud agents with real-time status updates
- **Create Agents**: Launch new cloud agents with repository selection, prompt, and model choice
- **Agent Detail**: View full conversation history, send follow-ups, stop or delete agents
- **Live Activities**: Monitor running agents on your Lock Screen and Dynamic Island
- **Home Screen Widgets**: Small (agent count), Medium (recent agents), Large (usage summary)
- **Usage Tracking**: Overview of agent activity and status breakdown

## Requirements

- iOS 17.0+
- Xcode 16.0+
- A Cursor API Key (get one at [cursor.com/settings](https://cursor.com/settings))

## Setup

Since this project provides raw Swift source files, you'll need to create the Xcode project:

### 1. Create the Xcode Project

1. Open Xcode → File → New → Project
2. Choose **App** template → SwiftUI → Name: "CursorHub"
3. Bundle ID: `com.cursorhub.app`
4. Set deployment target to **iOS 17.0**

### 2. Add Framework Target

1. File → New → Target → **Framework** → Name: "CursorHubShared"
2. Set deployment target to iOS 17.0

### 3. Add Widget Extension Target

1. File → New → Target → **Widget Extension** → Name: "CursorHubWidgets"
2. Check "Include Live Activity"
3. Set deployment target to iOS 17.0

### 4. Configure Capabilities

On **all three targets**, enable:
- **App Groups**: `group.com.cursorhub.shared`

On the **CursorHub** app target only:
- **Keychain Sharing**
- Set `NSSupportsLiveActivities = YES` in Info.plist

### 5. Add Source Files

| Folder | Target |
|--------|--------|
| `Shared/` | CursorHubShared |
| `App/` | CursorHub |
| `Widget/` | CursorHubWidgets |

Also add `Shared/Models/AgentActivityAttributes.swift` to the **CursorHubWidgets** target (it must be available in both targets).

### 6. Link Dependencies

- CursorHub → depends on CursorHubShared
- CursorHubWidgets → depends on CursorHubShared
- Embed CursorHubWidgets in CursorHub

### 7. Build & Run

Select the CursorHub scheme and run on a device or simulator.

## Architecture

- **MVVM** with iOS 17 `@Observable` pattern
- **Zero third-party dependencies** — Apple frameworks only
- **Swift Concurrency** throughout (async/await, actors, Sendable)
- **WidgetKit** for home screen widgets
- **ActivityKit** for Live Activities (Dynamic Island + Lock Screen)
- **Keychain** for secure API key storage
- **App Groups** for widget data sharing

## API

CursorHub uses the [Cursor Cloud Agent API](https://cursor.com/docs/cloud-agent/api/endpoints):

| Endpoint | Purpose |
|----------|---------|
| `GET /v0/me` | Validate API key |
| `GET /v0/agents` | List agents |
| `POST /v0/agents` | Create agent |
| `GET /v0/agents/{id}` | Agent detail |
| `GET /v0/agents/{id}/conversation` | Conversation history |
| `POST /v0/agents/{id}/followup` | Send follow-up |
| `POST /v0/agents/{id}/stop` | Stop agent |
| `DELETE /v0/agents/{id}` | Delete agent |

Authentication uses Basic Auth with your Cursor API key.
