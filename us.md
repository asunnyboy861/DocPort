# DocPort - iOS App Development Guide

## Executive Summary

DocPort is a native iOS client file portal designed for small business professionals - accountants, lawyers, real estate agents, and insurance agents - who need to collect documents from clients efficiently. The app eliminates the painful back-and-forth of chasing clients for documents by providing structured file request templates, secure upload links, automated reminders, and real-time status tracking.

**Product Vision**: Become the simplest, most affordable native iOS tool for small businesses to collect client documents - no subscriptions, no complexity, just results.

**Key Differentiators**:
- Native iOS experience (vs. web-first competitors)
- One-time purchase pricing (vs. $35-67/month subscriptions)
- Industry-specific templates (Accounting, Legal, Real Estate, Insurance)
- Zero-registration client upload via secure links
- Offline-first with optional iCloud sync

## Competitive Analysis

| Feature | DocPort | Content Snare | Citrix ShareFile | Dropbox File Request |
|---------|---------|---------------|------------------|---------------------|
| **Price** | One-time $9.99 | $35/month | $67.50+/user/month | $15/month |
| **Platform** | Native iOS | Web-first | Web + Desktop | Web + Mobile |
| **Structured Collection** | Template-based checklists | Yes | Limited | No |
| **Status Tracking** | Real-time per-item | Yes | Yes | No |
| **Auto Reminders** | Multi-level push | Email only | Email only | No |
| **Client Registration** | Zero-registration | Required | Required | Required |
| **Industry Templates** | 4 built-in | Custom only | Custom only | None |
| **Offline Support** | Full offline-first | No | No | No |
| **File Preview** | QuickLook native | Browser-based | Browser-based | Browser-based |
| **iCloud Sync** | Optional | N/A (web) | N/A | N/A |

**Competitive Advantage**: DocPort is the only native iOS app that combines structured document collection with zero-registration client uploads at a one-time purchase price. Competitors are either web-first (Content Snare), enterprise-priced (ShareFile), or lack structured collection (Dropbox).

## Apple Design Guidelines Compliance

- **Navigation**: TabView with sidebar-adaptable style for iPad, standard tab bar for iPhone
- **Data Display**: List with swipe actions for status management, grouped insets style
- **File Handling**: QuickLook framework for native document preview, document picker for uploads
- **Notifications**: UNUserNotificationCenter with actionable notification categories
- **Security**: CryptoKit for secure token generation, Keychain for sensitive data
- **Haptics**: UIImpactFeedbackGenerator for key interactions
- **Accessibility**: Dynamic Type support, VoiceOver labels on all interactive elements
- **iPad Layout**: Regular width adaptations with split-view controller, max content width 720pt

## Technical Architecture

| Component | Technology | Rationale |
|-----------|-----------|-----------|
| UI Framework | SwiftUI | Declarative UI, rapid development, native performance |
| Data Persistence | SwiftData (iOS 17+) | Modern CoreData replacement, 60% less code |
| Cloud Sync | CloudKit (private database) | Free tier sufficient for MVP, native integration |
| File Storage | CloudKit CKAsset | 100MB max per file, free tier adequate |
| Push Notifications | UNUserNotificationCenter | Local notifications for reminders |
| Security | CryptoKit + UUID | Unguessable upload link tokens |
| File Preview | QuickLook framework | Native PDF/image/Office document preview |
| Sharing | ShareLink + UIActivityViewController | System-native sharing |

## Module Structure & File Organization

```
DocPort/
├── DocPortApp.swift                    # App entry point
├── Models/
│   ├── Client.swift                    # Client model (SwiftData)
│   ├── DocumentRequest.swift           # Document request model
│   ├── RequiredItem.swift              # Required file checklist item
│   ├── ClientFile.swift                # Uploaded file model
│   └── RequestTemplate.swift           # Reusable template model
├── ViewModels/
│   ├── ClientListViewModel.swift       # Client list logic
│   ├── RequestDetailViewModel.swift    # Request detail logic
│   ├── TemplateViewModel.swift         # Template management logic
│   └── SettingsViewModel.swift         # Settings logic
├── Views/
│   ├── ContentView.swift               # Main tab navigation
│   ├── Clients/
│   │   ├── ClientListView.swift        # Client list
│   │   ├── ClientDetailView.swift      # Client detail
│   │   └── AddClientView.swift         # Add/edit client
│   ├── Requests/
│   │   ├── RequestListView.swift       # Request list
│   │   ├── RequestDetailView.swift     # Request detail with checklist
│   │   ├── CreateRequestView.swift     # Create new request
│   │   └── ShareLinkView.swift         # Generate and share upload link
│   ├── Templates/
│   │   ├── TemplateListView.swift      # Template list
│   │   └── TemplateDetailView.swift    # Template detail
│   ├── Files/
│   │   ├── FileListView.swift          # Received files list
│   │   └── FilePreviewView.swift       # QuickLook file preview
│   ├── Settings/
│   │   ├── SettingsView.swift          # App settings
│   │   └── ContactSupportView.swift    # Contact support
│   └── Components/
│       ├── StatusBadge.swift           # Request status badge
│       ├── ProgressBar.swift           # Completion progress bar
│       └── EmptyStateView.swift        # Empty state placeholder
├── Services/
│   ├── TemplateManager.swift           # Default template creation
│   ├── ReminderManager.swift           # Notification scheduling
│   ├── ShareLinkGenerator.swift        # Secure link generation
│   └── CloudKitManager.swift           # iCloud sync (optional)
└── Utilities/
    ├── Constants.swift                 # App constants
    └── Extensions.swift                # Swift extensions
```

## Implementation Flow

### Step 1: Data Models (SwiftData)
- Define Client, DocumentRequest, RequiredItem, ClientFile, RequestTemplate models
- Set up relationships and cascade delete rules
- Configure SwiftData model container

### Step 2: App Entry & Navigation
- Create DocPortApp with SwiftData model container
- Build ContentView with TabView (Clients, Requests, Templates, Files, Settings)
- Configure navigation stacks for each tab

### Step 3: Client Management
- ClientListView with search and industry filter
- AddClientView with form validation
- ClientDetailView showing associated requests and files

### Step 4: Document Request System
- RequestListView with status filtering (Pending, In Progress, Completed, Overdue)
- CreateRequestView with template selection and due date picker
- RequestDetailView with checklist of RequiredItems and received files
- Status tracking and auto-update logic

### Step 5: Template System
- Pre-populate 4 industry templates (Accounting, Legal, Real Estate, Insurance)
- TemplateListView for browsing and creating custom templates
- TemplateDetailView showing template items

### Step 6: File Management
- FileListView showing all received files with filtering
- FilePreviewView using QuickLook for native document preview
- File upload handling via document picker

### Step 7: Share Link Generation
- CryptoKit-based secure token generation
- ShareLinkView with share sheet integration
- Link expiry management (7-day default)

### Step 8: Reminder System
- Multi-level local notifications (7d, 3d, 1d before due, overdue)
- UNUserNotificationCenter integration
- Reminder scheduling and cancellation

### Step 9: Settings & Support
- SettingsView with iCloud sync toggle, notification preferences
- ContactSupportView with feedback submission
- Policy page links (Privacy, Support, Terms)

### Step 10: iPad Adaptation
- Regular width adaptations for all views
- Split-view layout for list/detail screens
- Max content width 720pt for readability

## UI/UX Design Specifications

### Color System
- Primary: System Blue (#007AFF)
- Success: System Green (#34C759) - Completed status
- Warning: System Orange (#FF9500) - In Progress status
- Danger: System Red (#FF3B30) - Overdue status
- Neutral: System Gray (#8E8E93) - Pending status
- Background: System grouped background

### Typography
- Large Title: 34pt Bold (screen titles)
- Title 2: 22pt Bold (section headers)
- Title 3: 20pt Semibold (card titles)
- Body: 17pt Regular (content text)
- Caption: 12pt Regular (metadata, dates)

### Layout Patterns
- Grouped inset list style for settings and forms
- Plain list with swipe actions for client/request lists
- Card-based layout for template selection
- Toolbar with prominent action buttons
- Sheet presentations for creation flows

### Key Screens
1. **Dashboard**: Overview with pending/overdue counts, recent activity
2. **Client List**: Searchable list with industry badges, swipe-to-actions
3. **Request Detail**: Checklist with progress bar, file attachments, share button
4. **Create Request**: Template picker + customization + due date
5. **File Preview**: Full-screen QuickLook with share/export options

## Code Generation Rules

1. Single responsibility: One feature per module, high cohesion, low coupling
2. Semantic naming: Clear, descriptive names for types, functions, and variables
3. MVVM pattern: View + ViewModel for each screen
4. SwiftData for all persistent data
5. No hardcoded strings: Use constants or localization
6. No comments in code unless explicitly requested
7. All SwiftData model attributes must be optional or have default values
8. All relationships must have inverse relationships
9. Use NSPersistentContainer first, switch to NSPersistentCloudKitContainer when CloudKit is configured
10. iPad: Never use .tabViewStyle(.sidebarAdaptable) or similar restrictive styles
11. iPad: Main content in ScrollView must have .frame(maxWidth: 720).frame(maxWidth: .infinity)
12. Never use ObservableObject conformance on views already marked with @Observable
13. Never use iOS 18+ only APIs when targeting iOS 17+
14. Use Color.accentColor instead of ShapeStyle.accent
15. Never hardcode version numbers - read from Bundle.main.infoDictionary

## Testing & Validation Standards

- Build must succeed on both iPhone and iPad simulators
- All TabView tabs must be navigable
- Client CRUD operations must work correctly
- Document request creation with template selection must function
- File preview must display PDF and image files
- Share link generation must produce valid tokens
- Reminder scheduling must create local notifications
- Settings must persist across app launches
- No memory leaks in navigation stacks
- iPad layout must not show narrow sidebar issues

## Build & Deployment Checklist

1. Verify Bundle ID: com.zzoutuo.DocPort
2. Verify iOS Deployment Target: 17.0
3. Verify version numbers in project settings (not hardcoded)
4. Build succeeds on iPhone XS Max simulator
5. Build succeeds on iPad Pro 13-inch (M4) simulator
6. App launches and all tabs accessible on both devices
7. No compiler warnings
8. Push to GitHub repository
9. Deploy policy pages to GitHub Pages
10. Generate App Store screenshots
11. Create App Store Connect metadata
