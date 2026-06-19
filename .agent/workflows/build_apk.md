---
description: Build an Android APK for testing
---

To build an APK for your Flutter app, follow these steps:

1.  **Stop the running app**: If you have the app running in the terminal (like `flutter run`), stop it by pressing `Ctrl+C`.

2.  **Run the build command**:
    Execute the following command in your terminal to build the APK. This will create a 'fat' APK that works on all Android architectures (arm, x86, etc.).

    ```bash
    flutter build apk --debug
    ```
    *Note: We use `--debug` here for testing purposes as it builds faster and allows you to use the Flutter DevTools. For a release version, you would use `flutter build apk --release`.*

3.  **Locate the APK**:
    Once the build finishes, the APK will be located at:
    `build/app/outputs/flutter-apk/app-debug.apk`

4.  **Install on Device**:
    - Connect your Android phone to your PC via USB.
    - Copy the `app-debug.apk` file to your phone.
    - Open the file on your phone to install it.

// turbo
5.  (Optional) If you have an Android device connected and want to install directly:
    ```bash
    flutter install
    ```
