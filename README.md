# Health Tracking App (iOS)

SwiftUI iOS app that syncs Apple Health data (including Lingo glucose readings) to the `health-data-storage` API.

## 🎯 Purpose

This iOS app is the **data collection client** that:
- Reads health data from Apple HealthKit (glucose, heart rate, steps, weight, etc.)
- Syncs data automatically to your `health-data-storage` backend
- Provides a simple UI for configuration and monitoring
- Runs background sync (best-effort on iOS)

## 🏗️ Architecture Position

```
┌──────────────────┐
│    iPhone        │
│                  │
│  ┌────────────┐  │
│  │   Lingo    │  │
│  │    CGM     │  │
│  └──────┬─────┘  │
│         │        │
│         ▼        │
│  ┌────────────┐  │
│  │  Apple     │  │
│  │  Health    │  │
│  └──────┬─────┘  │
│         │        │
│         ▼        │
│  ┌────────────┐  │  ← YOU ARE HERE
│  │HealthSync  │  │
│  │    App     │  │
│  └──────┬─────┘  │
└─────────┼────────┘
          │ HTTPS POST
          │ /api/samples
          ▼
┌───────────────────┐
│ health-data-      │
│ storage API       │
└───────────────────┘
```

## ✨ Features

- ✅ **HealthKit Integration**: Reads glucose, heart rate, steps, weight, active energy
- ✅ **Automatic Sync**: Syncs data to your cloud backend
- ✅ **Background Sync**: Best-effort background updates (iOS limitations apply)
- ✅ **Simple Configuration**: Easy setup with API URL and secret
- ✅ **Privacy-First**: Data goes directly to YOUR backend
- ✅ **Real-time UI**: See latest glucose and sync status

## 📊 Supported Health Data Types

Currently synced:
- **Blood Glucose** (mg/dL) - from Lingo, Dexcom, or other CGMs
- **Heart Rate** (bpm)
- **Steps** (count)
- **Active Energy Burned** (kcal)
- **Body Mass** (kg)

Easy to add more! Edit `HealthKitManager.swift`.

## 🚀 Setup Instructions

### Prerequisites
- Xcode installed on Mac
- iPhone with iOS 14+
- `health-data-storage` API deployed

### Steps

See the full README for detailed setup instructions including:
1. Creating Xcode project
2. Adding Swift files
3. Configuring capabilities
4. Deploying backend
5. Configuring the app
6. Authorizing HealthKit

## 🔗 Related Projects

- **health-data-storage**: Backend API that stores the health data
- **mcp-glucose**: MCP server that queries glucose data for AI assistants

## 📝 License

MIT
