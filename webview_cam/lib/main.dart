import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

const String kInitialUrl = 'https://contoh-aplikasi-web-anda.com';

Future<void> _ensureRuntimePermissions() async {
  final List<Permission> requiredPermissions = <Permission>[
    Permission.camera,
    Permission.microphone,
  ];

  for (final Permission permission in requiredPermissions) {
    final PermissionStatus status = await permission.status;
    if (!status.isGranted) {
      await permission.request();
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _ensureRuntimePermissions();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WebView Kamera',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
      home: const WebviewWithCameraPage(),
    );
  }
}

class WebviewWithCameraPage extends StatefulWidget {
  const WebviewWithCameraPage({super.key});

  @override
  State<WebviewWithCameraPage> createState() => _WebviewWithCameraPageState();
}

class _WebviewWithCameraPageState extends State<WebviewWithCameraPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final PlatformWebViewControllerCreationParams params =
        const PlatformWebViewControllerCreationParams();

    _controller = WebViewController.fromPlatformCreationParams(
      params,
      onPermissionRequest: (WebViewPermissionRequest request) {
        request.grant();
      },
    )
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(kInitialUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WebView Kamera'),
        actions: [
          IconButton(
            tooltip: 'Reload',
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }
}
