import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:guestbook/app/common/app_background.dart';

class InitPage extends ConsumerStatefulWidget {
  const InitPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _InitPageState();
}

class _InitPageState extends ConsumerState<InitPage> {
  @override
  void initState() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    Future.microtask(() async {
      await Future.delayed(const Duration(seconds: 1));
      var check = await ref.read(authRefresToken.future);
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, check == null ? '/login' : '/', (route) => false);
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      body: AppBackground(
        child: Container(
          width: double.maxFinite,
          height: double.maxFinite,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: SizedBox(
            width: size.width > 350 ? 350 : size.width - 30,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(tag: 'logo', child: Image.asset("assets/img/splash.png")),
                const SizedBox(height: 40),
                const LinearProgressIndicator(
                  color: Colors.amber,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
