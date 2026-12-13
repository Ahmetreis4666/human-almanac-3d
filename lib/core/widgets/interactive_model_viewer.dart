import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:webview_flutter/webview_flutter.dart' as mobile_wv;
import 'package:webview_windows/webview_windows.dart' as win_wv;

import '../constants/app_assets.dart';
import '../data/anatomy_terms.dart';

/// Embedded loopback HTTP asset server to serve HTML, JS and 3D binary assets
/// with full origin parity (eliminating CORS and WebView2 null-origin blocks).
class AnatomyAssetServer {
  static HttpServer? _server;
  static int? _port;
  static Completer<int>? _completer;
  static final Map<String, String> _pages = {};

  static String registerHtmlPage(String pageId, String html) {
    _pages[pageId] = html;
    return 'page_$pageId.html';
  }

  static void setHtmlContent(String html) {
    _pages['default'] = html;
  }

  static Future<int> get port async {
    if (_port != null) return _port!;
    if (_completer != null) return _completer!.future;
    _completer = Completer<int>();

    try {
      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      _port = _server!.port;
      debugPrint('[AnatomyAssetServer] Started on loopback port: $_port');

      _server!.listen((HttpRequest request) async {
        final rawPath = request.uri.path;
        final path = rawPath.startsWith('/') ? rawPath.substring(1) : rawPath;

        request.response.headers.add('Access-Control-Allow-Origin', '*');
        request.response.headers
            .add('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
        request.response.headers.add('Access-Control-Allow-Headers', '*');
        request.response.headers
            .add('Access-Control-Allow-Private-Network', 'true');

        if (request.method == 'OPTIONS') {
          request.response.statusCode = HttpStatus.ok;
          await request.response.close();
          return;
        }

        if (path.isEmpty ||
            path == 'index.html' ||
            (path.startsWith('page_') && path.endsWith('.html'))) {
          String? html;
          if (path.startsWith('page_') && path.endsWith('.html')) {
            final pageId = path.substring(5, path.length - 5);
            html = _pages[pageId];
          }
          html ??= _pages['default'] ??
              '<html><body>No content registered</body></html>';

          final bytes = utf8.encode(html);
          request.response.headers
              .set('Content-Type', 'text/html; charset=utf-8');
          request.response.headers
              .set('Content-Length', bytes.length.toString());
          request.response.add(bytes);
          await request.response.close();
          return;
        }

        try {
          final data = await rootBundle.load(path);
          final bytes =
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

          String mime = 'application/octet-stream';
          if (path.endsWith('.html')) {
            mime = 'text/html; charset=utf-8';
          } else if (path.endsWith('.js')) {
            mime = 'text/javascript; charset=utf-8';
          } else if (path.endsWith('.glb')) {
            mime = 'model/gltf-binary';
          } else if (path.endsWith('.bin')) {
            mime = 'application/octet-stream';
          } else if (path.endsWith('.json')) {
            mime = 'application/json';
          }

          request.response.headers.set('Content-Type', mime);
          request.response.headers
              .set('Content-Length', bytes.length.toString());
          request.response.add(bytes);
          await request.response.close();
        } catch (e) {
          debugPrint('[AnatomyAssetServer 404] $path not found: $e');
          request.response.statusCode = HttpStatus.notFound;
          request.response.write('Asset not found: $path ($e)');
          await request.response.close();
        }
      });

      _completer!.complete(_port!);
      return _port!;
    } catch (e) {
      _completer = null;
      rethrow;
    }
  }
}

/// Data object dispatched whenever an anatomical structure is picked.
class AnatomySelection {
  final String meshName;
  final String nameTr;
  final String nameLatin;
  final String systemNameTr;
  final String systemNameLatin;
  final String systemId;
  final String vesselKind;
  final bool fromLabel;

  const AnatomySelection({
    required this.meshName,
    required this.nameTr,
    required this.nameLatin,
    required this.systemNameTr,
    required this.systemNameLatin,
    required this.systemId,
    this.vesselKind = 'none',
    this.fromLabel = false,
  });

  factory AnatomySelection.fromMap(Map<String, dynamic> map) {
    return AnatomySelection(
      meshName: map['meshName'] as String? ?? '',
      nameTr: map['nameTr'] as String? ?? '',
      nameLatin: map['nameLatin'] as String? ?? '',
      systemNameTr: map['systemNameTr'] as String? ?? '',
      systemNameLatin: map['systemNameLatin'] as String? ?? '',
      systemId: map['systemId'] as String? ?? '',
      vesselKind: map['vesselKind'] as String? ?? 'none',
      fromLabel: map['fromLabel'] as bool? ?? false,
    );
  }
}

/// Live dissection & classroom toolbar state reported back from Three.js.
class DissectionState {
  final int hiddenCount;
  final bool canUndo;
  final bool isolated;
  final bool faded;
  final int pinCount;
  final String vesselFilter;

  const DissectionState({
    this.hiddenCount = 0,
    this.canUndo = false,
    this.isolated = false,
    this.faded = false,
    this.pinCount = 0,
    this.vesselFilter = 'all',
  });

  factory DissectionState.fromMap(Map<String, dynamic> map) {
    return DissectionState(
      hiddenCount: (map['hiddenCount'] as num?)?.toInt() ?? 0,
      canUndo: map['canUndo'] as bool? ?? false,
      isolated: map['isolated'] as bool? ?? false,
      faded: map['faded'] as bool? ?? false,
      pinCount: (map['pinCount'] as num?)?.toInt() ?? 0,
      vesselFilter: map['vesselFilter'] as String? ?? 'all',
    );
  }
}

/// Configuration for an anatomical system layer loaded in the 3D canvas.
class ViewerLayerConfig {
  final String systemId;
  final List<String> modelAssetPaths;
  final bool visible;
  final double opacity;
  final String fit;
  final bool ghost;

  const ViewerLayerConfig({
    required this.systemId,
    required this.modelAssetPaths,
    this.visible = true,
    this.opacity = 1.0,
    this.fit = 'none',
    this.ghost = false,
  });
}

/// Controller to interact with the 3D scene & dissection tools from Flutter.
class InteractiveModelViewerController {
  _InteractiveModelViewerState? _state;

  void _attach(_InteractiveModelViewerState state) => _state = state;
  void _detach() => _state = null;

  Future<void> loadLayerIfNeeded(ViewerLayerConfig layer) async {
    final urls = layer.modelAssetPaths.map((p) => '/$p').toList();
    final cfgJson = jsonEncode({
      'systemId': layer.systemId,
      'visible': layer.visible,
      'opacity': layer.opacity,
      'ghost': layer.ghost,
    });
    final urlsJson = jsonEncode(urls);
    await _state?.runJavaScript(
      'window.loadLayerIfNeeded && window.loadLayerIfNeeded($cfgJson, $urlsJson);',
    );
  }

  Future<void> toggleSystemLayer(String systemId, bool isVisible) async {
    await _state?.runJavaScript(
      'window.toggleSystemLayer && window.toggleSystemLayer("$systemId", $isVisible);',
    );
  }

  Future<void> setSystemOpacity(String systemId, double opacityValue) async {
    final clamped = opacityValue.clamp(0.0, 1.0);
    await _state?.runJavaScript(
      'window.setSystemOpacity && window.setSystemOpacity("$systemId", $clamped);',
    );
  }

  Future<void> switchGender(String gender) async {
    await _state?.runJavaScript(
      'window.switchGender && window.switchGender("$gender");',
    );
  }

  Future<void> focusOnMesh(String meshName, {String? colorMode}) async {
    final escaped = jsonEncode(meshName);
    final modeArg = colorMode != null ? ', ${jsonEncode(colorMode)}' : '';
    await _state?.runJavaScript(
      'window.focusOnMesh && window.focusOnMesh($escaped$modeArg);',
    );
  }

  Future<void> setSelectionColor(String mode) async {
    final escaped = jsonEncode(mode);
    await _state?.runJavaScript(
      'window.setSelectionColor && window.setSelectionColor($escaped);',
    );
  }

  Future<void> resetCamera() async {
    await _state?.runJavaScript('window.resetCamera && window.resetCamera();');
  }

  Future<void> clearSelection() async {
    await _state
        ?.runJavaScript('window.__clearSelection && window.__clearSelection();');
  }

  // ── 3D Dissection & Classroom Controls ───────────────────────────────────
  Future<void> hideSelected() async {
    await _state?.runJavaScript(
        'window.hideSelectedMesh && window.hideSelectedMesh();');
  }

  Future<void> isolateSelected() async {
    await _state?.runJavaScript(
        'window.isolateSelectedMesh && window.isolateSelectedMesh();');
  }

  Future<void> setFadeOthers(bool enabled) async {
    await _state
        ?.runJavaScript('window.setFadeOthers && window.setFadeOthers($enabled);');
  }

  Future<void> undoDissection() async {
    await _state
        ?.runJavaScript('window.undoDissection && window.undoDissection();');
  }

  Future<void> restoreAll() async {
    await _state
        ?.runJavaScript('window.restoreAllMeshes && window.restoreAllMeshes();');
  }

  Future<void> togglePinSelected() async {
    await _state?.runJavaScript(
        'window.togglePinSelected && window.togglePinSelected();');
  }

  Future<void> clearPins() async {
    await _state?.runJavaScript('window.clearPins && window.clearPins();');
  }

  Future<void> setAnatomicalPlane(
    String plane,
    bool visible, {
    bool clip = false,
    double offset = 0.0,
  }) async {
    await _state?.runJavaScript(
      'window.setAnatomicalPlane && window.setAnatomicalPlane("$plane", $visible, $clip, ${offset.toStringAsFixed(3)});',
    );
  }

  Future<void> setVesselFilter(String mode) async {
    await _state?.runJavaScript(
      'window.setVesselFilter && window.setVesselFilter("$mode");',
    );
  }

  Future<void> setAutoLabels(bool enabled) async {
    await _state?.runJavaScript(
      'window.setAutoLabels && window.setAutoLabels($enabled);',
    );
  }

  Future<void> setQuizMode(bool enabled) async {
    await _state?.runJavaScript(
      'window.setQuizMode && window.setQuizMode($enabled);',
    );
  }

  Future<void> focusClinicalCase(
    List<String> meshNames, {
    bool fadeOthers = true,
  }) async {
    final encoded = jsonEncode(meshNames);
    await _state?.runJavaScript(
      'window.focusClinicalCase && window.focusClinicalCase($encoded, $fadeOthers);',
    );
  }
}

/// Interactive 3D Anatomy Model Viewer supporting unified Z-Anatomy PBR
/// rendering, dissection tools, 3D pins, anatomical planes and raycasting.
class InteractiveModelViewer extends StatefulWidget {
  final String? modelPath;
  final List<ViewerLayerConfig>? initialLayers;
  final InteractiveModelViewerController? controller;
  final ValueChanged<AnatomySelection>? onAnatomySelected;
  final ValueChanged<String>? onPartSelected;
  final VoidCallback? onPartDeselected;
  final ValueChanged<DissectionState>? onDissectionChanged;
  final ValueChanged<String>? onLoadingSystemChanged;
  final VoidCallback? onLoaded;
  final ValueChanged<String>? onError;
  final String initialGender;
  final String? initialFocusMesh;

  const InteractiveModelViewer({
    super.key,
    this.modelPath,
    this.initialLayers,
    this.controller,
    this.onAnatomySelected,
    this.onPartSelected,
    this.onPartDeselected,
    this.onDissectionChanged,
    this.onLoadingSystemChanged,
    this.onLoaded,
    this.onError,
    this.initialGender = 'male',
    this.initialFocusMesh,
  });

  @override
  State<InteractiveModelViewer> createState() => _InteractiveModelViewerState();
}

class _InteractiveModelViewerState extends State<InteractiveModelViewer> {
  static int _instanceCounter = 0;
  final String _viewerId =
      'v_${++_instanceCounter}_${DateTime.now().microsecondsSinceEpoch}';

  mobile_wv.WebViewController? _mobileController;
  win_wv.WebviewController? _windowsController;
  StreamSubscription? _winMessageSub;

  bool _building = true;
  String? _buildError;
  bool _appliedInitialFocus = false;

  bool get _isWindows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
    _buildPage();
  }

  @override
  void didUpdateWidget(covariant InteractiveModelViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach();
      widget.controller?._attach(this);
    }
    if (oldWidget.modelPath != widget.modelPath ||
        oldWidget.initialGender != widget.initialGender) {
      _appliedInitialFocus = false;
      _buildPage();
    }
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _winMessageSub?.cancel();
    _windowsController?.dispose();
    super.dispose();
  }

  void _handleIncomingMessage(dynamic raw) {
    try {
      final Map<String, dynamic> data =
          raw is Map<String, dynamic> ? raw : jsonDecode(raw.toString());
      switch (data['type']) {
        case 'part':
          final selection = AnatomySelection.fromMap(data);
          widget.onAnatomySelected?.call(selection);
          widget.onPartSelected?.call(selection.meshName);
        case 'deselect':
          widget.onPartDeselected?.call();
        case 'dissectionState':
          widget.onDissectionChanged?.call(DissectionState.fromMap(data));
        case 'loadingStart':
          final sysId = data['systemId'] as String? ?? '';
          if (sysId.isNotEmpty) {
            widget.onLoadingSystemChanged?.call(AnatomyTerms.systemNameTr(sysId));
          }
        case 'layerLoaded':
          widget.onLoadingSystemChanged?.call('');
          widget.onLoaded?.call();
          if (!_appliedInitialFocus &&
              widget.initialFocusMesh != null &&
              widget.initialFocusMesh!.isNotEmpty) {
            _appliedInitialFocus = true;
            widget.controller?.focusOnMesh(widget.initialFocusMesh!);
          }
        case 'loaded':
        case 'ready':
          widget.onLoaded?.call();
        case 'error':
          debugPrint('❌ [3D Viewer Error] ${data['message']} (url: ${data['url']})');
          widget.onError?.call(data['message'] as String? ?? '');
      }
    } catch (_) {
      // Ignore parse errors
    }
  }

  Future<void> runJavaScript(String script) async {
    if (_building || _buildError != null) return;
    try {
      if (_isWindows) {
        if (_windowsController != null &&
            _windowsController!.value.isInitialized) {
          await _windowsController!.executeScript(script);
        }
      } else {
        await _mobileController?.runJavaScript(script);
      }
    } catch (e) {
      debugPrint('Error running JavaScript in 3D viewer: $e');
    }
  }

  Future<void> _buildPage() async {
    setState(() {
      _building = true;
      _buildError = null;
    });

    try {
      final port = await AnatomyAssetServer.port;
      final termsJson = jsonEncode(AnatomyTerms.meshIndex());

      final layers = <ViewerLayerConfig>[];
      if (widget.initialLayers != null && widget.initialLayers!.isNotEmpty) {
        layers.addAll(widget.initialLayers!);
      } else if (widget.modelPath != null && widget.modelPath!.isNotEmpty) {
        final path = widget.modelPath!;
        layers.add(ViewerLayerConfig(
          systemId: _inferSystemId(path),
          modelAssetPaths: [path],
          visible: true,
          opacity: 1.0,
          ghost: path.contains('integumentary'),
        ));
      }

      // Only eagerly load initially visible layers for fast startup (<2s).
      final layerCalls = StringBuffer();
      for (final layer in layers) {
        if (!layer.visible) continue;
        final urls = layer.modelAssetPaths.map((p) => '/$p').toList();
        if (urls.isNotEmpty) {
          final urlsJson = jsonEncode(urls);
          final cfgJson = jsonEncode({
            'systemId': layer.systemId,
            'visible': layer.visible,
            'opacity': layer.opacity,
            'ghost': layer.ghost,
          });
          layerCalls.writeln('window.__addLayer($cfgJson, $urlsJson);');
        }
      }

      final html = '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no"/>
<style>
  html, body { width: 100%; height: 100%; margin: 0; padding: 0; overflow: hidden; background: #0E1219; }
  #container { width: 100%; height: 100%; position: absolute; left: 0; top: 0; }
  #pins-layer { width: 100%; height: 100%; position: absolute; left: 0; top: 0; pointer-events: none; overflow: hidden; z-index: 5; }
  canvas { display: block; width: 100% !important; height: 100% !important; }
</style>
<script>
window.onerror = function(msg, url, line) {
  var errorText = 'JS Error: ' + msg + ' (' + url + ':' + line + ')';
  try {
    if (window.chrome && window.chrome.webview) {
      window.chrome.webview.postMessage(JSON.stringify({ type: 'error', message: errorText }));
    }
    if (window.FlutterViewer) {
      window.FlutterViewer.postMessage(JSON.stringify({ type: 'error', message: errorText }));
    }
  } catch(e) {}
};
</script>
</head>
<body>
<div id="container"><div id="pins-layer"></div></div>
<script>
window.__VIEWER_CONFIG__ = { gender: '${widget.initialGender}' };
window.__TERMS__ = $termsJson;
</script>
<script src="/${AppAssets.threeJs}"></script>
<script src="/${AppAssets.orbitControls}"></script>
<script src="/${AppAssets.gltfLoader}"></script>
<script src="/${AppAssets.dracoDecoder}"></script>
<script src="/${AppAssets.meshoptDecoder}"></script>
<script src="/${AppAssets.viewerApp}"></script>
<script>
$layerCalls
</script>
</body>
</html>''';

      final pageFilename = AnatomyAssetServer.registerHtmlPage(_viewerId, html);
      final pageUrl =
          'http://127.0.0.1:$port/$pageFilename?t=${DateTime.now().millisecondsSinceEpoch}';

      if (_isWindows) {
        _windowsController ??= win_wv.WebviewController();
        if (!_windowsController!.value.isInitialized) {
          await _windowsController!.initialize();
          await _windowsController!.setBackgroundColor(const Color(0xFF0E1219));
          _winMessageSub = _windowsController!.webMessage.listen((msg) {
            _handleIncomingMessage(msg);
          });
        }
        await _windowsController!.loadUrl(pageUrl);
      } else {
        _mobileController ??= mobile_wv.WebViewController()
          ..setJavaScriptMode(mobile_wv.JavaScriptMode.unrestricted)
          ..setBackgroundColor(const Color(0xFF0E1219))
          ..setNavigationDelegate(
            mobile_wv.NavigationDelegate(
              onWebResourceError: (err) {
                if (err.isForMainFrame == true && mounted) {
                  setState(() {
                    _buildError = 'WebView yükleme hatası (${err.errorCode}): ${err.description}';
                  });
                  widget.onError?.call(err.description);
                }
              },
            ),
          )
          ..addJavaScriptChannel('FlutterViewer', onMessageReceived: (message) {
            _handleIncomingMessage(message.message);
          });
        await _mobileController!.loadRequest(Uri.parse(pageUrl));
      }

      if (!mounted) return;
      setState(() => _building = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _building = false;
        _buildError = e.toString();
      });
      widget.onError?.call(e.toString());
    }
  }

  String _inferSystemId(String path) {
    final p = path.toLowerCase();
    if (p.contains('skeletal') || p.contains('skeleton')) return SystemIds.skeletal;
    if (p.contains('joint')) return SystemIds.joints;
    if (p.contains('muscul')) return SystemIds.muscular;
    if (p.contains('cardio') || p.contains('vascul') || p.contains('heart')) {
      return SystemIds.cardiovascular;
    }
    if (p.contains('lymph')) return SystemIds.lymphatic;
    if (p.contains('nerv') || p.contains('brain')) return SystemIds.nervous;
    if (p.contains('respir') || p.contains('lung')) return SystemIds.respiratory;
    if (p.contains('digest') || p.contains('liver') || p.contains('stomach')) {
      return SystemIds.digestive;
    }
    if (p.contains('urogen') || p.contains('kidney')) return SystemIds.urogenital;
    if (p.contains('integument') || p.contains('skin')) {
      return SystemIds.integumentary;
    }
    return SystemIds.skeletal;
  }

  @override
  Widget build(BuildContext context) {
    if (_buildError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
              const SizedBox(height: 8),
              Text(
                '3D model yüklenemedi: $_buildError',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _buildPage,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }
    if (_building) {
      return Container(
        color: const Color(0xFF0E1219),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFF2BF5A5)),
              SizedBox(height: 14),
              Text(
                '3D Anatomi Sahnesi Hazırlanıyor...',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    if (_isWindows) {
      if (_windowsController != null &&
          _windowsController!.value.isInitialized) {
        return win_wv.Webview(_windowsController!);
      }
      return Container(
        color: const Color(0xFF0E1219),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF2BF5A5)),
        ),
      );
    }

    return mobile_wv.WebViewWidget(controller: _mobileController!);
  }
}
