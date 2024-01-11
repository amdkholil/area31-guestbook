import 'dart:io';

import 'package:double_back_to_close_app/double_back_to_close_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:guestbook/utils/utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _qrBarCodeScannerDialogPlugin = QrCodeScannerDialog();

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
                  options: CarouselOptions(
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
                                    cameraFacing: CameraFacing.front,
                                    switchCamera: true,
                                    size: size.width > 700 ? 500 : 400,
                                    onCode: (code) {
                                      onCaptured(context, code ?? "");
                                    },
                                  );
                                },
                                style: ButtonStyle(
                                  shape: MaterialStateProperty.all(const CircleBorder()),
                                  padding: MaterialStateProperty.all(const EdgeInsets.all(50)),
                                  backgroundColor: MaterialStateProperty.all(Colors.lightBlueAccent[200]),
                                  overlayColor: MaterialStateProperty.resolveWith<Color?>((states) {
                                    if (states.contains(MaterialState.pressed)) return Colors.lightGreen;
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
          ],
        ),
      ),
    );
  }
}

class TextVaue extends StatelessWidget {
  const TextVaue({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class PopupScan extends ConsumerWidget {
  const PopupScan({super.key, required this.scan});
  final Scan scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (scan.error == true || (scan.data?.leveloneValidation != true || scan.data?.validasidata != true)) {
      String msg = 'Your QR-Code can no longer be used!';
      if (scan.data?.status == 'expired') {
        msg = "QR-Code expired";
      } else if (scan.data?.status == 'out') {
        msg = "QR Code has been successfully checked out";
      } else if (scan.status == 'Your status is out') {
        msg = "QR-Code can no longer be used!";
      } else if (scan.status == 'not found') {
        msg = "QR-Code is not registered!";
      } else if (scan.data?.leveloneValidation != true) {
        msg = "QR-Code Required validation level one!";
      } else if (scan.data?.validasidata != true) {
        msg = "QR-Code Required validation!";
      }

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.white),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("Back"),
            ),
          ],
        ),
      );
    }
    return Container(
      width: 400,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextVaue(label: "Visitor No.", value: scan.nomorvisit.toString()),
            TextVaue(label: "Visitor Type", value: toBeginningOfSentenceCase(scan.data?.typevisitor) ?? "-"),
            TextVaue(label: "Name", value: toBeginningOfSentenceCase(scan.data?.name) ?? "-"),
            TextVaue(label: "Company", value: scan.data?.company ?? "-"),
            if (scan.data?.status != 'out')
              Column(
                children: [
                  TextVaue(label: "Email", value: scan.data?.email ?? "-"),
                  TextVaue(label: "Mobile phone", value: scan.data?.mobilephone ?? "-"),
                  TextVaue(label: "ID Card", value: "${scan.data?.idcardType ?? "-"} ${scan.data?.idcardNo ?? "-"}"),
                ],
              ),
            TextVaue(label: "Visit for", value: scan.data?.visitfordescription ?? "-"),
            if (scan.data?.status == 'out')
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  "QR Code has been used to check out, thank you for visiting..",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.amber[200],
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.max,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Back"),
                ),
                if (scan.data?.status == 'waiting')
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      ref.read(homeScaned.notifier).state = scan;
                      ImagePicker()
                          .pickImage(
                        source: ImageSource.camera,
                        preferredCameraDevice: CameraDevice.front,
                        imageQuality: 80,
                        maxHeight: 1080,
                        maxWidth: 1080,
                      )
                          .then((xFile) {
                        Navigator.pop(context);
                        if (xFile != null) {
                          File file = File(xFile.path);
                          ref.read(photo.notifier).state = file;
                          Navigator.pushNamed(context, '/checkin');
                        }
                      });
                    },
                    child: const Text("Check In"),
                  ),
                if (scan.data?.status == 'in')
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                    ),
                    onPressed: () {
                      ref.read(homeScaned.notifier).state = scan;
                      ImagePicker()
                          .pickImage(
                        source: ImageSource.camera,
                        preferredCameraDevice: CameraDevice.front,
                        imageQuality: 60,
                        maxHeight: 1080,
                        maxWidth: 1080,
                      )
                          .then((xFile) {
                        Navigator.pop(context);
                        if (xFile != null) {
                          File file = File(xFile.path);
                          ref.read(photo.notifier).state = file;
                          Navigator.pushNamed(context, '/checkout');
                        }
                      });
                    },
                    child: const Text("Check Out"),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
