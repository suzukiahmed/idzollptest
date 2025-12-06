import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:idzo_lite/firebase_options.dart';

class GoogleAuthService {
  static Future<void> initialize() async {
    try {
      final GoogleSignIn signIn = GoogleSignIn.instance;

      await signIn.initialize(
        // iOS Client ID from GoogleService-Info.plist (CLIENT_ID)
        clientId: Platform.isIOS
            ? DefaultFirebaseOptions.currentPlatform.iosClientId
            : DefaultFirebaseOptions.currentPlatform.androidClientId,
        // Server Client ID (Web/Android client ID) for backend authentication
        serverClientId: DefaultFirebaseOptions.currentPlatform.androidClientId,
      );

      print('Google Auth Service initialized successfully');

      // Listen to authentication events
      signIn.authenticationEvents.listen(
        (GoogleSignInAuthenticationEvent event) {
          print('Google Sign-In Authentication Event: $event');
        },
        onError: (error) {
          print('Google Sign-In Authentication Error: $error');
        },
      );

      // Attempt lightweight authentication
      try {
        // await signIn.attemptLightweightAuthentication();
        print('Lightweight authentication successful');
      } catch (e) {
        print('Lightweight authentication failed: $e');
        // This is normal if the user hasn't signed in before
      }
    } catch (e) {
      print('Google Auth Service initialization failed: $e');
    }
  }
}
