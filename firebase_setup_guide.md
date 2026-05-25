# Firebase Setup Guide for Employee Attendance App

Follow these steps to connect this Flutter application to your Firebase Project.

## Step 1: Create a Firebase Project
1. Open the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project**, enter a name (e.g., `Employee Attendance App`), and click **Continue**.
3. Choose whether to enable Google Analytics (optional) and click **Create project**.

## Step 2: Enable Firebase Authentication
1. In the Firebase console sidebar, expand **Build** and click **Authentication**.
2. Click **Get Started**.
3. Under the **Sign-in method** tab, click **Email/Password**.
4. Enable the **Email/Password** switch and click **Save**.

## Step 3: Set Up Cloud Firestore Database
1. Under **Build** in the sidebar, click **Firestore Database**.
2. Click **Create database**.
3. Choose **Start in test mode** or production mode. (Test mode is okay initially, but make sure to deploy the rules from `firestore.rules` later).
4. Choose your database location and click **Enable**.

## Step 4: Setup Platform Configurations

### For Android:
1. In the Firebase console home page, click the **Android icon** to add Android to your app.
2. Enter the **Android Package Name**: `com.attendance.employee` (Matches the org set in our project).
3. (Optional) Enter the App Nickname and SHA-1 certificate fingerprint.
4. Click **Register app**.
5. Download the `google-services.json` file.
6. Move `google-services.json` into your Flutter project at: `android/app/google-services.json`.

### For iOS:
1. In the Firebase console, click **Add app** and select **iOS**.
2. Enter the **iOS Bundle ID**: `com.attendance.employee`.
3. Click **Register app**.
4. Download the `GoogleService-Info.plist` file.
5. In Xcode, drag `GoogleService-Info.plist` into the `Runner` directory of your Flutter app.

### For Web (or Firebase CLI Config):
You can also use the modern FlutterFire CLI to configure both platforms automatically:
1. Install Firebase CLI on your system: `npm install -g firebase-tools`
2. Log in: `firebase login`
3. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
4. Run inside the project directory: `flutterfire configure`
5. Select your Firebase project and select the target platforms (Android, iOS). This will auto-generate the `firebase_options.dart` file.

## Step 5: Configure First Admins & Data (Firestore)
To make a user an Admin:
- Register a user through the app first.
- Go to the Firestore console under the `employees` collection, find that user's document (matches their Auth UID), and update the `role` field value from `"employee"` to `"admin"`.
- Alternatively, you can add their UID as a document inside an `admins` collection.

Now you can run the app using `flutter run`!
