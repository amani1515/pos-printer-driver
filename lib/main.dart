import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

void main() {
  runApp(const WebViewApp());
}

class WebViewApp extends StatelessWidget {
  const WebViewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebView Selector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WebView App')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UrlInputScreen(connectionType: 'online'),
                ),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 60),
              ),
              child: const Text('🌐 Online', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UrlInputScreen(connectionType: 'offline'),
                ),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 60),
              ),
              child: const Text('💻 Offline', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

class UrlInputScreen extends StatefulWidget {
  final String connectionType;
  const UrlInputScreen({super.key, required this.connectionType});

  @override
  State<UrlInputScreen> createState() => _UrlInputScreenState();
}

class _UrlInputScreenState extends State<UrlInputScreen> {
  final TextEditingController _urlController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _openWebView() {
    if (_formKey.currentState!.validate()) {
      String inputUrl = _urlController.text.trim();
      
      // Ensure URL has proper protocol
      if (!inputUrl.startsWith('http://') && !inputUrl.startsWith('https://')) {
        if (widget.connectionType == 'online') {
          inputUrl = 'https://$inputUrl';
        } else {
          inputUrl = 'http://$inputUrl';
        }
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WebViewScreen(url: inputUrl),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String connectionLabel = widget.connectionType == 'online' ? 'Online (HTTPS)' : 'Offline (HTTP)';
    
    return Scaffold(
      appBar: AppBar(title: Text('Enter URL - $connectionLabel')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _urlController,
                decoration: InputDecoration(
                  labelText: 'Enter URL (with http:// or https://)',
                  hintText: widget.connectionType == 'online' 
                    ? 'https://example.com' 
                    : 'http://192.168.1.5:8000',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a URL';
                  }
                  String url = value.trim();
                  if (!url.startsWith('http://') && !url.startsWith('https://')) {
                    return 'URL must start with http:// or https://';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _openWebView,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'Open Website',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WebViewScreen extends StatelessWidget {
  final String url;

  const WebViewScreen({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(url)),
      body: SafeArea(
        child: InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(url)),
        ),
      ),
    );
  }
}
