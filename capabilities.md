# Capabilities Configuration Guide

## Configuration Summary

### No Capabilities Required

| Capability | Status | Notes |
|------------|--------|-------|
| **None** | Skipped | No special capabilities needed for this app |

**Why no capabilities needed**: DocPort is a document collection app that uses local SwiftData storage with optional iCloud sync. The app uses:
- Local notifications (UNUserNotificationCenter) - runtime permission, no capability needed
- Document picker (UIDocumentPickerViewController) - no capability needed
- QuickLook framework - no capability needed
- CryptoKit - no capability needed
- ShareLink / UIActivityViewController - no capability needed

iCloud/CloudKit sync is planned as a future enhancement but not included in MVP. When added later, it will require the iCloud capability with CloudKit container.

**Verification**: Build succeeded without any capabilities enabled

---

## Future Capability: iCloud (Planned)

When iCloud sync is implemented in a future version:

### Manual Configuration Required

#### 1. iCloud with CloudKit
**Status**: Not yet needed (future enhancement)
**Why needed**: To sync client data and files across devices

**Manual Configuration Steps**:

**Step 1: Xcode Configuration**
1. Select project in Navigator -> Select target -> Signing & Capabilities
2. Click "+ Capability"
3. Select "iCloud"
4. Check "CloudKit"
5. Create or select a CloudKit container: `iCloud.com.zzoutuo.DocPort`

**Step 2: Entitlements**
Add to `.entitlements` file:
```xml
<key>com.apple.developer.icloud-container-identifiers</key>
<array>
    <string>iCloud.com.zzoutuo.DocPort</string>
</array>
<key>com.apple.developer.ubiquity-container-identifiers</key>
<array>
    <string>iCloud.com.zzoutuo.DocPort</string>
</array>
<key>com.apple.developer.icloud-container-development-container-identifiers</key>
<array>
    <string>iCloud.com.zzoutuo.DocPort</string>
</array>
```

**Step 3: SwiftData Migration**
Change from `ModelContainer` to `ModelContainer` with CloudKit configuration:
```swift
let container = try ModelContainer(
    for: Client.self, DocumentRequest.self, RequiredItem.self, ClientFile.self, RequestTemplate.self,
    configurations: ModelConfiguration(isStoredInMemoryOnly: false, cloudKitDatabase: .private("iCloud.com.zzoutuo.DocPort"))
)
```

**Step 4: Verify**
1. Build project (Cmd+B)
2. Test on physical device with iCloud account
3. Verify data syncs across devices

---

## Summary Checklist

### Current (No Capabilities Needed)
- [x] Build succeeded without any capabilities
- [x] Local notifications work with runtime permission request
- [x] Document picker works without capability
- [x] QuickLook preview works without capability

### Future (When iCloud Sync Added)
- [ ] iCloud capability manually configured
- [ ] CloudKit container created
- [ ] Entitlements file updated
- [ ] SwiftData model container updated with CloudKit configuration
- [ ] Build test passed with iCloud capability
