import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';

class TextValue extends StatelessWidget {
  const TextValue({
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

class PopupScan extends ConsumerStatefulWidget {
  const PopupScan({super.key, required this.scan});
  final Scan scan;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PopupScanState();
}

class _PopupScanState extends ConsumerState<PopupScan> {
  RoundedLoadingButtonController btnOutCtrl = RoundedLoadingButtonController();

  Future<void> _checkout({required Scan scan}) async {
    var checkin = await HomeService().checkout(scan.nomorvisit.toString());
    if (mounted) Navigator.pop(context);
    if (checkin['status'] == 'success out') {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.grey[800]!.withOpacity(0.8),
            title:
                const Text("Success!", style: TextStyle(color: Colors.white)),
            content: const Text(
                "Check out successfully!\nThank you for using our service.",
                style: TextStyle(color: Colors.white)),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.black,
                ),
                child: const Text("Back"),
              )
            ],
          ),
        );
      }
    } else {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Error!"),
            content: const Text("Something wrong, please try again!"),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.black,
                ),
                child: const Text("Back"),
              )
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.scan.error == true ||
        (widget.scan.data?.leveloneValidation != true ||
            widget.scan.data?.validasidata != true)) {
      String msg = 'Your QR-Code can no longer be used!';
      if (widget.scan.data?.status == 'expired') {
        msg = "QR-Code expired";
      } else if (widget.scan.data?.status == 'out') {
        msg = "QR Code has been successfully checked out";
      } else if (widget.scan.status == 'Your status is out') {
        msg = "QR-Code can no longer be used!";
      } else if (widget.scan.status == "Not Validation") {
        msg = "QR-Code Required validation!";
      } else if (widget.scan.data?.leveloneValidation == false) {
        msg = "QR-Code Required validation level one!";
      } else if (widget.scan.data?.validasidata == false) {
        msg = "QR-Code Required validation!";
      } else if (widget.scan.status == 'not found') {
        msg = "QR-Code is not registered!";
      } else if (widget.scan.code == 'token_not_valid') {
        msg = "QR-Code is invalid or expired!";
      } else if (widget.scan.status == 'ERROR') {
        msg = "QR-Code is not registered!";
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
            TextValue(
                label: "Visitor No.", value: widget.scan.nomorvisit.toString()),
            TextValue(
                label: "Visitor Type",
                value:
                    toBeginningOfSentenceCase(widget.scan.data?.typevisitor) ??
                        "-"),
            TextValue(
                label: "Name",
                value:
                    toBeginningOfSentenceCase(widget.scan.data?.name) ?? "-"),
            TextValue(
                label: "Company", value: widget.scan.data?.company ?? "-"),
            TextValue(
                label: "Visit for",
                value: widget.scan.data?.visitfordescription ?? "-"),
            if (widget.scan.data?.status == 'out')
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
                if (widget.scan.data?.status == 'waiting')
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      ref.read(homeScaned.notifier).state = widget.scan;
                      ImagePicker()
                          .pickImage(
                        source: ImageSource.camera,
                        preferredCameraDevice: CameraDevice.front,
                        imageQuality: 80,
                        maxHeight: 1080,
                        maxWidth: 1080,
                      )
                          .then((xFile) {
                        if (context.mounted) {
                          Navigator.pop(context);
                          if (xFile != null) {
                            File file = File(xFile.path);
                            ref.read(photo.notifier).state = file;
                            Navigator.pushNamed(context, '/checkin');
                          }
                        }
                      });
                    },
                    child: const Text("Check In"),
                  ),
                if (widget.scan.data?.status == 'in')
                  SizedBox(
                    width: 100,
                    height: 40,
                    child: RoundedLoadingButton(
                      controller: btnOutCtrl,
                      color: Colors.amber,
                      valueColor: Colors.black,
                      onPressed: () async {
                        await _checkout(scan: widget.scan);
                        btnOutCtrl.reset();
                      },
                      child: const Text(
                        "Check Out",
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
