import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shimmer/shimmer.dart';

Map<String, String> pathToIdCache = {};

Map<String, Uint8List?> thumbnailCache = {};
class CustomGalleryScreen extends StatefulWidget {
  final List<String> preSelected;
  final int maxSelection;

  const CustomGalleryScreen({
    super.key,
    required this.preSelected,
    required this.maxSelection,
  });

  @override
  State<CustomGalleryScreen> createState() => _CustomGalleryScreenState();
}

class _CustomGalleryScreenState extends State<CustomGalleryScreen> {
  List<AssetEntity> images = [];
  List<String> selected = [];

  int _page = 0;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // selected = List.from(widget.preSelected);
    selected = []; // 🔥 ONLY IDs

    _loadImages();

    /// 🔥 LOAD MORE LISTENER
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >
          _scrollController.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }
  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      onlyAll: true,
    );

    final media = await albums.first.getAssetListPaged(
      page: _page + 1,
      size: 50,
    );

    if (media.isEmpty) {
      _hasMore = false;
    } else {
      images.addAll(media);
      _page++;

      _loadThumbnails(media); // 🔥 thumbnail load
    }

    _isLoadingMore = false;

    if (mounted) setState(() {});
  }

  // Future<void> _loadImages() async {
  //   final permission = await PhotoManager.requestPermissionExtend();
  //
  //   if (!permission.isAuth) return;
  //
  //   final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
  //   final recent = albums.first;
  //
  //   final media = await recent.getAssetListPaged(page: 0, size: 100);
  //
  //   setState(() {
  //     images = media;
  //   });
  // }

  // Future<void> _loadImages() async {
  //   final permission = await PhotoManager.requestPermissionExtend();
  //
  //   print("📸 Permission: $permission");
  //
  //   if (permission.isAuth || permission.isLimited) {
  //     final List<AssetPathEntity> albums =
  //     await PhotoManager.getAssetPathList(
  //       type: RequestType.image,
  //       onlyAll: true, // 🔥 VERY IMPORTANT
  //     );
  //
  //     if (albums.isEmpty) {
  //       print("❌ NO ALBUM FOUND");
  //       return;
  //     }
  //
  //     final AssetPathEntity recent = albums.first;
  //
  //     final List<AssetEntity> media =
  //     await recent.getAssetListPaged(
  //       page: 0,
  //       size: 200, // 🔥 more images
  //     );
  //
  //
  //     print("📦 IMAGES LOADED: ${media.length}");
  //
  //     if (pathToIdCache.isEmpty) {
  //       print("⚡ BUILDING CACHE...");
  //
  //       for (var asset in media) {
  //         final file = await asset.file;
  //
  //         if (file != null) {
  //           pathToIdCache[file.path] = asset.id;
  //         }
  //       }
  //
  //       print("✅ CACHE BUILT: ${pathToIdCache.length}");
  //     }
  //     setState(() {
  //       images = media;
  //     });
  //     await _mapPreselected(); // ADD THIS
  //
  //   } else {
  //     print("❌ Permission denied");
  //     PhotoManager.openSetting();
  //   }
  // }
  bool _isPreselectApplied = false;

  Future<void> _loadImages() async {
    final permission = await PhotoManager.requestPermissionExtend();

    print("📸 Permission: $permission");

    if (permission.isAuth || permission.isLimited) {
      // final albums = await PhotoManager.getAssetPathList(
      //   type: RequestType.image,
      //   onlyAll: true,
      // );

      final List<AssetPathEntity> albums =
      await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(
              type: OrderOptionType.createDate,
              asc: false, // 🔥 NEWEST FIRST
            ),
          ],
        ),
      );
      if (albums.isEmpty) {
        print("❌ NO ALBUM FOUND");
        return;
      }

      final media = await albums.first.getAssetListPaged(
        page: 0,
        size: 50,
      );

      print("📦 IMAGES LOADED: ${media.length}");

      /// ✅ STEP 1: UI FIRST (IMPORTANT)
      if (!mounted) return;
      setState(() {
        images = media;
      });

      /// ✅ STEP 2: CACHE BUILD (BACKGROUND)
      _buildCacheIfNeeded(media);
      _loadThumbnails(media); // 🔥 ADD THIS


      /// ✅ STEP 3: FAST PRESELECT
      // _mapPreselected();
      if (!_isPreselectApplied) {
        _mapPreselected();
        _isPreselectApplied = true;
      }
    } else {
      print("❌ Permission denied");
      PhotoManager.openSetting();
    }
  }

  Future<void> _loadThumbnails(List<AssetEntity> media) async {
    for (var asset in media) {
      if (thumbnailCache.containsKey(asset.id)) continue;

      final bytes = await asset.thumbnailDataWithSize(
        const ThumbnailSize(200, 200),
      );

      thumbnailCache[asset.id] = bytes;
    }

    if (!mounted) return;
    setState(() {}); // 🔥 only once
  }

  Future<void> _buildCacheIfNeeded(List<AssetEntity> media) async {
    if (pathToIdCache.isNotEmpty) return;

    print("⚡ BUILDING CACHE...");

    for (var asset in media) {
      final file = await asset.file;

      if (file != null) {
        pathToIdCache[file.path] = asset.id;
      }
    }

    print("✅ CACHE BUILT");
  }
  // void _mapPreselected() {
  //   if (widget.preSelected.isEmpty) return;
  //
  //   List<String> tempSelected = [];
  //
  //   for (var path in widget.preSelected) {
  //     final id = pathToIdCache[path];
  //
  //     if (id != null) {
  //       tempSelected.add(id);
  //     }
  //   }
  //
  //   print("⚡ FAST PRESELECT IDS: $tempSelected");
  //
  //   if (!mounted) return;
  //
  //   setState(() {
  //     selected = tempSelected;
  //   });
  // }

  void _mapPreselected() {
    if (widget.preSelected.isEmpty) return;

    List<String> tempSelected = [];

    for (var path in widget.preSelected) {
      final id = pathToIdCache[path];

      if (id != null) {
        tempSelected.add(id);
      }
    }

    print("⚡ INSTANT PRESELECT IDS: $tempSelected");

    if (!mounted) return;

    setState(() {
      selected = tempSelected;
    });
  }
  void toggleSelection(String path) {
    setState(() {
      if (selected.contains(path)) {
        selected.remove(path);
      } else {
        if (selected.length >= widget.maxSelection) {
          selected.removeAt(0);
        }
        selected.add(path);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Select Photos"),
        backgroundColor: Colors.black,
        actions: [
          TextButton(
            // onPressed: () {
            //   Navigator.pop(context, selected);
            // },
            onPressed: () async {
              List<String> paths = [];

              for (var id in selected) {
                // final asset = images.firstWhere((e) => e.id == id);
                final asset = images.where((e) => e.id == id).isNotEmpty
                    ? images.firstWhere((e) => e.id == id)
                    : null;

                if (asset == null) {
                  print("❌ ASSET NOT FOUND FOR ID: $id");
                  continue;
                }
                final file = await asset.file;

                if (file != null) {
                  paths.add(file.path);
                }
              }

              print("✅ RETURN PATHS: $paths");

              Navigator.pop(context, paths);
            },
            child: Text("Done", style: TextStyle(color: Colors.pink)),
          )
        ],
      ),
      body: GridView.builder(
        controller: _scrollController,
        itemCount: images.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
        ),
        itemBuilder: (_, index) {
          final asset = images[index];

          // return FutureBuilder<File?>(
          //   future: asset.file,
          //   builder: (_, snap) {
          //     if (!snap.hasData) return SizedBox();
          //
          //     final file = snap.data!;
          //     final isSelected = selected.contains(file.path);
          //     final order = selected.indexOf(file.path);
          //
          //     return GestureDetector(
          //       onTap: () => toggleSelection(file.path),
          //       child: Stack(
          //         children: [
          //           Positioned.fill(
          //             child: Image.file(file, fit: BoxFit.cover),
          //           ),
          //
          //           /// 🔥 DARK OVERLAY
          //           if (isSelected)
          //             Container(color: Colors.black.withOpacity(0.4)),
          //
          //           /// 🔥 ORDER NUMBER (IMPORTANT)
          //           if (isSelected)
          //             Positioned(
          //               top: 6,
          //               right: 6,
          //               child: Container(
          //                 padding: EdgeInsets.all(6),
          //                 decoration: BoxDecoration(
          //                   color: Colors.pink,
          //                   shape: BoxShape.circle,
          //                 ),
          //                 child: Text(
          //                   "${order + 1}",
          //                   style: TextStyle(color: Colors.white),
          //                 ),
          //               ),
          //             ),
          //         ],
          //       ),
          //     );
          //   },
          // );
          // return FutureBuilder<Uint8List?>(
          //   future: asset.thumbnailDataWithSize(
          //     const ThumbnailSize(200, 200),
          //   ),
          //   builder: (_, snap) {
          //     if (!snap.hasData) {
          //       return Container(color: Colors.black);
          //     }
          //
          //     final bytes = snap.data!;
          //     final filePath = asset.id; // unique id use
          //
          //     final isSelected = selected.contains(filePath);
          //     final order = selected.indexOf(filePath);
          //
          //     return GestureDetector(
          //       onTap: () => toggleSelection(filePath),
          //       child: Stack(
          //         children: [
          //           Positioned.fill(
          //             child: Image.memory(
          //               bytes,
          //               fit: BoxFit.cover,
          //             ),
          //           ),
          //
          //           /// DARK OVERLAY
          //           if (isSelected)
          //             Container(color: Colors.black.withOpacity(0.4)),
          //
          //           /// ORDER NUMBER
          //           if (isSelected)
          //             Positioned(
          //               top: 6,
          //               right: 6,
          //               child: Container(
          //                 padding: EdgeInsets.all(6),
          //                 decoration: BoxDecoration(
          //                   color: Colors.pink,
          //                   shape: BoxShape.circle,
          //                 ),
          //                 child: Text(
          //                   "${order + 1}",
          //                   style: TextStyle(color: Colors.white),
          //                 ),
          //               ),
          //             ),
          //         ],
          //       ),
          //     );
          //   },
          // );
          final bytes = thumbnailCache[asset.id];

          // if (bytes == null) {
          //   return Container(color: Colors.black);
          // }
          if (bytes == null) {
            return Shimmer.fromColors(
              baseColor: Colors.grey[900]!,
              highlightColor: Colors.grey[800]!,
              child: Container(
                color: Colors.grey[900],
              ),
            );
          }
          final isSelected = selected.contains(asset.id);
          final order = selected.indexOf(asset.id);

          return GestureDetector(
            onTap: () => toggleSelection(asset.id),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                  ),
                ),

                /// DARK OVERLAY
                if (isSelected)
                  Container(color: Colors.black.withOpacity(0.4)),

                /// ORDER NUMBER
                if (isSelected)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.pink,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "${order + 1}",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}