import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';
import 'package:url_launcher/url_launcher.dart';

class MizzyAdConfig {
  static const String gameId = '800538831';
  static const String rewardedPlacementId = 'BP_Rewarded_Android';
  static const String interstitialPlacementId = 'BP_Interstitial_Android';
  static const String bannerPlacementId = 'BP_Banner_Android';
  static const bool testMode = false;
}

class AppItem {
  final String name;
  final String category;
  final String description;
  final String playStoreUrl;
  final Color brandColor;
  final IconData icon;
  final String badgeText;

  const AppItem({
    required this.name,
    required this.category,
    required this.description,
    required this.playStoreUrl,
    required this.brandColor,
    required this.icon,
    required this.badgeText,
  });
}

const List<AppItem> kMizzyApps = [
  AppItem(
    name: 'PhonePe',
    category: 'Payments & UPI',
    description: 'Instant bank transfers, bill payments & rewards.',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.phonepe.app',
    brandColor: Color(0xFF5F259F),
    icon: Icons.account_balance_wallet_rounded,
    badgeText: 'Top Pick',
  ),
  AppItem(
    name: 'Amazon',
    category: 'Online Shopping',
    description: 'Shop deals, electronics, fashion & fast delivery.',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=in.amazon.mShop.android.shopping',
    brandColor: Color(0xFFFF9900),
    icon: Icons.shopping_bag_rounded,
    badgeText: 'Popular',
  ),
  AppItem(
    name: 'Flipkart',
    category: 'Online Shopping',
    description: 'Big savings on mobiles, gadgets & daily essentials.',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.flipkart.android',
    brandColor: Color(0xFF2874F0),
    icon: Icons.local_mall_rounded,
    badgeText: 'Trending',
  ),
  AppItem(
    name: 'Netflix',
    category: 'Entertainment',
    description: 'Stream movies, series & originals anytime.',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.netflix.mediaclient',
    brandColor: Color(0xFFE50914),
    icon: Icons.play_circle_fill_rounded,
    badgeText: 'Featured',
  ),
];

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
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F6FC),
      ),
      home: const MizzyMainShell(),
    );
  }
}

class MizzyMainShell extends StatefulWidget {
  const MizzyMainShell({super.key});

  @override
  State<MizzyMainShell> createState() => _MizzyMainShellState();
}

class _MizzyMainShellState extends State<MizzyMainShell> {
  int _selectedTab = 0;
  bool _sdkReady = false;
  bool _launchAdShown = false;

  @override
  void initState() {
    super.initState();
    _initUnityAds();
  }

  void _initUnityAds() {
    UnityAds.init(
      gameId: MizzyAdConfig.gameId,
      testMode: MizzyAdConfig.testMode,
      onComplete: () {
        if (!mounted) return;
        setState(() {
          _sdkReady = true;
        });
        _showLaunchAd();
      },
      onFailed: (error, message) {
        if (!mounted) return;
        setState(() {
          _sdkReady = false;
        });
      },
    );
  }

  void _showLaunchAd() {
    if (_launchAdShown) return;
    _launchAdShown = true;

    UnityAds.load(
      placementId: MizzyAdConfig.interstitialPlacementId,
      onComplete: (placementId) {
        UnityAds.showVideoAd(placementId: placementId);
      },
      onFailed: (placementId, error, message) {
        _launchAdShown = false;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AppsHomeTab(sdkReady: _sdkReady),
      const ReferEarnTab(),
    ];

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: pages[_selectedTab]),
          if (_sdkReady)
            UnityBannerAd(placementId: MizzyAdConfig.bannerPlacementId),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTab = index;
          });
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE0E7FF),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.apps_outlined),
            selectedIcon: Icon(Icons.apps_rounded, color: Color(0xFF4F46E5)),
            label: 'Apps',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_giftcard_outlined),
            selectedIcon:
                Icon(Icons.card_giftcard_rounded, color: Color(0xFF4F46E5)),
            label: 'Refer & Earn',
          ),
        ],
      ),
    );
  }
}

class AppsHomeTab extends StatelessWidget {
  final bool sdkReady;

  const AppsHomeTab({super.key, required this.sdkReady});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF312E81), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Mizzy',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            sdkReady ? Icons.verified : Icons.sync,
                            color: Colors.greenAccent,
                            size: 14,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            sdkReady ? 'Active' : 'Loading',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Featured Apps',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap any app, watch 2 short ads & download directly from Play Store.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.separated(
            itemCount: kMizzyApps.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final app = kMizzyApps[index];
              return _AppCard(
                app: app,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AppUnlockScreen(app: app),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AppCard extends StatelessWidget {
  final AppItem app;
  final VoidCallback onTap;

  const _AppCard({required this.app, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: app.brandColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: app.brandColor.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(app.icon, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          app.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: app.brandColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            app.badgeText,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: app.brandColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app.description,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppUnlockScreen extends StatefulWidget {
  final AppItem app;

  const AppUnlockScreen({super.key, required this.app});

  @override
  State<AppUnlockScreen> createState() => _AppUnlockScreenState();
}

class _AppUnlockScreenState extends State<AppUnlockScreen> {
  bool _ad1Done = false;
  bool _ad2Done = false;
  bool _isLoadingAd = false;

  bool get _isUnlocked => _ad1Done && _ad2Done;

  void _showAdMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _watchAdStep(int step) {
    if (_isLoadingAd) return;
    if (step == 2 && !_ad1Done) return;

    setState(() {
      _isLoadingAd = true;
    });

    final placement = step == 1
        ? MizzyAdConfig.rewardedPlacementId
        : MizzyAdConfig.interstitialPlacementId;

    UnityAds.load(
      placementId: placement,
      onComplete: (loadedPlacementId) {
        UnityAds.showVideoAd(
          placementId: loadedPlacementId,
          onComplete: (completedPlacementId) {
            if (!mounted) return;
            setState(() {
              if (step == 1) _ad1Done = true;
              if (step == 2) _ad2Done = true;
              _isLoadingAd = false;
            });
          },
          onSkipped: (skippedPlacementId) {
            if (!mounted) return;
            setState(() {
              _isLoadingAd = false;
            });
            _showAdMessage('Please watch the full ad to unlock.');
          },
          onFailed: (failedPlacementId, error, message) {
            if (!mounted) return;
            setState(() {
              _isLoadingAd = false;
            });
            _showAdMessage('Ad could not play right now. Try again.');
          },
        );
      },
      onFailed: (failedPlacementId, error, message) {
        if (!mounted) return;
        setState(() {
          _isLoadingAd = false;
        });
        _showAdMessage('No ad available right now. Try again later.');
      },
    );
  }

  Future<void> _openPlayStore() async {
    final uri = Uri.parse(widget.app.playStoreUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return Scaffold(
      appBar: AppBar(
        title: Text(app.name),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: app.brandColor,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: app.brandColor.withValues(alpha: 0.32),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(app.icon, color: Colors.white, size: 42),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    app.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    app.category,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _isUnlocked
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isUnlocked
                          ? 'Unlocked! Ready to download'
                          : 'Watch 2 Ads to Unlock Download',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _isUnlocked
                            ? const Color(0xFF15803D)
                            : const Color(0xFF4338CA),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _AdStepTile(
              title: 'Watch Ad 1',
              subtitle: _ad1Done
                  ? 'Completed'
                  : 'Complete the first sponsor ad',
              completed: _ad1Done,
              enabled: !_ad1Done && !_isLoadingAd,
              onTap: () => _watchAdStep(1),
            ),
            const SizedBox(height: 12),
            _AdStepTile(
              title: 'Watch Ad 2',
              subtitle: _ad2Done
                  ? 'Completed'
                  : _ad1Done
                      ? 'Complete the second sponsor ad'
                      : 'Complete Ad 1 first',
              completed: _ad2Done,
              enabled: _ad1Done && !_ad2Done && !_isLoadingAd,
              onTap: () => _watchAdStep(2),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: _isUnlocked ? _openPlayStore : null,
                style: FilledButton.styleFrom(
                  backgroundColor: app.brandColor,
                  disabledBackgroundColor: const Color(0xFFCBD5E1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: Icon(
                  _isUnlocked
                      ? Icons.download_rounded
                      : Icons.lock_outline_rounded,
                  size: 22,
                ),
                label: Text(
                  _isUnlocked ? 'Download' : 'Download Locked',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdStepTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool completed;
  final bool enabled;
  final VoidCallback onTap;

  const _AdStepTile({
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: completed ? const Color(0xFFF0FDF4) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: completed
              ? const Color(0xFF86EFAC)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: completed
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFEEF2FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              completed
                  ? Icons.check_rounded
                  : Icons.play_arrow_rounded,
              color: completed ? Colors.white : const Color(0xFF4F46E5),
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: completed
                        ? const Color(0xFF15803D)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          if (!completed)
            FilledButton(
              onPressed: enabled ? onTap : null,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Watch'),
            ),
        ],
      ),
    );
  }
}

class ReferEarnTab extends StatefulWidget {
  const ReferEarnTab({super.key});

  @override
  State<ReferEarnTab> createState() => _ReferEarnTabState();
}

class _ReferEarnTabState extends State<ReferEarnTab> {
  final TextEditingController _upiController = TextEditingController();
  final String _referralLink = 'https://realtime6699.github.io/mizzy-app/';
  final int _referralCount = 0;
  final int _rewardPerReferral = 15;
  final int _minReferralsForWithdraw = 10;
  final int _minWithdrawAmount = 150;
  bool _withdrawSubmitted = false;

  int get _walletBalance => _referralCount * _rewardPerReferral;
  bool get _canWithdraw =>
      _referralCount >= _minReferralsForWithdraw &&
      _walletBalance >= _minWithdrawAmount;

  void _copyReferralLink() {
    Clipboard.setData(ClipboardData(text: _referralLink));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Referral link copied! Share it with friends.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submitWithdraw() {
    if (!_canWithdraw) {
      final remaining = _minReferralsForWithdraw - _referralCount;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Refer at least $_minReferralsForWithdraw friends (min ₹$_minWithdrawAmount) to withdraw. $remaining more needed. Accounts take 48–72 hours to update.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final upi = _upiController.text.trim();
    if (upi.isEmpty || !upi.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid UPI ID (e.g. name@upi).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _withdrawSubmitted = true;
    });
  }

  @override
  void dispose() {
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remainingReferrals = (_minReferralsForWithdraw - _referralCount)
        .clamp(0, _minReferralsForWithdraw);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 52, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.card_giftcard_rounded,
                        color: Colors.amberAccent, size: 28),
                    SizedBox(width: 10),
                    Text(
                      'Refer & Earn ₹15',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Earn ₹15 for every friend who downloads Mizzy through your link and installs any 1 featured app.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Note: Referred accounts take 48 to 72 hours to verify and update here.',
                  style: TextStyle(
                    color: Colors.amberAccent.withValues(alpha: 0.95),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _referralLink,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: _copyReferralLink,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.amberAccent,
                        foregroundColor: const Color(0xFF0F172A),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Wallet Balance',
                  value: '₹$_walletBalance',
                  icon: Icons.account_balance_wallet_rounded,
                  color: const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Total Referrals',
                  value: '$_referralCount',
                  icon: Icons.group_rounded,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Withdraw to UPI',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _canWithdraw
                      ? 'Minimum withdrawal is ₹$_minWithdrawAmount. Enter your UPI ID below.'
                      : 'Refer at least $_minReferralsForWithdraw friends (min ₹$_minWithdrawAmount) to unlock UPI entry. $remainingReferrals more needed. Accounts take 48–72 hours to update.',
                  style: TextStyle(
                    fontSize: 13,
                    color: _canWithdraw
                        ? const Color(0xFF64748B)
                        : const Color(0xFFB45309),
                    fontWeight:
                        _canWithdraw ? FontWeight.normal : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _upiController,
                  enabled: _canWithdraw,
                  decoration: InputDecoration(
                    labelText: 'UPI ID',
                    hintText: _canWithdraw
                        ? 'example@okaxis'
                        : 'Locked (10 referrals needed)',
                    prefixIcon: const Icon(Icons.payments_outlined),
                    filled: true,
                    fillColor: _canWithdraw
                        ? const Color(0xFFF8FAFC)
                        : const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _canWithdraw ? _submitWithdraw : null,
                    icon: Icon(
                      _canWithdraw
                          ? Icons.send_rounded
                          : Icons.lock_outline_rounded,
                      size: 18,
                    ),
                    label: Text(
                      _canWithdraw
                          ? 'Withdraw Now (Min ₹$_minWithdrawAmount)'
                          : 'Locked — Refer 10 Friends',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (_withdrawSubmitted) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF86EFAC)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF16A34A),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Withdrawal request submitted successfully!',
                            style: TextStyle(
                              color: Color(0xFF15803D),
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
