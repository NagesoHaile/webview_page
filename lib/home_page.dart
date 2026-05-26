// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart'
    hide LocalStorage;

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, this.title});

  final String? title;

  static const String initialUrl = "https://better-auth.com/";

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  InAppWebViewController? _webViewController;
  bool _isLoading = true;
  bool _hasError = false;
  double _progress = 0.0;
  bool _canGoBack = false;
  bool _canGoForward = false;
  String _currentTitle = "Better Auth";
  String _currentSubtitle = "better-auth.com";

  // Check and update state for back/forward navigation
  Future<void> _syncNavigationState() async {
    final controller = _webViewController;
    if (controller == null) return;

    try {
      final canGoBack = await controller.canGoBack();
      final canGoForward = await controller.canGoForward();
      final title = await controller.getTitle();
      final url = await controller.getUrl();

      if (!mounted) return;

      setState(() {
        _canGoBack = canGoBack;
        _canGoForward = canGoForward;
        if (title != null && title.isNotEmpty) {
          _currentTitle = title;
        }
        if (url != null) {
          _currentSubtitle = url.host;
        }
      });
    } on PlatformException {
      // WebView might be in an uninitialized or disposed state
    }
  }

  Future<void> _handleBack() async {
    final controller = _webViewController;
    if (controller != null && _canGoBack) {
      await controller.goBack();
      await _syncNavigationState();
    }
  }

  Future<void> _handleForward() async {
    final controller = _webViewController;
    if (controller != null && _canGoForward) {
      await controller.goForward();
      await _syncNavigationState();
    }
  }

  Future<void> _handleRefresh() async {
    final controller = _webViewController;
    if (controller != null) {
      setState(() {
        _isLoading = true;
        _hasError = false;
        _progress = 0.0;
      });
      await controller.reload();
    }
  }

  @override
  void dispose() {
    _webViewController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          toolbarHeight: 56,
          centerTitle: false,
          titleSpacing: _canGoBack ? 0 : 20,
          leading: _canGoBack
              ? IconButton(
                  onPressed: _handleBack,
                  tooltip: 'Back',
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: theme.colorScheme.onSurface,
                    size: 20,
                  ),
                )
              : null,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.title ?? _currentTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _currentSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 11,
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
          actions: [
            // Forward button (only active when you can go forward)
            IconButton(
              onPressed: _canGoForward ? _handleForward : null,
              tooltip: 'Forward',
              icon: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 20,
                color: _canGoForward
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurface.withOpacity(0.25),
              ),
            ),
            // Refresh / Reload Button
            IconButton(
              onPressed: _handleRefresh,
              tooltip: 'Refresh',
              icon: Icon(
                Icons.refresh_rounded,
                size: 22,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: _isLoading && !_hasError
                ? SizedBox(
                    height: 2,
                    child: LinearProgressIndicator(
                      value: _progress > 0 ? _progress : null,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  )
                : Container(
                    height: 1,
                    color: theme.dividerColor.withOpacity(0.08),
                  ),
          ),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              if (!_hasError)
                InAppWebView(
                  initialUrlRequest: URLRequest(
                    url: WebUri(MyHomePage.initialUrl),
                  ),
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    javaScriptCanOpenWindowsAutomatically: true,
                    useShouldOverrideUrlLoading: true,
                    transparentBackground: true,
                    supportZoom: true,
                    mediaPlaybackRequiresUserGesture: false,
                    allowsInlineMediaPlayback: true,
                    allowsBackForwardNavigationGestures: true,
                    useOnLoadResource: true,
                    allowUniversalAccessFromFileURLs: true,
                    allowFileAccessFromFileURLs: true,
                    useOnDownloadStart: true,
                    allowContentAccess: true,
                    allowsLinkPreview: true,
                    domStorageEnabled: true,
                    databaseEnabled: true,
                    userAgent:
                        "Mozilla/5.0 (Linux; Android 13; SM-S901B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Mobile Safari/537.36",
                    preferredContentMode: UserPreferredContentMode.MOBILE,
                  ),
                  onWebViewCreated: (controller) {
                    _webViewController = controller;
                    _syncNavigationState();
                  },
                  onLoadStart: (controller, url) {
                    setState(() {
                      _isLoading = true;
                      _hasError = false;
                    });
                    _syncNavigationState();
                  },
                  onLoadStop: (controller, url) {
                    setState(() {
                      _isLoading = false;
                    });
                    _syncNavigationState();
                  },
                  onProgressChanged: (controller, progress) {
                    setState(() {
                      _progress = progress / 100;
                    });
                  },
                  onReceivedError: (controller, request, error) {
                    if (request.isForMainFrame ?? true) {
                      setState(() {
                        _hasError = true;
                        _isLoading = false;
                      });
                    }
                  },
                  onUpdateVisitedHistory: (controller, url, isReload) {
                    _syncNavigationState();
                  },
                ),

              // Premium Loading Indicator
              if (_isLoading && !_hasError) const PremiumLoader(),

              // Premium Error Screen
              if (_hasError) ErrorScreen(onRetry: _handleRefresh),
            ],
          ),
        ),
      ),
    );
  }
}

// Sleek, fully animated dot bouncing loader
class PremiumLoader extends StatefulWidget {
  const PremiumLoader({super.key});

  @override
  State<PremiumLoader> createState() => _PremiumLoaderState();
}

class _PremiumLoaderState extends State<PremiumLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final delay = index * 0.2;
                    final value = math.sin(
                      (_controller.value * 2 * math.pi) - (delay * math.pi),
                    );
                    final bounce = (value + 1) / 2; // Normalize to [0, 1]
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.secondary,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      transform: Matrix4.translationValues(0, -bounce * 10, 0),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 20),
            Text(
              'Connecting safely...',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Gorgeous, premium error screen
class ErrorScreen extends StatelessWidget {
  final VoidCallback onRetry;

  const ErrorScreen({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.scaffoldBackgroundColor,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.error.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.wifi_off_rounded,
              size: 64,
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Connection Failed',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'We couldn\'t load the platform. Please check your internet connection or try again.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 36),
          ElevatedButton.icon(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
            icon: const Icon(Icons.replay_rounded, size: 20),
            label: const Text(
              'Try Again',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
