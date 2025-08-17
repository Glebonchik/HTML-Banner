import 'package:flutter/material.dart';
import 'package:webview_flutter_plus/webview_flutter_plus.dart';
import 'dart:async';

late LocalhostServer localhostServer;

void main() async {
  localhostServer = LocalhostServer();
  await localhostServer.start(port: 0);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: WebViewPage(),
    );
  }
}

class WebViewPage extends StatefulWidget {
  @override
  _WebViewPageState createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late WebViewControllerPlus _controller;
  Timer? _contentTimer;
  int currentIndex = 0;
  
  final List<Map<String, String>> contentSets = [
    {
      'video': 'assets/Rectangle 1167_4.mp4',
      'shop1Name': 'Store 1',
      'shop2Name': 'Store 2',
      'shop3Name': 'Store 3',
      'duration': '13',
    },
    {
      'video': 'assets/Rectangle 1167_3.mp4',
      'shop1Name': 'Московский кредитный банк',
      'shop2Name': 'Перекресток',
      'shop3Name': 'First in space',
      'duration': '10',
    }
  ];

  @override
  void initState() {
    super.initState();
    _controller = WebViewControllerPlus()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAssetWithServer('assets/bundle/2.html', localhostServer.port!)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            _applyContentSet(0);
          },
        ),
      );
  }

  void _applyContentSet(int index) {
    currentIndex = index;
    final set = contentSets[currentIndex];
    final video = set['video']!;
    final shop1Name = set['shop1Name']!.replaceAll("'", "\\'").replaceAll('"', '\\"');
    final shop2Name = set['shop2Name']!.replaceAll("'", "\\'").replaceAll('"', '\\"');
    final shop3Name = set['shop3Name']!.replaceAll("'", "\\'").replaceAll('"', '\\"');
    final duration = int.parse(set['duration']!);
    
    _contentTimer?.cancel();
    
    //JavaScript для обновления контента
    _controller.runJavaScript('''
      try {
        var shop1 = document.getElementById('shop-1');
        var shop2 = document.getElementById('shop-2');
        var shop3 = document.getElementById('shop-3');
        
        if (shop1) shop1.textContent = '$shop1Name';
        if (shop2) shop2.textContent = '$shop2Name';
        if (shop3) shop3.textContent = '$shop3Name';
        
        var video = document.getElementById('Frame_44976_1');
        if (video) {
          if (video.pause) video.pause();
          video.currentTime = 0;
          
          video.setAttribute('sources', '$video');
          
          if (video.load) video.load();
          
          video.onloadeddata = function() {
            if (window.gwd && window.gwd.timeline && window.gwd.timeline.restart) {
              window.gwd.timeline.restart();
            }
            
            video.play().catch(function(error) {
              console.error('Video play error:', error);
            });
          };
          
          setTimeout(function() {
            if (window.gwd && window.gwd.timeline && window.gwd.timeline.restart) {
              window.gwd.timeline.restart();
            }
            video.play().catch(function(error) {
              console.error('Video play error (timeout):', error);
            });
          }, 500);
        }
      } catch (e) {
        console.error('Error applying content set:', e);
      }
    ''');

    _contentTimer = Timer(Duration(seconds: duration), () {
      _nextContentSet();
    });
  }

  void _nextContentSet() {
    int nextIndex = (currentIndex + 1) % contentSets.length;
    _applyContentSet(nextIndex);
  }

  @override
  void dispose() {
    _contentTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WebViewWidget(controller: _controller),
    );
  }
}
