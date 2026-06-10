import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_2/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_2/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_2/models/ar_node.dart';
import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vector_math/vector_math_64.dart';

/// AR camera view for Try AR mode. Shows ARView with plane detection and
/// places the selected .glb object (from GET /api/v2/Ar/getAll) at origin
/// when [selectedObjectUrl] is set.
class SocialArCameraView extends StatefulWidget {
  const SocialArCameraView({
    super.key,
    required this.selectedObjectUrl,
    this.onInitFailed,
  });

  /// URL to the .glb 3D model (from API). When null, no object is shown.
  final String? selectedObjectUrl;

  /// Called when the native AR session never becomes ready (e.g. ARCore missing).
  final VoidCallback? onInitFailed;

  @override
  State<SocialArCameraView> createState() => SocialArCameraViewState();
}

class SocialArCameraViewState extends State<SocialArCameraView> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARNode? _currentNode;
  Timer? _initWatchdog;

  static const double _minScale = 0.05;
  static const double _maxScale = 2.5;

  /// Increase the scale of the currently placed AR object (used by UI +/- controls).
  void increaseObjectScale() {
    final node = _currentNode;
    if (node == null) return;
    const factor = 1.25;
    final current = node.scale;
    final newScale = Vector3(
      (current.x * factor).clamp(_minScale, _maxScale),
      (current.y * factor).clamp(_minScale, _maxScale),
      (current.z * factor).clamp(_minScale, _maxScale),
    );
    node.scale = newScale;
    debugPrint('SocialArCameraView: increased object scale to $newScale');
  }

  /// Decrease the scale of the currently placed AR object (used by UI +/- controls).
  void decreaseObjectScale() {
    final node = _currentNode;
    if (node == null) return;
    const factor = 0.8;
    final current = node.scale;
    final newScale = Vector3(
      (current.x * factor).clamp(_minScale, _maxScale),
      (current.y * factor).clamp(_minScale, _maxScale),
      (current.z * factor).clamp(_minScale, _maxScale),
    );
    node.scale = newScale;
    debugPrint('SocialArCameraView: decreased object scale to $newScale');
  }

  void _configureObjectGestures() {
    final manager = _arObjectManager;
    if (manager == null) return;

    // Enable panning (move object around) callbacks
    manager
      ..onNodeTap = (nodes) {
        debugPrint('SocialArCameraView: node tap: $nodes');
      }
      ..onPanStart = (node) {
        debugPrint('SocialArCameraView: pan start on node $node');
      }
      ..onPanChange = (node) {
        // Called continuously while user is panning the object.
      }
      ..onPanEnd = (node, transform) {
        debugPrint('SocialArCameraView: pan end on node $node');
      }
      // Enable rotation callbacks
      ..onRotationStart = (node) {
        debugPrint('SocialArCameraView: rotation start on node $node');
      }
      ..onRotationChange = (node) {
        // Called continuously while user is rotating the object.
      }
      ..onRotationEnd = (node, transform) {
        debugPrint('SocialArCameraView: rotation end on node $node');
      };
  }

  @override
  void initState() {
    super.initState();
    _initWatchdog = Timer(const Duration(seconds: 4), () {
      if (!mounted || _arSessionManager != null) return;
      debugPrint(
        'SocialArCameraView: AR session not ready — notifying parent',
      );
      widget.onInitFailed?.call();
    });
  }

  @override
  void dispose() {
    _initWatchdog?.cancel();
    try {
      _arSessionManager?.dispose();
    } catch (e) {
      debugPrint('SocialArCameraView: Error disposing AR session: $e');
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SocialArCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedObjectUrl != widget.selectedObjectUrl) {
      _updateArObject();
      // If AR manager not ready yet, retry after a frame so onARViewCreated can run first
      if (_arObjectManager == null &&
          widget.selectedObjectUrl != null &&
          widget.selectedObjectUrl!.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateArObject();
        });
      }
    }
  }

  void onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) {
    _arSessionManager = arSessionManager;
    _arObjectManager = arObjectManager;
    _initWatchdog?.cancel();

    _arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: false,
      // Enable taps (for node selection) and gesture handling
      // so user can move and rotate the placed object.
      handleTaps: true,
      handlePans: true,
      handleRotation: true,
    );
    _arObjectManager!.onInitialize();
    _configureObjectGestures();

    _updateArObject();
  }

  /// Resolve relative paths to full URL for web GLB loading.
  String _resolveGlbUrl(String url) {
    if (url.isEmpty) return url;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    final base = AppConstants.baseUrl.endsWith('/')
        ? AppConstants.baseUrl.substring(0, AppConstants.baseUrl.length - 1)
        : AppConstants.baseUrl;
    final path = url.startsWith('/') ? url : '/$url';
    return '$base$path';
  }

  Future<void> _updateArObject() async {
    final objectManager = _arObjectManager;
    if (objectManager == null) return;

    if (_currentNode != null) {
      try {
        objectManager.removeNode(_currentNode!);
      } catch (e) {
        debugPrint('SocialArCameraView: Error removing node: $e');
      }
      _currentNode = null;
    }

    final rawUri = widget.selectedObjectUrl;
    if (rawUri == null || rawUri.isEmpty) return;

    final uri = _resolveGlbUrl(rawUri);
    try {
      final newNode = ARNode(
        type: NodeType.webGLB,
        uri: uri,
        scale: Vector3(0.2, 0.2, 0.2),
        position: Vector3(0.0, 0.0, 0.0),
        rotation: Vector4(1.0, 0.0, 0.0, 0.0),
      );
      final added = await objectManager.addNode(newNode);
      if (added == true && mounted) {
        setState(() => _currentNode = newNode);
        debugPrint('SocialArCameraView: AR object added: $uri');
      } else {
        debugPrint('SocialArCameraView: addNode returned $added for uri: $uri');
      }
    } catch (e, stack) {
      debugPrint('SocialArCameraView: Error adding AR object: $e');
      debugPrint('SocialArCameraView: Stack: $stack');
    }
  }

  /// Takes a snapshot of the AR view and saves it to a temp file. Returns the file path or null on failure.
  /// Used for photo capture in Try AR mode before posting.
  Future<File?> takeSnapshot() async {
    final sessionManager = _arSessionManager;
    if (sessionManager == null) return null;
    try {
      final imageResult = await sessionManager.snapshot();
      final byteData = await _imageResultToByteData(imageResult);
      if (byteData == null) return null;
      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/ar_snapshot_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path);
      await file.writeAsBytes(byteData.buffer.asUint8List());
      return file;
    } catch (e, stack) {
      debugPrint('SocialArCameraView: takeSnapshot error: $e');
      debugPrint('SocialArCameraView: Stack: $stack');
      return null;
    }
  }

  Future<ByteData?> _imageResultToByteData(dynamic imageResult) async {
    if (imageResult is ui.Image) {
      return await imageResult.toByteData(format: ui.ImageByteFormat.png);
    }
    if (imageResult is ImageProvider) {
      final completer = Completer<ByteData?>();
      final imageStream = imageResult.resolve(ImageConfiguration.empty);
      imageStream.addListener(
        ImageStreamListener(
          (ImageInfo info, bool _) async {
            final byteData = await info.image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (!completer.isCompleted) completer.complete(byteData);
          },
          onError: (dynamic e, StackTrace? st) {
            if (!completer.isCompleted) completer.complete(null);
          },
        ),
      );
      return completer.future;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ARView(
      onARViewCreated: onARViewCreated,
      planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
    );
  }
}
