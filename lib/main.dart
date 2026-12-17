import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

class MizzyAdConfig {
  static const String gameId = '800538831';
  static const String rewardedPlacementId = 'BP_Rewarded_Android';
  static const String interstitialPlacementId = 'BP_Interstitial_Android';
  static const String bannerPlacementId = 'BP_Banner_Android';
  static const bool testMode = true;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MizzyApp());
}

class MizzyApp extends StatelessWidget {
  const MizzyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mizzy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const MizzyHomeScreen(),
    );
  }
}

class MizzyHomeScreen extends StatefulWidget {
  const MizzyHomeScreen({super.key});

  @override
  State<MizzyHomeScreen> createState() => _MizzyHomeScreenState();
}

class _MizzyHomeScreenState extends State<MizzyHomeScreen> {
  final TextEditingController _urlController = TextEditingController();
  bool _isUnlocked = false;
  String? _unlockedUrl;
  String _adStatus = 'Initializing ad network...';

  @override
  void initState() {
    super.initState();
    _initializeAdsOnLaunch();
  }

  void _initializeAdsOnLaunch() {
    UnityAds.init(
      gameId: MizzyAdConfig.gameId,
      testMode: MizzyAdConfig.testMode,
      onComplete: () {
        if (!mounted) return;
        setState(() {
          _adStatus = 'Ad network connected';
        });
        _loadAndShowInterstitialAd();
      },
      onFailed: (error, message) {
        if (!mounted) return;
        setState(() {
          _adStatus = 'Ad standby: $message';
        });
      },
    );
  }

  void _loadAndShowInterstitialAd() {
    UnityAds.load(
      placementId: MizzyAdConfig.interstitialPlacementId,
      onComplete: (placementId) {
        UnityAds.showVideoAd(
          placementId: placementId,
          onComplete: (placementId) {
            if (!mounted) return;
            setState(() {
              _adStatus = 'Ready for link processing';
            });
          },
          onFailed: (placementId, error, message) {
            if (!mounted) return;
            setState(() {
              _adStatus = 'Ready for link processing';
            });
          },
        );
      },
      onFailed: (placementId, error, message) {
        if (!mounted) return;
        setState(() {
          _adStatus = 'Ready for link processing';
        });
      },
    );
  }

  void _handleUnlock() {
    final raw = _urlController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid URL to continue.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final normalizedUrl =
        raw.startsWith('http://') || raw.startsWith('https://')
            ? raw
            : 'https://$raw';

    setState(() {
      _unlockedUrl = normalizedUrl;
      _isUnlocked = true;
    });
  }

  void _copyUnlockedUrl() {
    final target = _unlockedUrl;
    if (target == null || target.isEmpty) return;
    Clipboard.setData(ClipboardData(text: target));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unlocked link copied to clipboard.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _resetForm() {
    _urlController.clear();
    setState(() {
      _isUnlocked = false;
      _unlockedUrl = null;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Mizzy',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _adStatus,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Unlock Destination Link',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Paste your target link below and process it instantly.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _urlController,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              labelText: 'Destination URL',
                              hintText: 'https://example.com/resource',
                              prefixIcon: const Icon(Icons.link_rounded),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                              onPressed: _handleUnlock,
                              icon: const Icon(Icons.lock_open_rounded),
                              label: const Text(
                                'Continue & Unlock',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_isUnlocked && _unlockedUrl != null)
                    Card(
                      elevation: 0,
                      color: const Color(0xFFF0FDF4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFF86EFAC)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF16A34A),
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Link Ready',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Color(0xFF14532D),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SelectableText(
                              _unlockedUrl!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF166534),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _copyUnlockedUrl,
                                    icon: const Icon(Icons.copy_rounded, size: 18),
                                    label: const Text('Copy Link'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                TextButton(
                                  onPressed: _resetForm,
                                  child: const Text('Clear'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          UnityBannerAd(
            placementId: MizzyAdConfig.bannerPlacementId,
          ),
        ],
      ),
    );
  }
}
