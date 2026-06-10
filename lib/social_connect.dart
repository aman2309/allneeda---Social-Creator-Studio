import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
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
  static const String _connectionsApi = ApiEndpoints.crossPostingConnections;

  final Dio _dio = Dio();

  /// ===============================================
  /// PLATFORM LIST
  /// ===============================================

  final List<CrossPostPlatform> _platforms = [
    CrossPostPlatform(
      id: 'facebook',
      name: 'Facebook',
      subtitle: 'Facebook has been connected',
      icon: 'assets/images/share/facebook.png',
    ),
    CrossPostPlatform(
      id: 'instagram',
      name: 'Instagram',
      subtitle: 'Connect Instagram for cross posting',
      icon: 'assets/images/share/instagram.png',
    ),
    CrossPostPlatform(
      id: 'tiktok',
      name: 'TikTok',
      subtitle: 'Connect TikTok for cross posting',
      icon: 'assets/images/share/tiktok.png',
    ),
    CrossPostPlatform(
      id: 'x',
      name: 'X',
      subtitle: 'Connect X for cross posting',
      icon: 'assets/images/share/x.png',
    ),
    CrossPostPlatform(
      id: 'youtube',
      name: 'YouTube',
      subtitle: 'Connect YouTube for cross posting',
      icon: 'assets/images/share/y.png',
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


      final response = await _dio.get(
        "$_connectionsApi/$mongoId",
      );

      final connections =
          ApiEndpoints.parseCrossPostingConnections(response.data);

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

          existing.meta = {
            "userId": userId,
            "connectionId": connectionId,
          };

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

  Future<void> _connectPlatform(
      CrossPostPlatform item,
      ) async {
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

  Future<void> connectX(
      CrossPostPlatform item,
      ) async {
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      item.isConnecting = false;
      setState(() {});
    }
  }

  /// ===============================================
  /// MARK CONNECTED
  /// ===============================================

  void _markConnected(
      CrossPostPlatform item,
      ) {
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

      await _dio.delete(
        ApiEndpoints.crossPostingConnectionById(connectionId),
      );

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

  /// Connect / Deactivated pill — tap to enable (same as switch on).
  Widget _buildPlatformActionPill({
    required CrossPostPlatform item,
    required List<Color> onGradient,
    required List<Color> offGradient,
    required String onLabel,
    required String offLabel,
  }) {
    final isOn = _isPlatformSwitchOn(item);
    final canEnable = !isOn && !item.isConnecting;

    final pill = Container(
      height: 36.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100.r),
        gradient: LinearGradient(
          colors: isOn ? onGradient : offGradient,
        ),
      ),
      child: Center(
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
                isOn ? onLabel : offLabel,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );

    if (!canEnable) return pill;

    return GestureDetector(
      onTap: () => _onPlatformSwitchChanged(item, true),
      child: pill,
    );
  }

  /// ===============================================
  /// UI
  /// ===============================================

  @override
  Widget build(BuildContext context) {
    final connectedPlatforms =
    _platforms.where((e) => e.isConnected).toList();

    final unConnectedPlatforms =
    _platforms.where((e) => !e.isConnected).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              SizedBox(height: 10.h),

              /// HEADER
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF2A2A2A),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  SizedBox(width: 14.w),

                  Text(
                    "Connect",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.3,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 30.h),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      /// CONNECTED
                      if (connectedPlatforms.isNotEmpty) ...[
                        // Text(
                        //   "Connected Platforms",
                        //   style: TextStyle(
                        //     color: Colors.white,
                        //     fontSize: 18.sp,
                        //     fontWeight: FontWeight.w600,
                        //   ),
                        // ),
                        Text(
                          "Connected Platforms",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 20.h),

                        ...connectedPlatforms.map(
                              (e) => _buildConnectedTile(e),
                        ),

                        SizedBox(height: 8.h),
                      ],

                      /// POPULAR
                      Text(
                        "Popular Platforms",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 20.h),

                      ...unConnectedPlatforms.map(
                            (e) => _buildConnectTile(e),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ===============================================
  /// CONNECTED TILE
  /// ===============================================

  // Widget _buildConnectedTile(
  //     CrossPostPlatform item,
  //     ) {
  //   return Padding(
  //     padding: EdgeInsets.only(bottom: 24.h),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _buildIcon(item.icon),
  //
  //         SizedBox(width: 16.w),
  //
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment:
  //             CrossAxisAlignment.start,
  //             children: [
  //               Row(
  //                 children: [
  //                   Expanded(
  //                     child: Text(
  //                       item.name,
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontSize: 20.sp,
  //                         fontWeight: FontWeight.w700,
  //                       ),
  //                     ),
  //                   ),
  //
  //                   Switch(
  //                     value: item.isSelected,
  //                     onChanged: (v) {
  //                       _toggleSelection(item, v);
  //                     },
  //                     activeColor: Colors.white,
  //                     activeTrackColor:
  //                     const Color(0xFF2BE66B),
  //                   ),
  //                 ],
  //               ),
  //
  //               SizedBox(height: 2.h),
  //
  //               Text(
  //                 item.subtitle,
  //                 style: TextStyle(
  //                   color: Colors.white70,
  //                   fontSize: 14.sp,
  //                 ),
  //               ),
  //
  //               SizedBox(height: 14.h),
  //
  //               Container(
  //                 height: 42.h,
  //                 decoration: BoxDecoration(
  //                   borderRadius:
  //                   BorderRadius.circular(100.r),
  //                   color: item.isSelected
  //                       ? const Color(0xFF0FA958)
  //                       : const Color(0xFF0C6D38),
  //                 ),
  //                 child: Center(
  //                   child: Text(
  //                     item.isSelected
  //                         ? "Connected"
  //                         : "Deactivated",
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 15.sp,
  //                       fontWeight: FontWeight.w600,
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  //
  // /// ===============================================
  // /// CONNECT TILE
  // /// ===============================================
  //
  // Widget _buildConnectTile(
  //     CrossPostPlatform item,
  //     ) {
  //   return Padding(
  //     padding: EdgeInsets.only(bottom: 24.h),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _buildIcon(item.icon),
  //
  //         SizedBox(width: 16.w),
  //
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment:
  //             CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 item.name,
  //                 style: TextStyle(
  //                   color: Colors.white,
  //                   fontSize: 20.sp,
  //                   fontWeight: FontWeight.w700,
  //                 ),
  //               ),
  //
  //               SizedBox(height: 4.h),
  //
  //               Text(
  //                 item.subtitle,
  //                 style: TextStyle(
  //                   color: Colors.white70,
  //                   fontSize: 14.sp,
  //                 ),
  //               ),
  //
  //               SizedBox(height: 14.h),
  //
  //               GestureDetector(
  //                 onTap: item.isConnecting
  //                     ? null
  //                     : () => _connectPlatform(item),
  //                 child: Container(
  //                   height: 32.h,
  //                   decoration: BoxDecoration(
  //                     borderRadius:
  //                     BorderRadius.circular(100.r),
  //                     color: const Color(0xFFE21B2F),
  //                   ),
  //                   child: Center(
  //                     child: item.isConnecting
  //                         ? SizedBox(
  //                       width: 18.w,
  //                       height: 18.w,
  //                       child:
  //                       const CircularProgressIndicator(
  //                         color: Colors.white,
  //                         strokeWidth: 2,
  //                       ),
  //                     )
  //                         : Text(
  //                       "Connect",
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontSize: 15.sp,
  //                         fontWeight:
  //                         FontWeight.w600,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  //
  // /// ===============================================
  // /// ICON
  // /// ===============================================
  //
  // Widget _buildIcon(String path) {
  //   return Container(
  //     width: 74.w,
  //     height: 74.w,
  //     decoration: const BoxDecoration(
  //       shape: BoxShape.circle,
  //     ),
  //     child: ClipRRect(
  //       borderRadius: BorderRadius.circular(100.r),
  //       child: Image.asset(
  //         path,
  //         fit: BoxFit.cover,
  //       ),
  //     ),
  //   );
  // }

  /// ===============================================
  /// CONNECTED TILE
  /// ===============================================

  Widget _buildConnectedTile(
      CrossPostPlatform item,
      ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(item.icon),

          SizedBox(width: 14.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),

                    Transform.scale(
                      scale: 0.82,
                      child: Switch(
                        value: _isPlatformSwitchOn(item),
                        onChanged: item.isConnecting
                            ? null
                            : (v) => _onPlatformSwitchChanged(item, v),
                        activeColor: Colors.white,
                        activeTrackColor:
                        const Color(0xFF24E26A),
                        inactiveTrackColor:
                        Colors.white24,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 2.h),

                Text(
                  _isPlatformSwitchOn(item)
                      ? '${item.name} connected successfully'
                      : 'Connect ${item.name} for cross posting',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),

                SizedBox(height: 12.h),

                _buildPlatformActionPill(
                  item: item,
                  onGradient: const [
                    Color(0xFF17C964),
                    Color(0xFF12B857),
                  ],
                  offGradient: const [
                    Color(0xFF0F8A45),
                    Color(0xFF0A6B35),
                  ],
                  onLabel: 'Connected',
                  offLabel: 'Deactivated',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ===============================================
  /// CONNECT TILE
  /// ===============================================

  Widget _buildConnectTile(
      CrossPostPlatform item,
      ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(item.icon),

          SizedBox(width: 14.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: 0.82,
                      child: Switch(
                        value: _isPlatformSwitchOn(item),
                        onChanged: item.isConnecting
                            ? null
                            : (v) => _onPlatformSwitchChanged(item, v),
                        activeColor: Colors.white,
                        activeTrackColor: const Color(0xFF24E26A),
                        inactiveTrackColor: Colors.white24,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 4.h),

                Text(
                  'Connect ${item.name} for cross posting',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),

                SizedBox(height: 12.h),

                _buildPlatformActionPill(
                  item: item,
                  onGradient: const [
                    Color(0xFF17C964),
                    Color(0xFF12B857),
                  ],
                  offGradient: const [
                    Color(0xFFFF1F44),
                    Color(0xFFE31335),
                  ],
                  onLabel: 'Connected',
                  offLabel: 'Connect',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ===============================================
  /// ICON
  /// ===============================================

  Widget _buildIcon(String path) {
    return Container(
      width: 62.w,
      height: 62.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100.r),
        child: Image.asset(
          path,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}