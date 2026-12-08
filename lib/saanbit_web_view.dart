import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

const _siteUri = 'https://app.saanbit.com/';

class SaanbitWebView extends StatefulWidget {
  const SaanbitWebView({super.key});

  @override
  State<SaanbitWebView> createState() => _SaanbitWebViewState();
}

class _SaanbitWebViewState extends State<SaanbitWebView> {
  late final WebViewController _controller;
  int _loadingProgress = 0;
  bool _hasError = false;
  bool _canGoBack = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _loadingProgress = progress);
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loadingProgress = 0;
                _hasError = false;
              });
            }
          },
          onPageFinished: (_) async {
            if (mounted) setState(() => _loadingProgress = 100);
            final canGoBack = await _controller.canGoBack();
            if (mounted) setState(() => _canGoBack = canGoBack);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() => _hasError = true);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(_siteUri));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _controller.goBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saanbit'),
          actions: [
            IconButton(
              tooltip: 'Reload page',
              onPressed: _controller.reload,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: Stack(
          children: [
            if (_hasError)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 40),
                    const SizedBox(height: 12),
                    const Text('Unable to load Saanbit'),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () {
                        setState(() {
                          _hasError = false;
                          _loadingProgress = 0;
                        });
                        _controller.reload();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else
              WebViewWidget(controller: _controller),
            if (!_hasError && _loadingProgress < 100)
              Align(
                alignment: Alignment.topCenter,
                child: LinearProgressIndicator(
                  value: _loadingProgress == 0 ? null : _loadingProgress / 100,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
