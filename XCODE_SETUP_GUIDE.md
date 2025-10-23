# HealthSync iOS App - Xcode Setup Guide

Complete step-by-step guide to build the iOS app in Xcode.

---

## 📋 Prerequisites

- ✅ Mac with Xcode installed
- ✅ iPhone with iOS 14+ (for testing)
- ✅ Backend API deployed (health-data-storage)

---

## 🚀 Step-by-Step Setup

### Step 1: Create New Xcode Project

1. **Open Xcode**
2. Click **"Create New Project"** or File → New → Project
3. Choose **iOS** tab → **App** template → **Next**

### Step 2: Configure Project

Fill in the following:

- **Product Name:** `HealthSync`
- **Team:** Select your Apple Developer team (or Personal Team)
- **Organization Identifier:** `com.yourname` (e.g., `com.lucashanson`)
- **Bundle Identifier:** Will auto-generate (e.g., `com.lucashanson.HealthSync`)
- **Interface:** **SwiftUI** ⚠️ IMPORTANT
- **Language:** **Swift** ⚠️ IMPORTANT
- **Storage:** None
- **Include Tests:** Optional (can uncheck)

Click **Next** → Choose **`/Users/lucashanson/Documents/Github/health-tracking-app/`** as save location → **Create**

### Step 3: Add Swift Files to Project

In Xcode Project Navigator (left sidebar):

1. **Right-click** on the "HealthSync" folder (the one with the blue icon)
2. Select **"Add Files to 'HealthSync'..."**
3. Navigate to `/Users/lucashanson/Documents/Github/health-tracking-app/`
4. **Select these 4 files** (Cmd+Click to select multiple):
   - `HealthSync.swift`
   - `ContentView.swift`
   - `HealthKitManager.swift`
   - `SyncManager.swift`
5. Make sure **"Copy items if needed"** is UNCHECKED (files are already in the right place)
6. Make sure **"Create groups"** is selected
7. Make sure **"HealthSync" target** is checked
8. Click **"Add"**

**⚠️ Note:** Xcode may show 2 files named `HealthSync.swift` and `ContentView.swift` (the new ones and the template ones). **Delete the old template files** if they exist:
- Right-click the OLD `HealthSync.swift` → Delete → Move to Trash
- Right-click the OLD `ContentView.swift` → Delete → Move to Trash

### Step 4: Enable HealthKit Capability

1. Select the **project** (top item) in Project Navigator
2. Select the **HealthSync target** (under TARGETS)
3. Click the **"Signing & Capabilities"** tab
4. Click **"+ Capability"** button (top left)
5. Search for and add **"HealthKit"**
6. Click **"+ Capability"** again
7. Search for and add **"Background Modes"**
8. In Background Modes, check these boxes:
   - ☑️ **Background fetch**
   - ☑️ **Background processing**

### Step 5: Add Info.plist Entries

1. In Project Navigator, find and click **`Info.plist`**
2. Right-click in the editor area → **"Open As" → "Source Code"**
3. Find the `<dict>` tag near the top
4. **Add these entries inside the `<dict>` tag:**

```xml
<key>NSHealthShareUsageDescription</key>
<string>HealthSync needs access to your health data to sync it with your personal health dashboard.</string>

<key>NSHealthUpdateUsageDescription</key>
<string>HealthSync needs permission to update your health data.</string>

<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>processing</string>
</array>

<key>BGTaskSchedulerPermittedIdentifiers</key>
<array>
    <string>com.healthsync.refresh</string>
</array>

<key>UIRequiredDeviceCapabilities</key>
<array>
    <string>healthkit</string>
</array>
```

5. Save the file (Cmd+S)

### Step 6: Build and Run

1. **Connect your iPhone** to your Mac via USB
2. In Xcode, select your **iPhone** from the device dropdown (top, next to "HealthSync")
3. Click the **▶️ Run** button (or Cmd+R)
4. **First time only:**
   - Xcode may ask to enable Developer Mode on your iPhone
   - On iPhone: Settings → Privacy & Security → Developer Mode → Enable
   - iPhone will restart
   - After restart, click Run again in Xcode
5. App should install and launch on your iPhone! 🎉

---

## 📱 Configure the App (On Your iPhone)

Once the app is running:

### 1. Open Settings

Tap the **⚙️ gear icon** in the top right

### 2. Enter Configuration

- **API URL:** `https://health-data-storage-835031330028.us-central1.run.app`
- **API Secret:** `ksYdBzcl5cqhxLEqGd9Pxlk+3ouea7rrGR7lCPq7Xeg=`
- **User ID:** `lucas@example.com` (or your email)

Tap **"Done"**

### 3. Authorize HealthKit

Tap **"Authorize HealthKit"** button

The iOS Health permissions dialog will appear. **Enable ALL permissions:**
- ☑️ Blood Glucose
- ☑️ Heart Rate
- ☑️ Steps
- ☑️ Active Energy Burned
- ☑️ Body Mass

Tap **"Allow"** or **"Turn On All"**

### 4. Sync Your Data

Tap **"Sync Now"** button

You should see:
- Status changes to "Syncing..."
- After a few seconds: "Synced X samples"
- Last Sync time updates

If you have Lingo glucose data in Apple Health, it will now be synced! 🎉

---

## 🧪 Testing

### Test 1: Check Health Data in Apple Health

Before syncing, make sure you have data in Apple Health:

1. Open **Health app** on iPhone
2. Tap **Browse** → **Blood Glucose**
3. Verify you have glucose readings from Lingo

### Test 2: Verify Sync Worked

After syncing in HealthSync app:

1. Open Terminal on Mac
2. Run:
```bash
curl -H "X-API-Secret: ksYdBzcl5cqhxLEqGd9Pxlk+3ouea7rrGR7lCPq7Xeg=" \
  "https://health-data-storage-835031330028.us-central1.run.app/api/samples/latest?userId=lucas@example.com&type=BloodGlucose"
```

Should return your latest glucose reading!

### Test 3: Query in Claude Desktop

1. **Quit Claude Desktop completely** (Cmd+Q)
2. **Reopen Claude Desktop**
3. Start a new conversation
4. Ask: "What's my latest glucose reading?"

Claude should use the `get_latest_glucose` tool and show your data! 🎉

---

## 🐛 Troubleshooting

### Build Errors

**"Cannot find 'HealthKitManager' in scope"**
- Make sure all 4 Swift files are added to the target
- In Project Navigator, click each Swift file → File Inspector (right sidebar) → Target Membership → Check "HealthSync"

**"Module 'BackgroundTasks' not found"**
- This is normal for iOS Simulator
- Run on a real iPhone device instead

### Runtime Errors

**"HealthKit is not available"**
- You must run on a **real iPhone**, not the Simulator
- Simulator doesn't support HealthKit

**"Unauthorized" error when syncing**
- Check API URL is correct (no trailing slash)
- Check API Secret is exactly: `ksYdBzcl5cqhxLEqGd9Pxlk+3ouea7rrGR7lCPq7Xeg=`
- Verify backend is running: `curl https://health-data-storage-835031330028.us-central1.run.app/health`

**No glucose data syncing**
- Open Health app → Browse → Blood Glucose
- Verify Lingo data is there
- Make sure you authorized "Blood Glucose" permission
- Try tapping "Authorize HealthKit" again

---

## 🎨 Optional: Change App Icon & Name

### Change Display Name
1. Select project → Target → General
2. "Display Name" field → Change to whatever you want

### Add App Icon
1. Find or create an icon (1024x1024 PNG)
2. In Assets.xcassets → AppIcon
3. Drag your icon to the "1024x1024" slot

---

## ✅ Success Checklist

- [ ] Xcode project created with SwiftUI
- [ ] All 4 Swift files added to project
- [ ] HealthKit capability enabled
- [ ] Background Modes capability enabled
- [ ] Info.plist entries added
- [ ] App builds without errors
- [ ] App runs on iPhone
- [ ] Settings configured with API URL and Secret
- [ ] HealthKit authorized with all permissions
- [ ] "Sync Now" successfully syncs data
- [ ] Backend API returns data when queried
- [ ] Claude Desktop can query glucose data

---

## 📝 Next Steps

After successful setup:

1. **Keep the app installed** on your iPhone
2. **Open it daily** to trigger sync (iOS background sync is unreliable)
3. **Ask Claude** questions about your glucose:
   - "What's my latest glucose?"
   - "Show me my glucose for the past week"
   - "What's my average glucose today?"

---

## 🆘 Need Help?

- **Xcode issues:** Check Apple Developer documentation
- **HealthKit issues:** Make sure running on real iPhone
- **Backend issues:** Check logs: `gcloud run services logs read health-data-storage --region=us-central1`
- **Claude issues:** Quit and restart Claude Desktop completely

---

**Happy health tracking! 🏃‍♂️📊💪**
