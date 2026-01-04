# BrosHub Production Checklist

## 🔴 Critical - Must Complete Before Launch

### 1. Firebase Setup
- [ ] Create Firebase project at https://console.firebase.google.com
- [ ] Enable Authentication providers:
  - [ ] Phone Authentication
  - [ ] Apple Sign In
- [ ] Download `GoogleService-Info.plist` and add to Xcode project (drag into `KuaforApp/KuaforApp/`)
- [ ] Set `previewMode = false` in these files:
  - [ ] `App/KuaforApp.swift`
  - [ ] `App/AppDelegate.swift`
  - [ ] `Features/Auth/ViewModels/AuthViewModel.swift`
  - [ ] `Features/Appointments/Views/BookingView.swift` (in `BookingViewModel`)

### 2. Firestore Database
- [ ] Create Firestore database in Firebase Console
- [ ] Deploy security rules from `functions/firestore.rules`:
```bash
cd functions && firebase deploy --only firestore:rules
```
- [ ] Create initial collections with sample data:
  - [ ] `branches` - Add at least one branch
  - [ ] `services` - Add your service menu
  - [ ] `staff` - Add staff members

### 3. Push Notifications (APNs)
- [ ] Create APNs Key in Apple Developer Portal:
  1. Go to https://developer.apple.com/account/resources/authkeys/list
  2. Create new key with "Apple Push Notifications service (APNs)"
  3. Download `.p8` file
- [ ] Upload APNs key to Firebase:
  1. Firebase Console → Project Settings → Cloud Messaging
  2. Upload the `.p8` file with Key ID and Team ID

### 4. Apple Sign In
- [ ] Enable "Sign in with Apple" capability in Apple Developer Portal
- [ ] Create App ID with Sign in with Apple enabled
- [ ] Register Service ID for web (if needed for admin panel later)

### 5. Cloud Functions
- [ ] Deploy Cloud Functions:
```bash
cd functions
npm install
firebase deploy --only functions
```

---

## 🟡 Important - Complete Before Public Release

### 6. App Store Requirements
- [ ] App Icon (1024x1024 PNG, no alpha)
- [ ] Launch Screen configured
- [ ] App Store screenshots (all device sizes)
- [ ] Privacy Policy URL
- [ ] App Store description (Turkish)
- [ ] Keywords
- [ ] Age Rating questionnaire

### 7. Code Signing & Provisioning
- [ ] Create Distribution Certificate
- [ ] Create App Store Provisioning Profile
- [ ] Update `DEVELOPMENT_TEAM` in Xcode project settings
- [ ] Update `PRODUCT_BUNDLE_IDENTIFIER` (com.yourcompany.broshub)

### 8. Security
- [ ] Review Firestore security rules
- [ ] Enable App Check (optional but recommended)
- [ ] Test all authentication flows
- [ ] Verify data isolation between users

### 9. Error Handling
- [ ] Add Crashlytics for crash reporting:
```swift
// AppDelegate.swift
import FirebaseCrashlytics
// ...
Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)
```
- [ ] Test error states in all views
- [ ] Verify offline mode works correctly

---

## 🟢 Optional - Post-Launch Improvements

### 10. Analytics & Monitoring
- [ ] Enable Firebase Analytics
- [ ] Set up custom events for key user actions
- [ ] Configure Performance Monitoring

### 11. Admin Panel
- [ ] Test admin views with real Firebase data
- [ ] Verify appointment management works
- [ ] Test chat functionality

### 12. Performance
- [ ] Test with slow network (Network Link Conditioner)
- [ ] Verify image caching works
- [ ] Check memory usage with large datasets

---

## Quick Start Commands

### Setup Firebase CLI
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize project
firebase init
```

### Deploy All Firebase Services
```bash
cd functions
firebase deploy
```

### Initial Data Seeding
Create a script or manually add in Firebase Console:

```javascript
// Example branch document
{
  "name": "BrosHub Kadıköy",
  "address": "Caferağa Mah. Moda Cad. No:1",
  "city": "İstanbul",
  "district": "Kadıköy",
  "phone": "+90 216 123 4567",
  "email": "kadikoy@broshub.com",
  "coordinates": { "latitude": 40.9908, "longitude": 29.0259 },
  "workingHours": [
    { "dayOfWeek": 1, "openTime": "09:00", "closeTime": "20:00", "isOpen": true },
    { "dayOfWeek": 2, "openTime": "09:00", "closeTime": "20:00", "isOpen": true },
    { "dayOfWeek": 3, "openTime": "09:00", "closeTime": "20:00", "isOpen": true },
    { "dayOfWeek": 4, "openTime": "09:00", "closeTime": "20:00", "isOpen": true },
    { "dayOfWeek": 5, "openTime": "09:00", "closeTime": "20:00", "isOpen": true },
    { "dayOfWeek": 6, "openTime": "10:00", "closeTime": "18:00", "isOpen": true },
    { "dayOfWeek": 7, "openTime": "10:00", "closeTime": "16:00", "isOpen": false }
  ],
  "isActive": true,
  "createdAt": "2024-01-01T00:00:00Z"
}

// Example service document
{
  "name": "Erkek Saç Kesimi",
  "description": "Profesyonel erkek saç kesimi",
  "category": "haircut",
  "durationMinutes": 30,
  "priceInCents": 25000,
  "isActive": true,
  "sortOrder": 1,
  "createdAt": "2024-01-01T00:00:00Z"
}
```

---

## Firestore Security Rules (functions/firestore.rules)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Public read for branches and services
    match /branches/{branchId} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff'];
    }
    
    match /services/{serviceId} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff'];
    }
    
    // Appointments
    match /appointments/{appointmentId} {
      allow read: if request.auth != null && (
        resource.data.customerId == request.auth.uid ||
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff']
      );
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && (
        resource.data.customerId == request.auth.uid ||
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff']
      );
    }
    
    // Chat messages
    match /chatMessages/{messageId} {
      allow read: if request.auth != null && (
        resource.data.senderId == request.auth.uid ||
        resource.data.receiverId == request.auth.uid ||
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff']
      );
      allow create: if request.auth != null;
    }
    
    // Content (articles, videos)
    match /content/{contentId} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin'];
    }
    
    // Announcements
    match /announcements/{announcementId} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin'];
    }
  }
}
```

---

## Testing Checklist

### Before Release
- [ ] Test complete booking flow (branch → services → date/time → confirm)
- [ ] Test login with phone number
- [ ] Test login with Apple ID
- [ ] Test push notifications receive
- [ ] Test chat functionality
- [ ] Test offline mode
- [ ] Test on iPhone SE (smallest screen)
- [ ] Test on iPhone 15 Pro Max (largest screen)
- [ ] Test on iPad (if supporting)

### After Firebase Setup
- [ ] Verify data syncs correctly
- [ ] Check appointments appear in admin panel
- [ ] Verify notifications trigger on appointment creation
- [ ] Test appointment status updates (confirm/cancel)

