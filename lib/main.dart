import 'package:eventhub/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:eventhub/views/bottomNavigationBar.dart';
import 'package:eventhub/views/splash.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eventhub/views/resetPassword.dart';
import 'package:eventhub/theme/app_theme.dart';
import 'package:eventhub/controller/themeController.dart';

// void main() {
//   GoogleFonts.config.allowRuntimeFetching = false;

//   Get.put(ThemeController());

//   runApp(const MyApp());
// }
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); //phle initialize krlo saari cheezain phle yh iss liye important hy k hm main func ko rok rhe hyn
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeController>();

    return GetMaterialApp(
      title: 'Event Hub',

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: controller.selectedTheme,

      home: const SplashScreen(),

      getPages: [
        GetPage(
          name: '/Bottomnavigationbar',
          page: () => Bottomnavigationbar(),
        ),
        GetPage(
          name: '/ResetPasswordScreen',
          page: () =>
              ResetPasswordScreen(initialToken: Get.parameters['token'] ?? ''),
        ),
      ],
    );
  }
}
