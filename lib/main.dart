import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unity_ads_flutter/unity_ads_flutter.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        useMaterial3: true,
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
  bool _sdkInitialized = false;
  bool _isLoadingAd = false;
  String _statusMessage = 'Initializing Unity Ads...';

  // 4-step unlock state
  int _completedSteps = 0;
  final int _totalSteps = 4;
  bool _linkUnlocked = false;
  final String _unlockedUrl = 'https://example.com/mizzy-unlocked-resource';

  // Local test referral & wallet state (no Firebase / no backend)
  int _referralCount = 0;
  final int _rewardPerReferral = 15;
  final int _minWithdrawal = 500;
  final TextEditingController _upiController = TextEditingController();

  int get _walletBalance => _referralCount * _rewardPerReferral;

  @override
  void initState() {
    super.initState();
    _initUnityAds();
  }

  @override
  void dispose() {
    _upiController.dispose();
    super.dispose();
  }

  Future<void> _initUnityAds() async {
    try {
      await UnityAds.init(
        gameId: MizzyAdConfig.gameId,
        testMode: MizzyAdConfig.testMode,
        onComplete: () {
          if (!mounted) return;
          setState(() {
            _sdkInitialized = true;
            _statusMessage = 'Unity Ads ready (Test Mode)';
          });
          _preloadAds();
          _showInterstitialAd(silentIfNotReady: true);
        },
        onFailed: (error, message) {
          if (!mounted) return;
          setState(() {
            _sdkInitialized = false;
            _statusMessage = 'Ad init failed: $message';
          });
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Ad init error: $e';
      });
    }
  }

  Future<void> _preloadAds() async {
    try {
      await UnityAds.load(placementId: MizzyAdConfig.interstitialPlacementId);
      await UnityAds.load(placementId: MizzyAdConfig.rewardedPlacementId);
    } catch (_) {}
  }

  Future<void> _showInterstitialAd({bool silentIfNotReady = false}) async {
    if (!_sdkInitialized) return;
    try {
      await UnityAds.showVideoAd(
        placementId: MizzyAdConfig.interstitialPlacementId,
        onComplete: (placementId) {
          UnityAds.load(placementId: MizzyAdConfig.interstitialPlacementId);
        },
        onFailed: (placementId, error, message) {
          UnityAds.load(placementId: MizzyAdConfig.interstitialPlacementId);
          if (!silentIfNotReady && mounted) {
            _showSnack('Interstitial ad not available right now.');
          }
        },
        onStart: (_) {},
        onSkipped: (placementId) {
          UnityAds.load(placementId: MizzyAdConfig.interstitialPlacementId);
        },
      );
    } catch (_) {
      if (!silentIfNotReady && mounted) {
        _showSnack('Could not display interstitial ad.');
      }
    }
  }

  Future<void> _completeNextStep() async {
    if (_linkUnlocked || _isLoadingAd) return;

    setState(() {
      _isLoadingAd = true;
      _statusMessage = 'Loading rewarded ad...';
    });

    if (!_sdkInitialized) {
      await _initUnityAds();
    }

    await UnityAds.load(placementId: MizzyAdConfig.rewardedPlacementId);

    bool rewardGranted = false;

    try {
      await UnityAds.showVideoAd(
        placementId: MizzyAdConfig.rewardedPlacementId,
        onComplete: (placementId) {
          rewardGranted = true;
        },
        onSkipped: (placementId) {
          rewardGranted = false;
          if (mounted) {
            _showSnack('Watch the full ad to complete this step.');
          }
        },
        onFailed: (placementId, error, message) {
          rewardGranted = false;
          if (mounted) {
            _showSnack('Ad failed ($message). Try again.');
          }
        },
        onStart: (_) {},
      );
    } catch (e) {
      rewardGranted = false;
      if (mounted) {
        _showSnack('Error showing ad: $e');
      }
    }

    if (!mounted) return;

    setState(() {
      _isLoadingAd = false;
      if (rewardGranted && _completedSteps < _totalSteps) {
        _completedSteps += 1;
        if (_completedSteps >= _totalSteps) {
          _linkUnlocked = true;
          _statusMessage = 'All 4 steps completed! Link unlocked.';
        } else {
          _statusMessage = 'Step $_completedSteps of $_totalSteps completed.';
        }
      } else {
        _statusMessage = 'Step not completed yet.';
      }
    });

    await UnityAds.load(placementId: MizzyAdConfig.rewardedPlacementId);
  }

  void _copyUnlockedLink() {
    Clipboard.setData(ClipboardData(text: _unlockedUrl));
    _showSnack('Unlocked link copied to clipboard!');
  }

  void _simulateReferral() {
    setState(() {
      _referralCount += 1;
    });
    _showSnack('Test referral added (+₹$_rewardPerReferral)');
  }

  void _requestWithdrawal() {
    final upi = _upiController.text.trim();
    if (_walletBalance < _minWithdrawal) {
      _showSnack('Minimum ₹$_minWithdrawal required to withdraw.');
      return;
    }
    if (upi.isEmpty || !upi.contains('@')) {
      _showSnack('Enter a valid UPI ID (e.g., name@upi).');
      return;
    }
    setState(() {
      _referralCount = 0;
      _upiController.clear();
    });
    _showSnack('Test withdrawal of ₹$_minWithdrawal+ requested for $upi.');
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mizzy — Link Unlock'),
        actions: [
          IconButton(
            tooltip: 'Show Interstitial',
            icon: const Icon(Icons.ondemand_video),
            onPressed: () => _showInterstitialAd(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ad Status: $_statusMessage',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Text('Game ID: ${MizzyAdConfig.gameId}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unlock Progress: $_completedSteps / $_totalSteps Steps',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: _completedSteps / _totalSteps,
                          minHeight: 10,
                        ),
                        const SizedBox(height: 16),
                        if (!_linkUnlocked)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoadingAd ? null : _completeNextStep,
                              icon: const Icon(Icons.lock_open),
                              label: Text(
                                _isLoadingAd
                                    ? 'Please wait...'
                                    : 'Complete Step ${_completedSteps + 1} (Watch Ad)',
                              ),
                            ),
                          )
                        else ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SelectableText(
                              _unlockedUrl,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _copyUnlockedLink,
                              icon: const Icon(Icons.copy),
                              label: const Text('Copy Unlocked Link'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Refer & Earn (Local Test Mode)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text('Referrals: $_referralCount  |  Rate: ₹$_rewardPerReferral / referral'),
                        Text('Wallet Balance: ₹$_walletBalance  (Min Withdraw: ₹$_minWithdrawal)'),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _simulateReferral,
                          icon: const Icon(Icons.person_add),
                          label: const Text('Simulate +1 Referral (Test)'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _upiController,
                          decoration: const InputDecoration(
                            labelText: 'Enter UPI ID (e.g., user@okicici)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _requestWithdrawal,
                            child: const Text('Request UPI Withdrawal'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_sdkInitialized)
            Container(
              color: Colors.black12,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Center(
                child: UnityBannerAd(
                  placementId: MizzyAdConfig.bannerPlacementId,
                  onLoad: (_) {},
                  onFailed: (_, __, ___) {},
                ),
              ),
            ),
        ],
      ),
    );
  }
}
