import 'package:double_back_to_close_app/double_back_to_close_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:guestbook/utils/utils.dart';
import 'package:lottie/lottie.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';
import 'package:tiny_alert/tiny_alert.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _qrBarCodeScannerDialogPlugin = QrCodeScannerDialog();
  final RoundedLoadingButtonController btnOutCtrl = RoundedLoadingButtonController();

  @override
  void initState() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  onCaptured(BuildContext context, String nomorvisit) {
    ref.invalidate(homeGetScan(nomorvisit));
    showDialog(
      context: context,
      builder: (BuildContext ctx) => Consumer(builder: (BuildContext _, WidgetRef ref, Widget? child) {
        AsyncValue<Scan> scan = ref.watch(homeGetScan(nomorvisit));
        return Dialog(
          backgroundColor: Colors.grey[800]!.withOpacity(0.8),
          child: scan.when(
            data: (data) => PopupScan(scan: data),
            error: (er, trash) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                "Error $er",
                style: const TextStyle(color: Colors.white),
              ),
            ),
            loading: () => const LinearProgressIndicator(),
          ),
        );
      }),
    );
  }

  Future<void> _logout() async {
    TinyAlert.confirm(context, title: "Confirmation?", message: "Are you sure you want to logout?",
        onConfirm: () async {
      await AuthService().logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/init', (route) => false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      body: DoubleBackToCloseApp(
        snackBar: const SnackBar(
          content: Text(
            "Tap back again to exit",
            style: TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.yellow,
          showCloseIcon: true,
          closeIconColor: Colors.black,
          behavior: SnackBarBehavior.floating,
        ),
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              child: Lottie.asset(
                'assets/lottie/wafe.json',
                width: MediaQuery.of(context).size.width,
                fit: BoxFit.fill,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Hero(
                    tag: 'hero',
                    child: Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: Image.asset(
                        'assets/img/splash.png',
                        width: 200,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 35),
                FlutterCarousel(
                  options: FlutterCarouselOptions(
                    height: size.width * 0.35,
                    autoPlay: true,
                    enableInfiniteScroll: true,
                    slideIndicator: CircularWaveSlideIndicator(),
                  ),
                  items: [
                    Image.asset('assets/img/slide-1.png', fit: BoxFit.fill),
                    Image.asset('assets/img/slide-2.png', fit: BoxFit.fill),
                    Image.asset('assets/img/slide-3.png', fit: BoxFit.fill),
                  ],
                ),
                Expanded(
                  child: SizedBox(
                    width: double.maxFinite,
                    child: Stack(
                      children: [
                        Align(
                            alignment: Alignment.center,
                            child: Lottie.asset('assets/lottie/circle-wave.json', height: 360)),
                        Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // button scan
                            SizedBox(width: size.width),
                            Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(color: Colors.lightBlueAccent, spreadRadius: 5, blurRadius: 10),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  _qrBarCodeScannerDialogPlugin.getScannedQrBarCode(
                                    context: context,
                                    cameraFacing: ref.watch(cameraFacing),
                                    switchCamera: true,
                                    size: size.width > 700 ? 500 : 400,
                                    onCode: (code) {
                                      ref.invalidate(homeGetScan);
                                      onCaptured(context, code ?? "");
                                    },
                                    onCameraChanged: (val) {
                                      ref.read(cameraFacing.notifier).state = val;
                                    },
                                  );
                                },
                                style: ButtonStyle(
                                  shape: WidgetStateProperty.all(const CircleBorder()),
                                  padding: WidgetStateProperty.all(const EdgeInsets.all(50)),
                                  backgroundColor: WidgetStateProperty.all(Colors.lightBlueAccent[200]),
                                  overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                    if (states.contains(WidgetState.pressed)) return Colors.lightGreen;
                                    return Colors.greenAccent;
                                  }),
                                ),
                                child: const Text(
                                  "SCAN",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 24, color: Colors.black),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 6,
              top: 8,
              child: PopupMenuButton(
                child: const Icon(Icons.more_vert, color: Colors.white),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: _logout,
                    child: const Row(
                      children: [
                        Icon(
                          Icons.logout,
                          color: Colors.red,
                        ),
                        SizedBox(width: 6),
                        Text(
                          "Logout",
                          style: TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
