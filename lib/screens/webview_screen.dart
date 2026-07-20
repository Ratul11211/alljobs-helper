import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebViewScreen({super.key, required this.url, required this.title});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String _currentUrl = '';
  double _loadingProgress = 0;

  // JavaScript to hide unwanted navbar elements
  static const String _navbarHideJs = '''
    (function() {
      function hideElements() {
        // Hide Become Premium button
        document.querySelectorAll('a, button').forEach(function(el) {
          var text = el.textContent.trim().toLowerCase();
          var href = el.getAttribute('href') || '';
          if (text.includes('become premium') || 
              href.includes('become-premium') ||
              href.includes('premium') ||
              text.includes('contact us') ||
              href.includes('contact-us') ||
              href.includes('contact') ||
              text.includes('sign in') ||
              text.includes('sign up') ||
              text.includes('signin') ||
              href.includes('sign-in') ||
              href.includes('login') && text.includes('sign')) {
            el.style.display = 'none';
            el.style.visibility = 'hidden';
          }
        });
        
        // Auto-click "No" on premium popup if present
        document.querySelectorAll('button, input[type="radio"]').forEach(function(el) {
          var text = el.textContent.trim().toLowerCase();
          var val = el.value ? el.value.toLowerCase() : '';
          if ((text === 'no' || val === 'no' || text === 'না') && 
              el.closest('[class*="modal"], [class*="popup"], [class*="dialog"]')) {
            el.click();
          }
        });
      }
      
      hideElements();
      // Run again after dynamic content loads
      setTimeout(hideElements, 1000);
      setTimeout(hideElements, 2000);
      
      // Watch for new elements
      var observer = new MutationObserver(hideElements);
      observer.observe(document.body, { childList: true, subtree: true });
    })();
  ''';

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.url;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
          'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Mobile Safari/537.36')
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (progress) {
          setState(() => _loadingProgress = progress / 100);
        },
        onPageStarted: (url) {
          setState(() {
            _isLoading = true;
            _currentUrl = url;
          });
        },
        onPageFinished: (url) {
          setState(() {
            _isLoading = false;
            _currentUrl = url;
          });
          // Inject JS to hide nav elements
          _controller.runJavaScript(_navbarHideJs);

          // Intercept PDF links
          _controller.runJavaScript('''
            document.querySelectorAll('a[href*=".pdf"], a[href*="PDF"]').forEach(function(a) {
              a.addEventListener('click', function(e) {
                e.preventDefault();
                var pdfUrl = a.href;
                var viewerUrl = 'https://docs.google.com/viewer?url=' + encodeURIComponent(pdfUrl) + '&embedded=true';
                window.location.href = viewerUrl;
              });
            });
          ''');
        },
        onNavigationRequest: (request) {
          // Intercept PDF URLs and redirect to Google Docs Viewer
          if (request.url.toLowerCase().endsWith('.pdf') ||
              request.url.contains('/pdf/') ||
              request.url.contains('download=pdf')) {
            final viewerUrl =
                'https://docs.google.com/viewer?url=${Uri.encodeComponent(request.url)}&embedded=true';
            _controller.loadRequest(Uri.parse(viewerUrl));
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B6B3A),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style: GoogleFonts.notoSansBengali(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
            if (_isLoading)
              Text('লোড হচ্ছে...',
                  style: GoogleFonts.notoSansBengali(
                      color: Colors.white60, fontSize: 11))
            else
              Text('alljobs.teletalk.com.bd',
                  style: const TextStyle(
                      color: Colors.white60, fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _controller.reload(),
          ),
        ],
        bottom: _isLoading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: _loadingProgress,
                  backgroundColor: Colors.white24,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : null,
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
