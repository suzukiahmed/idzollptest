import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/services/google_auth_service.dart';
import 'package:idzo_lite/app/notification/notification_handler.dart';
import 'package:idzo_lite/app/notification/notification_service.dart';
import 'package:idzo_lite/app/notification/notification_token_manager.dart';
import 'package:idzo_lite/app/notification/local_notification_service.dart';
import 'package:idzo_lite/app/screens/auth/view/splash_screen.dart';
import 'package:idzo_lite/app/services/app_initialization_service.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiredash/wiredash.dart';
import 'firebase_options.dart';

//don't edit
//idzo_lite@123
// Register the background handler at the top level
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase for background handler
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint("Handling a background message: ${message.messageId}");
}

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize app services
  await AppInitializationService.instance.initialize();

  ApiService.initialize();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize notifications only for mobile platforms (iOS and Android)
  if (!kIsWeb) {
    try {
      // Set up background message handler
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Initialize notification service and request permissions
      await NotificationService.instance.initialize();
      await NotificationService.instance.requestPermission();

      // Initialize token manager and send token to server
      await NotificationTokenManager.instance.initialize();
      await NotificationTokenManager.instance.sendTokenToServer();

      // Initialize local notification service (with error handling)
      try {
        await LocalNotificationService.instance.initialize(
          onNotificationTap: (payload) {
            // Handle notification tap - you can customize this
            debugPrint("Local notification tapped with payload: $payload");
          },
        );
        debugPrint("Local notifications initialized successfully");
      } catch (e) {
        debugPrint("Warning: Local notification initialization failed: $e");
        // Continue app initialization even if local notifications fail
      }
    } catch (e) {
      debugPrint("Warning: Notification services initialization failed: $e");
      // Continue app initialization even if notifications fail
    }
  }

  await GoogleAuthService.initialize();

  // Listen for token refresh
  FirebaseMessaging.instance.onTokenRefresh.listen(
    (token) {
      NotificationTokenManager.instance.registerToken(token);
    },
  );

  runApp(
    const IdzoLiteApp(),
  );
}

clear() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.clear();
}

class IdzoLiteApp extends StatelessWidget {
  const IdzoLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    return ProviderScope(
      child: NotificationHandler(
        child: Wiredash(
          projectId: 'idzo-lite-vh2oafi',
          secret: 'c8PdW0dHbu70wphRWb97ViFeMjc2QqlX',
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'IDZO',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryColor,
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(
                0xFFF8FAFB,
              ),
              useMaterial3: true,
              dividerColor: AppColors.borderGrey,
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(
                  0xFFF8FAFB,
                ),
                systemOverlayStyle: SystemUiOverlayStyle.dark,
                elevation: 0,
                scrolledUnderElevation: 1,
                centerTitle: true,
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                color: Colors.white,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: AppColors.borderGrey.withOpacity(0.5),
                    width: 0.5,
                  ),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.borderGrey.withOpacity(0.5),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.borderGrey.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primaryColor,
                    width: 2,
                  ),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryColor,
                  surfaceTintColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: AppColors.borderGrey.withOpacity(0.5),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
              filledButtonTheme: FilledButtonThemeData(
                style: FilledButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
              progressIndicatorTheme: const ProgressIndicatorThemeData(
                color: AppColors.primaryColor,
              ),
            ),
            home: const SplashScreen(),
          ),
        ),
      ),
    );
  }
}
