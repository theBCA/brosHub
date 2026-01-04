# Bro's Hub - Premium Men's Barbershop iOS Application

A modern iOS application for hair salon franchises, built with SwiftUI and Firebase. Features include appointment booking, real-time chat, gallery, content management, and admin dashboard.

## Features

### Customer Features
- **Guest Browsing**: Browse branches, services, gallery, and articles without logging in
- **Authentication**: Phone/SMS verification + Apple Sign In with persistent SSO
- **Appointment Booking**: Full booking flow with date/time selection
- **Appointment Management**: View, cancel, and reschedule appointments
- **Real-time Chat**: Direct messaging with salon staff
- **Push Notifications**: Appointment reminders and announcements
- **Hair Styles Gallery**: Browse hairstyle inspirations
- **Content**: Articles and video tutorials

### Admin Features
- **Dashboard**: Overview of daily appointments and statistics
- **Appointment Management**: View all appointments, update status
- **Customer Management**: View customers, appointment history
- **Chat Management**: Respond to customer messages
- **Content Management**: Create articles, manage gallery, send announcements

## Tech Stack

| Component | Technology |
|-----------|------------|
| iOS App | Swift 5.9 + SwiftUI |
| Architecture | MVVM + Repository Pattern |
| Backend | Firebase (Serverless) |
| Database | Cloud Firestore |
| Authentication | Firebase Auth (Phone + Apple) |
| Storage | Firebase Storage |
| Push Notifications | Firebase Cloud Messaging |
| Serverless Functions | Firebase Cloud Functions (Node.js) |

## Project Structure

```
brosHub/
├── KuaforApp/                    # iOS Application
│   ├── KuaforApp.xcodeproj/      # Xcode project
│   ├── KuaforApp/
│   │   ├── App/                  # App entry point, delegates
│   │   ├── Core/
│   │   │   ├── Models/           # Data models
│   │   │   ├── Services/         # Firebase services
│   │   │   └── Utilities/        # Extensions, constants
│   │   ├── Features/
│   │   │   ├── Auth/             # Authentication
│   │   │   ├── Home/             # Home & navigation
│   │   │   ├── Branches/         # Branch listing & details
│   │   │   ├── Services/         # Service catalog
│   │   │   ├── Appointments/     # Booking & management
│   │   │   ├── Gallery/          # Hair styles gallery
│   │   │   ├── Content/          # Articles & videos
│   │   │   ├── Chat/             # Real-time messaging
│   │   │   ├── Profile/          # User profile
│   │   │   └── Admin/            # Admin dashboard
│   │   ├── Components/           # Reusable UI components
│   │   └── Resources/            # Assets, localization
│   └── Package.swift             # Swift Package Manager
│
└── functions/                    # Firebase Cloud Functions
    ├── src/
    │   └── index.ts              # All cloud functions
    ├── package.json
    └── tsconfig.json
```

## Setup Instructions

### Prerequisites
- Xcode 15.0+
- iOS 17.0+
- Node.js 18+ (for Cloud Functions)
- Firebase CLI

### iOS App Setup

1. **Clone the repository**
   ```bash
   cd /Users/berk.arslan/Desktop/brosHub
   ```

2. **Create Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com)
   - Create a new project
   - Add an iOS app with bundle ID `com.kuafor.app`
   - Download `GoogleService-Info.plist`

3. **Configure Firebase**
   - Place `GoogleService-Info.plist` in `KuaforApp/KuaforApp/`
   - Enable the following services in Firebase Console:
     - Authentication (Phone + Apple Sign In)
     - Cloud Firestore
     - Cloud Storage
     - Cloud Messaging

4. **Open in Xcode**
   ```bash
   open KuaforApp/KuaforApp.xcodeproj
   ```

5. **Add Firebase SDK via SPM**
   - In Xcode: File → Add Package Dependencies
   - Add: `https://github.com/firebase/firebase-ios-sdk.git`
   - Select: FirebaseAuth, FirebaseFirestore, FirebaseStorage, FirebaseMessaging

6. **Configure Signing**
   - Select your development team
   - Enable Push Notifications capability
   - Enable Sign in with Apple capability

7. **Build and Run**

### Cloud Functions Setup

1. **Install dependencies**
   ```bash
   cd functions
   npm install
   ```

2. **Login to Firebase**
   ```bash
   firebase login
   ```

3. **Initialize project**
   ```bash
   firebase init
   ```

4. **Deploy functions**
   ```bash
   npm run deploy
   ```

## Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users - users can only read/write their own document
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null && 
                    get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff'];
    }
    
    // Branches - public read
    match /branches/{branchId} {
      allow read: if true;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Services - public read
    match /services/{serviceId} {
      allow read: if true;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Appointments
    match /appointments/{appointmentId} {
      allow read: if request.auth != null && 
                    (resource.data.customerId == request.auth.uid ||
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff']);
      allow create: if request.auth != null && request.resource.data.customerId == request.auth.uid;
      allow update: if request.auth != null && 
                      (resource.data.customerId == request.auth.uid ||
                       get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff']);
    }
    
    // Chat - participants only
    match /conversations/{conversationId} {
      allow read, write: if request.auth != null && 
                           (resource.data.customerId == request.auth.uid ||
                            get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff']);
    }
    
    match /chatMessages/{messageId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
    }
    
    // Content - public read
    match /content/{contentId} {
      allow read: if true;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Hair Styles - public read
    match /hairStyles/{styleId} {
      allow read: if true;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Announcements - public read
    match /announcements/{announcementId} {
      allow read: if true;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

## Initial Data Setup

After setting up Firebase, create the initial admin user:

1. Sign up with your phone number in the app
2. Go to Firebase Console → Firestore
3. Find your user document in `users` collection
4. Change `role` from `customer` to `admin`

Then add sample data:
- Add branches to `branches` collection
- Add services to `services` collection
- Add hair styles to `hairStyles` collection

## Design System

### Colors
- **Primary (Gold)**: `#D4AF37`
- **Background**: `#000000`
- **Surface**: `rgba(255, 255, 255, 0.1)`
- **Text Primary**: `#FFFFFF`
- **Text Secondary**: `rgba(255, 255, 255, 0.7)`

### Typography
- **Title**: Didot Bold
- **Headline**: SF Pro Semibold
- **Body**: SF Pro Regular
- **Caption**: SF Pro Medium

## Cost Estimation

For 50-100 daily users:
- **Firestore**: ~$0-5/month (under free tier)
- **Auth**: Free (under 10K verifications/month)
- **Storage**: ~$0-2/month
- **Cloud Functions**: ~$0-5/month
- **FCM**: Free

**Total: ~$0-15/month** (likely stays within free tier)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is proprietary software. All rights reserved.

