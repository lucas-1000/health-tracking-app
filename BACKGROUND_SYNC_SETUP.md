# Background Sync & UI Updates - Setup Guide

## What's New

### ✅ Features Added:

1. **Automatic Background Sync** - App syncs health data every hour automatically
2. **New UI Cards** for all health metrics:
   - 🩸 Glucose (existing, improved)
   - ❤️ Heart Rate (latest reading)
   - 👟 Steps (today's total)
   - 🔥 Active Energy (today's calories burned)
   - ⚖️ Weight (latest measurement)

3. **Better UI Updates** - All metrics refresh after sync
4. **ScrollView** - Can scroll through all your health metrics

## Xcode Project Setup

### Required: Enable Background Modes

1. **Open your project in Xcode**
   ```bash
   open /Users/lucashanson/Documents/Github/health-tracking-app/HealthSync/HealthSync.xcodeproj
   ```

2. **Select the HealthSync target** (blue icon at top of project navigator)

3. **Go to "Signing & Capabilities" tab**

4. **Click "+ Capability"** at the top

5. **Add "Background Modes"**

6. **Check the box for:**
   - ✅ **Background fetch**

7. **Add Background Task Identifier to Info.plist:**
   - In Project Navigator, right-click `Info.plist` → Open As → Source Code
   - Add this before the final `</dict>`:
   ```xml
   <key>BGTaskSchedulerPermittedIdentifiers</key>
   <array>
       <string>com.healthsync.refresh</string>
   </array>
   ```

8. **Build and Run** (⌘R)

## How Background Sync Works

### Automatic Syncing:
- ✅ **Syncs every 1 hour** when app is in background
- ✅ **Syncs immediately** when you open the app
- ✅ **Syncs after manual "Sync Now"**
- ✅ Fetches last 2 hours of data in background (less data = faster)

### What Gets Synced:
- Blood Glucose readings
- Heart Rate measurements
- Step counts
- Active Energy burned
- Body Mass (weight) measurements

### iOS Background Limitations:
⚠️ **Important**: iOS controls when background tasks run. They may not run exactly every hour due to:
- Battery level
- Device usage patterns
- System load
- iOS decides what's best for battery life

### Testing Background Sync:

**Option 1 - Xcode Debugger:**
1. Run app from Xcode
2. Set a breakpoint in `handleBackgroundSync` (SyncManager.swift:161)
3. In Xcode: Debug → Simulate Background Fetch
4. Watch it sync in real-time!

**Option 2 - Real World:**
1. Use the app normally
2. Check "Last Sync" timestamp on main screen
3. Background syncs will update this automatically

## UI Updates

### New Layout:
```
┌─────────────────────────┐
│ Status Card             │ ← Shows sync status
├─────────────────────────┤
│ Glucose    95 mg/dL     │ ← Large card
├─────────────────────────┤
│ Heart Rate  72 bpm      │ ← With icon
├─────────────────────────┤
│ Steps      5,234 steps  │ ← Today's total
├─────────────────────────┤
│ Active Ener 350 kcal    │ ← Today's calories
├─────────────────────────┤
│ Weight     75.3 kg      │ ← Latest measurement
├─────────────────────────┤
│ [Authorize] [Sync Now]  │ ← Actions
└─────────────────────────┘
```

### Features:
- **ScrollView** - Scroll through all metrics
- **Color-coded** - Each metric has unique color
- **Icons** - Visual indicators for each type
- **Smart formatting** - Appropriate decimals for each metric

## Troubleshooting

### Background sync not working?
1. Check Settings → HealthSync → Background App Refresh is ON
2. Make sure battery isn't in Low Power Mode
3. Check Xcode console for logs: `✅ Background sync: X samples`

### Metrics not showing?
1. Make sure you have data in Apple Health app
2. Check HealthKit permissions (tap Authorize HealthKit)
3. Try manual "Sync Now" to refresh

### Old data showing?
1. Tap "Sync Now" to force refresh
2. Check "Last Sync" timestamp
3. Look at Xcode console for sync logs

## Files Modified

- `HealthSync.swift` - Added background task scheduling
- `SyncManager.swift` - Implemented background sync logic
- `HealthKitManager.swift` - Added methods to fetch all metrics
- `ContentView.swift` - Added UI cards for all metrics

## Next Steps

1. **Rebuild in Xcode** (⌘B)
2. **Install on iPhone**
3. **Open Settings and verify:**
   - Settings → HealthSync → Background App Refresh is ON
   - Settings → Privacy → Health → HealthSync has all permissions
4. **Tap "Sync Now"** to see all metrics populate
5. **Let it run!** Background sync will keep data fresh

## Testing Checklist

- [ ] App builds without errors
- [ ] Can tap "Sync Now" successfully
- [ ] Glucose card appears with value
- [ ] Heart rate card shows (if you have data)
- [ ] Steps card shows today's count
- [ ] Active energy card shows (if you have data)
- [ ] Weight card shows (if you have data)
- [ ] "Last Sync" updates after sync
- [ ] Background App Refresh is enabled in Settings
- [ ] Can scroll through all metrics

---

**Ready to go!** 🚀 Your app now syncs automatically and shows all your health metrics.
