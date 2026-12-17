import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/home/home_provider.dart';
import 'package:guestbook/app/settings/capture_settings_service.dart';
import 'package:guestbook/config/config.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await dotenv.load(fileName: ".env");
  final settings = await CaptureSettingsService().load();

  runApp(
    ProviderScope(
      overrides: [
        faceOverlayEnabled.overrideWith((ref) => settings.faceOverlayEnabled),
        faceVisibilityEnabled.overrideWith(
          (ref) => settings.faceVisibilityEnabled,
        ),
        cameraFacing.overrideWith(
          (ref) => settings.qrCameraFacing == CaptureSettings.cameraBack
              ? CameraFacing.back
              : CameraFacing.front,
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guest Book',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      routes: AppRoute.router,
      initialRoute: '/init',
    );
  }
}
