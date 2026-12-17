import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:double_back_to_close_app/double_back_to_close_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guestbook/app/app.dart';
import 'package:guestbook/app/common/app_background.dart';
import 'package:guestbook/app/settings/capture_settings_service.dart';
import 'package:guestbook/app/settings/update_service.dart';
import 'package:guestbook/config/app_info.dart';
import 'package:guestbook/utils/utils.dart';
import 'package:tiny_alert/tiny_alert.dart';

const _bg = Color(0xFF070B08);
const _surface = Color(0xFF111711);
const _gold = Color(0xFFC9C94F);
const _text = Color(0xFFF7F7F2);
const _muted = Color(0xFFA7AD9E);

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  final _qrBarCodeScannerDialogPlugin = QrCodeScannerDialog();
  final CaptureSettingsService _settingsService = CaptureSettingsService();
  final PageController _pageController = PageController();
  Timer? _carouselTimer;
  Timer? _syncTimer;
  int _slideIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startCarousel();
    _syncTimer = Timer.periodic(const Duration(hours: 1), (_) {
      _syncCarousel();
    });
    Future.microtask(() => _syncCarousel(force: true));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncCarousel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _carouselTimer?.cancel();
    _syncTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _syncCarousel({bool force = false}) async {
    if (!mounted) return;
    await ref.read(carouselSyncServiceProvider).sync(
          force: force,
          onChanged: () {
            if (mounted) ref.invalidate(carouselItemsProvider);
          },
        );
    if (mounted) ref.invalidate(carouselItemsProvider);
  }

  void _startCarousel() {
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final items = ref.read(carouselItemsProvider).valueOrNull ?? const [];
      if (items.length < 2) return;
      final next = (_slideIndex + 1) % items.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void onCaptured(BuildContext context, String nomorvisit) {
    ref.invalidate(homeGetScan(nomorvisit));
    showDialog(
      context: context,
      builder: (BuildContext ctx) =>
          Consumer(builder: (BuildContext _, WidgetRef ref, Widget? child) {
        AsyncValue<Scan> scan = ref.watch(homeGetScan(nomorvisit));
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: SingleChildScrollView(
            child: scan.when(
              data: (data) => PopupScan(scan: data),
              error: (er, trash) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "Error $er",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: LinearProgressIndicator(color: _gold),
              ),
            ),
          ),
        );
      }),
    );
  }

  Future<void> _logout() async {
    TinyAlert.confirm(context,
        title: "Confirmation?",
        message: "Are you sure you want to logout?", onConfirm: () async {
      await AuthService().logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/init', (route) => false);
      }
    });
  }

  Future<void> _openSettings() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Consumer(
        builder: (context, ref, _) {
          final overlayEnabled = ref.watch(faceOverlayEnabled);
          final visibilityEnabled = ref.watch(faceVisibilityEnabled);

          return Dialog.fullscreen(
            backgroundColor: _bg,
            child: Scaffold(
              backgroundColor: _bg,
              appBar: AppBar(
                backgroundColor: _bg,
                foregroundColor: _text,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close),
                  tooltip: 'Tutup',
                ),
                title: const Text('Pengaturan'),
              ),
              body: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Text(
                      'Atur tampilan kamera face capture.',
                      style: TextStyle(color: _muted, fontSize: 13),
                    ),
                  ),
                  SwitchListTile(
                    value: overlayEnabled,
                    onChanged: (value) async {
                      ref.read(faceOverlayEnabled.notifier).state = value;
                      await _settingsService.setFaceOverlayEnabled(value);
                    },
                    title: const Text(
                      'Tampilkan overlay wajah',
                      style: TextStyle(color: _text),
                    ),
                    subtitle: const Text(
                      'Kotak deteksi pada preview kamera',
                      style: TextStyle(color: _muted),
                    ),
                    secondary: const Icon(
                      Icons.crop_free,
                      color: Colors.white70,
                    ),
                    activeColor: _gold,
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  SwitchListTile(
                    value: visibilityEnabled,
                    onChanged: (value) async {
                      ref.read(faceVisibilityEnabled.notifier).state = value;
                      await _settingsService.setFaceVisibilityEnabled(value);
                    },
                    title: const Text(
                      'Tampilkan visibilitas wajah',
                      style: TextStyle(color: _text),
                    ),
                    subtitle: const Text(
                      'Peringatan wajah menoleh, terpotong, atau terlalu jauh',
                      style: TextStyle(color: _muted),
                    ),
                    secondary: const Icon(
                      Icons.visibility_outlined,
                      color: Colors.white70,
                    ),
                    activeColor: _gold,
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  ListTile(
                    leading: const Icon(Icons.system_update, color: _gold),
                    title: const Text(
                      'Cek pembaruan',
                      style: TextStyle(color: _text),
                    ),
                    subtitle: Text(
                      'Versi saat ini v$appVersion',
                      style: const TextStyle(color: _muted),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: _muted),
                    onTap: () => _checkForUpdates(context),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _checkForUpdates(BuildContext context) async {
    final service = UpdateService();
    BuildContext? progressContext;
    final progress = ValueNotifier<double>(0);

    try {
      final update = await service.check();
      if (!context.mounted) return;

      if (update == null) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text('Pembaruan', style: TextStyle(color: _text)),
            content: const Text(
              'Aplikasi sudah menggunakan versi terbaru.',
              style: TextStyle(color: _muted),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
        return;
      }

      final accepted = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: _surface,
          title: const Text(
            'Pembaruan tersedia',
            style: TextStyle(color: _text),
          ),
          content: Text(
            'Versi ${update.version} (build ${update.buildNumber}) tersedia.\n\n'
            'Unduh dan pasang sekarang?',
            style: const TextStyle(color: _muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Nanti'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Unduh'),
            ),
          ],
        ),
      );
      if (accepted != true || !context.mounted) return;

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          progressContext = dialogContext;
          return AlertDialog(
            backgroundColor: _surface,
            title: const Text(
              'Mengunduh pembaruan',
              style: TextStyle(color: _text),
            ),
            content: ValueListenableBuilder<double>(
              valueListenable: progress,
              builder: (context, value, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LinearProgressIndicator(
                    value: value > 0 ? value : null,
                    color: _gold,
                    backgroundColor: Colors.white12,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${(value * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      );

      final file = await service.download(
        update,
        (value) => progress.value = value,
      );
      if (progressContext != null && progressContext!.mounted) {
        Navigator.of(progressContext!).pop();
      }
      progress.dispose();
      if (!context.mounted) return;

      final installed = await service.install(file);
      if (!installed && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _surface,
            title: const Text(
              'Izin diperlukan',
              style: TextStyle(color: _text),
            ),
            content: const Text(
              'Izinkan instalasi aplikasi dari AREA31 Guestbook di pengaturan '
              'Android, lalu coba lagi.',
              style: TextStyle(color: _muted),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    } catch (error) {
      if (progressContext != null && progressContext!.mounted) {
        Navigator.of(progressContext!).pop();
      }
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: _surface,
          title: const Text(
            'Gagal memeriksa pembaruan',
            style: TextStyle(color: _text),
          ),
          content: Text('$error', style: const TextStyle(color: _muted)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _scan() async {
    final size = MediaQuery.of(context).size;
    final shortest = size.shortestSide;
    final scannerSize =
        shortest > 700 ? 500.0 : (shortest - 72).clamp(240.0, 400.0).toDouble();

    _qrBarCodeScannerDialogPlugin.getScannedQrBarCode(
      context: context,
      cameraFacing: ref.watch(cameraFacing),
      switchCamera: true,
      size: scannerSize,
      onCode: (code) {
        ref.invalidate(homeGetScan);
        onCaptured(context, code ?? "");
      },
      onCameraChanged: (val) {
        ref.read(cameraFacing.notifier).state = val;
        unawaited(
          _settingsService.setQrCameraFacing(
            val == CameraFacing.back
                ? CaptureSettings.cameraBack
                : CaptureSettings.cameraFront,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<CarouselItem>>>(carouselItemsProvider,
        (previous, next) {
      final items = next.valueOrNull;
      if (items != null && items.isNotEmpty && _slideIndex >= items.length) {
        _slideIndex = 0;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) _pageController.jumpToPage(0);
        });
      }
    });

    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      backgroundColor: _bg,
      body: AppBackground(
        child: DoubleBackToCloseApp(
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
          child: SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: isLandscape
                      ? _buildLandscapeBody()
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'VISITOR MANAGEMENT',
                                style: TextStyle(
                                  color: _gold,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Selamat datang\ndi AREA31',
                                style: TextStyle(
                                  color: _text,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  height: 1.13,
                                ),
                              ),
                              const SizedBox(height: 22),
                              _buildCarousel(),
                              const SizedBox(height: 22),
                              _buildSteps(),
                            ],
                          ),
                        ),
                ),
                if (!isLandscape) _buildBottom(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VISITOR MANAGEMENT',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Selamat datang di AREA31',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _text,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.13,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, leftConstraints) {
                      const footerHeight = 34.0;
                      final maxCarouselHeight = math.max(
                        140.0,
                        leftConstraints.maxHeight - footerHeight - 10,
                      );
                      final carouselHeight = math.min(
                        leftConstraints.maxWidth * 4 / 5,
                        maxCarouselHeight,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: carouselHeight,
                            child: _buildCarousel(),
                          ),
                          const Spacer(),
                          SizedBox(
                            height: footerHeight,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Arahkan QR code ke kamera',
                                  style: TextStyle(color: _muted, fontSize: 10),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'DATACENTER  •  TELEPORT  •  CONNECTIVITY',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: _muted,
                                          fontSize: 7,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'v$appVersion',
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 7,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                const SizedBox(height: 50),
                _buildSteps(),
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: _buildScanCard(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 4),
      child: Row(
        children: [
          Image.asset(
            'assets/img/logo_small.png',
            width: 110,
            fit: BoxFit.contain,
          ),
          const Spacer(),
          const _LiveClock(),
          const SizedBox(width: 12),
          PopupMenuButton<String>(
            color: _surface,
            surfaceTintColor: Colors.transparent,
            offset: const Offset(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.more_vert, color: _text),
            ),
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                onTap: _openSettings,
                child: const Row(
                  children: [
                    Icon(Icons.settings, color: Colors.white70),
                    SizedBox(width: 8),
                    Text(
                      'Pengaturan',
                      style: TextStyle(color: _text),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(color: Colors.white12),
              PopupMenuItem<String>(
                onTap: _logout,
                child: const Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCarousel({double? height}) {
    final itemsAsync = ref.watch(carouselItemsProvider);
    return itemsAsync.when(
      data: (items) => items.isEmpty
          ? _buildFallbackCarousel(height: height)
          : _buildCarouselPages(items, height: height),
      loading: () => _buildFallbackCarousel(height: height),
      error: (_, __) => _buildFallbackCarousel(height: height),
    );
  }

  Widget _buildFallbackCarousel({double? height}) {
    return _buildCarouselPages(
      const [
        CarouselItem(
          id: -1,
          title: 'Purpose built.\nFuture ready.',
          subtitle: '20.000 m2  •  8 data hall  •  3.500 m2 teleport',
          mediaType: CarouselMediaType.image,
          localPath: 'assets/img/slide-1.png',
          updatedAt: '',
          sortOrder: 0,
        ),
      ],
      height: height,
    );
  }

  Widget _buildCarouselPages(List<CarouselItem> items, {double? height}) {
    final activeIndex = _slideIndex.clamp(0, items.length - 1);
    return SizedBox(
      height: height ?? 300,
      child: PageView.builder(
        controller: _pageController,
        itemCount: items.length,
        onPageChanged: (index) {
          setState(() => _slideIndex = index);
          _startCarousel();
        },
        itemBuilder: (context, index) =>
            _buildSlideCard(items[index], index, items.length, activeIndex),
      ),
    );
  }

  Widget _buildSlideCard(
    CarouselItem item,
    int index,
    int count,
    int activeIndex,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 240;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildMedia(item, index == activeIndex),
                      Container(color: Colors.black.withValues(alpha: 0.25)),
                      Positioned(
                        top: compact ? 8 : 14,
                        right: compact ? 8 : 14,
                        child: Container(
                          width: 52,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${(index + 1).toString().padLeft(2, '0')} / ${count.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: compact
                    ? const EdgeInsets.fromLTRB(14, 8, 14, 8)
                    : const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _text,
                        fontSize: compact ? 13 : 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    if (item.subtitle?.isNotEmpty == true) ...[
                      SizedBox(height: compact ? 3 : 4),
                      Text(
                        item.subtitle!,
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _muted,
                          fontSize: compact ? 9 : 10,
                          height: 1.35,
                        ),
                      ),
                    ],
                    SizedBox(height: compact ? 8 : 10),
                    Row(
                      children: [
                        for (var i = 0; i < count; i++)
                          GestureDetector(
                            onTap: () => _pageController.animateToPage(
                              i,
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              width: i == index ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i == index
                                    ? _gold
                                    : Colors.white.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        const Spacer(),
                        if (count > 1 && !compact)
                          const Text(
                            'Geser',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 8,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMedia(CarouselItem item, bool active) {
    if (item.mediaType == CarouselMediaType.video) {
      return CarouselVideo(path: item.localPath, active: active);
    }

    if (item.localPath.startsWith('assets/')) {
      return Image.asset(
        item.localPath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const ColoredBox(
          color: Color(0xFF0D140F),
          child: Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white38,
            ),
          ),
        ),
      );
    }

    return Image.file(
      File(item.localPath),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const ColoredBox(
        color: Color(0xFF0D140F),
        child: Center(
          child:
              Icon(Icons.image_not_supported_outlined, color: Colors.white38),
        ),
      ),
    );
  }

  Widget _buildSteps({bool compact = false}) {
    const steps = ['Pindai QR', 'Konfirmasi', 'Selesai'];
    return Container(
      padding: compact
          ? const EdgeInsets.fromLTRB(12, 8, 12, 8)
          : const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        color: _surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.only(
                  top: compact ? 10 : 14,
                  left: 6,
                  right: 6,
                ),
                child: Container(
                  width: 20,
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _gold.withValues(alpha: 0.10),
                        _gold.withValues(alpha: 0.35),
                        _gold.withValues(alpha: 0.10),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    width: compact ? 22 : 30,
                    height: compact ? 22 : 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == 0 ? _gold : Colors.transparent,
                      border: Border.all(
                        color: i == 0 ? _gold : _gold.withValues(alpha: 0.28),
                      ),
                      boxShadow: i == 0
                          ? [
                              BoxShadow(
                                color: _gold.withValues(alpha: 0.22),
                                blurRadius: 14,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      '0${i + 1}',
                      style: TextStyle(
                        color: i == 0 ? _bg : _gold,
                        fontSize: compact ? 8 : 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 4 : 9),
                  Text(
                    steps[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: i == 0 ? _text : _muted,
                      fontSize: compact ? 10 : 11,
                      fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScanCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        final iconBox = (shortest * 0.42).clamp(46.0, 88.0).toDouble();
        final iconSize = iconBox * 0.72;
        final labelSize = (shortest * 0.11).clamp(11.0, 18.0).toDouble();
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE9E98F), _gold],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
            boxShadow: [
              BoxShadow(
                color: _gold.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _scan,
              borderRadius: BorderRadius.circular(18),
              splashColor: Colors.black.withValues(alpha: 0.06),
              highlightColor: Colors.black.withValues(alpha: 0.04),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: iconBox,
                      height: iconBox,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(iconBox * 0.22),
                      ),
                      child: Icon(
                        Icons.qr_code_2_rounded,
                        color: Colors.black,
                        size: iconSize,
                      ),
                    ),
                    SizedBox(height: iconBox * 0.18),
                    Text(
                      'PINDAI QR',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: labelSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottom() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 120,
            child: _buildScanCard(),
          ),
          const SizedBox(height: 40),
          const Text(
            'Arahkan QR code ke kamera',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
          const SizedBox(height: 14),
          const Text(
            'DATACENTER  •  TELEPORT  •  CONNECTIVITY',
            style: TextStyle(
              color: _muted,
              fontSize: 8,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'v$appVersion',
            style: const TextStyle(
              color: _muted,
              fontSize: 8,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveClock extends StatefulWidget {
  const _LiveClock();

  @override
  State<_LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<_LiveClock> {
  static const _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _time {
    final hh = _now.hour.toString().padLeft(2, '0');
    final mm = _now.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String get _date =>
      '${_days[_now.weekday - 1]}, ${_now.day} ${_months[_now.month - 1]} ${_now.year}';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _time,
          style: const TextStyle(
            color: _text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _date,
          style: const TextStyle(
            color: _muted,
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
