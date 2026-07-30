import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_tiktok_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_twitter_service.dart';
import 'package:mr_amani_customer_app/core/services/cross_posting_youtube_service.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';

/// ===============================================
/// MODEL
/// ===============================================

class CrossPostPlatform {
  final String id;
  final String name;
  final String subtitle;
  final String icon;

  bool isSelected;
  bool isConnected;
  bool isConnecting;

  Map<String, dynamic>? meta;

  CrossPostPlatform({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    this.isSelected = false,
    this.isConnected = false,
    this.isConnecting = false,
    this.meta,
  });

  CrossPostPlatform copy() {
    return CrossPostPlatform(
      id: id,
      name: name,
      subtitle: subtitle,
      icon: icon,
      isSelected: isSelected,
      isConnected: isConnected,
      isConnecting: isConnecting,
      meta: meta,
    );
  }
}

/// ===============================================
/// PAGE
/// ===============================================

class SocialConnectPage extends StatefulWidget {
  const SocialConnectPage({super.key});

  @override
  State<SocialConnectPage> createState() => _SocialConnectPageState();
}

class _SocialConnectPageState extends State<SocialConnectPage> {
  static String get _connectionsApi => ApiEndpoints.crossPostingConnections;

  final Dio _dio = Dio();

  /// ===============================================
  /// PLATFORM LIST
  /// ===============================================

  final List<CrossPostPlatform> _platforms = [
    CrossPostPlatform(
      id: 'facebook',
      name: 'Facebook',
      subtitle: 'Facebook has been connected',
      icon: 'assets/images/share/facebook.webp',
    ),
    CrossPostPlatform(
      id: 'instagram',
      name: 'Instagram',
      subtitle: 'Connect for cross-posting.',
      icon: 'assets/images/share/instagram.webp',
    ),
    CrossPostPlatform(
      id: 'tiktok',
      name: 'Tiktok',
      subtitle: 'Connect for cross-posting.',
      icon: 'assets/images/share/tiktok.webp',
    ),
    CrossPostPlatform(
      id: 'x',
      name: 'X',
      subtitle: 'Connect for cross-posting.',
      icon: 'assets/images/share/x.webp',
    ),
    CrossPostPlatform(
      id: 'snapchat',
      name: 'Snapchat',
      subtitle: 'Connect for cross-posting.',
      icon: 'assets/images/share/snapchat.webp',
    ),
    CrossPostPlatform(
      id: 'telegram',
      name: 'Telegram',
      subtitle: 'Connect for cross-posting.',
      icon: 'assets/images/share/telegram.webp',
    ),
    CrossPostPlatform(
      id: 'youtube',
      name: 'YouTube',
      subtitle: 'Connect for cross-posting.',
      icon: 'assets/images/share/y.webp',
    ),
  ];

  List<String> selectedPlatformIds = [];

  @override
  void initState() {
    super.initState();

    loadConnectedPlatforms();
  }

  /// ===============================================
  /// LOAD CONNECTED PLATFORMS
  /// ===============================================

  Future<void> loadConnectedPlatforms() async {
    try {
      /// YOUR USER ID
      final mongoId = await TokenStorage.getMongoUserId();

      final response = await _dio.get("$_connectionsApi/$mongoId");

      final connections = ApiEndpoints.parseCrossPostingConnections(
        response.data,
      );

      if (connections == null) return;

      selectedPlatformIds.clear();

      for (final item in connections) {
        final platform = ApiEndpoints.normalizeCrossPostingPlatformId(
          item["platform"]?.toString(),
        );

        final connectionId = item["_id"]?.toString();

        final userId = item["userId"]?.toString();

        if (platform == null) continue;

        try {
          final existing = _platforms.firstWhere(
            (e) => e.id.toLowerCase().trim() == platform,
          );

          existing.isConnected = true;
          existing.isSelected = true;

          existing.meta = {"userId": userId, "connectionId": connectionId};

          if (!selectedPlatformIds.contains(existing.id)) {
            selectedPlatformIds.add(existing.id);
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("LOAD CONNECTED ERROR => $e");
    }
  }

  /// ===============================================
  /// CONNECT PLATFORM
  /// ===============================================

  Future<void> _connectPlatform(CrossPostPlatform item) async {
    switch (item.id) {
      case 'x':
        await connectX(item);
        break;

      case 'youtube':
        await connectYouTube(item);
        break;

      case 'tiktok':
        await connectTikTok(item);
        break;

      default:
        _markConnected(item);
        break;
    }
  }

  /// ===============================================
  /// X CONNECT
  /// ===============================================

  Future<void> connectX(CrossPostPlatform item) async {
    try {
      item.isConnecting = true;
      setState(() {});

      final mongoId = await TokenStorage.getMongoUserId();
      if (mongoId == null || mongoId.isEmpty) {
        throw Exception('User id not found');
      }

      final twitterService = CrossPostingTwitterService(dio: _dio);
      final callbackUri = await twitterService.authenticate();
      await twitterService.completeFromCallback(
        callbackUri: callbackUri,
        mongoUserId: mongoId,
      );

      await loadConnectedPlatforms();

      if (!item.isConnected) {
        throw Exception('X connection was not saved');
      }

      if (!selectedPlatformIds.contains(item.id)) {
        selectedPlatformIds.add(item.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('X connected successfully')),
        );
      }
    } catch (e) {
      debugPrint('X CONNECT ERROR => $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      item.isConnecting = false;
      setState(() {});
    }
  }

  /// ===============================================
  /// YOUTUBE CONNECT
  /// ===============================================

  Future<void> connectYouTube(CrossPostPlatform item) async {
    try {
      item.isConnecting = true;
      setState(() {});

      final mongoId = await TokenStorage.getMongoUserId();
      if (mongoId == null || mongoId.isEmpty) {
        throw Exception('User id not found');
      }

      final youtubeService = CrossPostingYoutubeService(dio: _dio);
      final callbackUri = await youtubeService.authenticate();
      await youtubeService.completeFromCallback(
        callbackUri: callbackUri,
        mongoUserId: mongoId,
      );

      await loadConnectedPlatforms();

      if (!item.isConnected) {
        throw Exception('YouTube connection was not saved');
      }

      if (!selectedPlatformIds.contains(item.id)) {
        selectedPlatformIds.add(item.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('YouTube connected successfully')),
        );
      }
    } catch (e) {
      debugPrint('YOUTUBE CONNECT ERROR => $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      item.isConnecting = false;
      setState(() {});
    }
  }

  /// ===============================================
  /// TIKTOK CONNECT
  /// ===============================================

  Future<void> connectTikTok(CrossPostPlatform item) async {
    try {
      item.isConnecting = true;
      setState(() {});

      final mongoId = await TokenStorage.getMongoUserId();
      if (mongoId == null || mongoId.isEmpty) {
        throw Exception('User id not found');
      }

      final tiktokService = CrossPostingTiktokService(dio: _dio);
      final callbackUri = await tiktokService.authenticate();
      await tiktokService.completeFromCallback(
        callbackUri: callbackUri,
        mongoUserId: mongoId,
      );

      await loadConnectedPlatforms();

      if (!item.isConnected) {
        throw Exception('TikTok connection was not saved');
      }

      if (!selectedPlatformIds.contains(item.id)) {
        selectedPlatformIds.add(item.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('TikTok connected successfully')),
        );
      }
    } catch (e) {
      debugPrint('TIKTOK CONNECT ERROR => $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      item.isConnecting = false;
      setState(() {});
    }
  }

  /// ===============================================
  /// MARK CONNECTED
  /// ===============================================

  void _markConnected(CrossPostPlatform item) {
    item.isConnected = true;
    item.isSelected = true;

    if (!selectedPlatformIds.contains(item.id)) {
      selectedPlatformIds.add(item.id);
    }

    setState(() {});
  }

  /// Switch off: DELETE connection. Switch on: OAuth connect (same as social post).
  Future<void> _onPlatformSwitchChanged(
    CrossPostPlatform item,
    bool value,
  ) async {
    if (item.isConnecting) return;

    if (value) {
      await _connectPlatform(item);
      return;
    }

    await _disconnectPlatform(item);
  }

  Future<void> _disconnectPlatform(CrossPostPlatform item) async {
    final connectionId = item.meta?['connectionId']?.toString();
    if (connectionId == null || connectionId.isEmpty) {
      item.isConnected = false;
      item.isSelected = false;
      item.meta = null;
      selectedPlatformIds.remove(item.id);
      if (mounted) setState(() {});
      return;
    }

    try {
      item.isConnecting = true;
      setState(() {});

      await _dio.delete(ApiEndpoints.crossPostingConnectionById(connectionId));

      item.isConnected = false;
      item.isSelected = false;
      item.meta = null;
      selectedPlatformIds.remove(item.id);
    } catch (e) {
      debugPrint('DISCONNECT ERROR => $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to disconnect ${item.name}')),
        );
      }
    } finally {
      item.isConnecting = false;
      if (mounted) setState(() {});
    }
  }

  bool _isPlatformSwitchOn(CrossPostPlatform item) =>
      item.isConnected && item.isSelected;

  @override
  Widget build(BuildContext context) {
    final connectedPlatforms = _platforms.where((e) => e.isConnected).toList();
    final otherPlatforms = _platforms.where((e) => !e.isConnected).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Connect",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),
            _buildBanner(),
            SizedBox(height: 30.h),
            if (connectedPlatforms.isNotEmpty) ...[
              Text(
                "Connected platforms",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 16.h),
              ...connectedPlatforms.map((e) => _buildConnectedCard(e)),
              SizedBox(height: 30.h),
            ],
            Text(
              "Other platforms",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16.h),
            ...otherPlatforms.map((e) => _buildOtherPlatformTile(e)),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      height: 180.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16.r),
        image: const DecorationImage(
          image: AssetImage('assets/images/privacy_policy_background.webp'),
          fit: BoxFit.cover,
          opacity: 0.3,
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 180.w,
                  child: Text(
                    "Connect your social accounts",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                SizedBox(
                  width: 180.w,
                  child: Text(
                    "Easily share your content everywhere with cross posting.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.sp,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 10.w,
            top: 20.h,
            bottom: 20.h,
            child: Image.asset(
              'assets/icons/social/ic_connect.webp',
              width: 120.w,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedCard(CrossPostPlatform item) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          _buildIcon(item.icon, size: 40.w),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "Connected",
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white54),
        ],
      ),
    );
  }

  Widget _buildOtherPlatformTile(CrossPostPlatform item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Row(
        children: [
          _buildIcon(item.icon, size: 48.w),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _connectPlatform(item),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFF2D73),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: item.isConnecting
                  ? SizedBox(
                      width: 16.w,
                      height: 16.w,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      "Connect",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcon(String path, {required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.asset(path, fit: BoxFit.cover),
      ),
    );
  }
}
