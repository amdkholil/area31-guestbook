import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:intl/intl.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';

class CheckOutPage extends ConsumerStatefulWidget {
  const CheckOutPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CheckOutPageState();
}

class _CheckOutPageState extends ConsumerState<CheckOutPage> {
  RoundedLoadingButtonController btnCtrl = RoundedLoadingButtonController();
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    Scan? scan = ref.read(homeScaned);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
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
                  width: 150,
                ),
              ),
            ),
          ),
          Expanded(
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Image.file(
                      ref.read(photo)!,
                      width: size.width > 420 ? size.width * 0.4 : size.width * 0.6,
                    ),
                    const SizedBox(height: 12),
                    TextValue(label: "Visitor No.", value: scan?.nomorvisit.toString() ?? "-"),
                    TextValue(label: "Visitor Type", value: toBeginningOfSentenceCase(scan?.data?.typevisitor) ?? "-"),
                    TextValue(label: "Name", value: toBeginningOfSentenceCase(scan?.data?.name) ?? "-"),
                    TextValue(label: "Company", value: scan?.data?.company ?? "-"),
                    TextValue(label: "Email", value: scan?.data?.email ?? "-"),
                    TextValue(label: "Mobile phone", value: scan?.data?.mobilephone ?? "-"),
                    TextValue(
                        label: "ID Card", value: "${scan?.data?.idcardType ?? "-"} ${scan?.data?.idcardNo ?? "-"}"),
                    TextValue(label: "Visit for", value: scan?.data?.visitfordescription ?? "-"),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.black,
                ),
                child: const Text("Back"),
              ),
              SizedBox(
                height: 43,
                width: 150,
                child: RoundedLoadingButton(
                  controller: btnCtrl,
                  onPressed: () async {
                    var checkin = await HomeService().checkout(scan!.nomorvisit.toString());
                    if (checkin['status'] == 'success out') {
                      btnCtrl.success();
                      if (context.mounted) {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Success!"),
                            content: const Text("Check out successfully!"),
                            actions: [
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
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
                      btnCtrl.error();
                      if (context.mounted) {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Error!"),
                            content: const Text("Something wrong, please try again!"),
                            actions: [
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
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
                  },
                  color: Colors.amber,
                  child: const Text(
                    "Confirm Check Out",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
