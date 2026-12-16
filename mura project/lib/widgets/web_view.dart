import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/text_display.dart';

class WebView extends StatefulWidget {
  const WebView({super.key, required this.url, this.muraPolicies = false});

  final String url;
  final bool muraPolicies;

  @override
  State<WebView> createState() => _WebViewState();
}

class _WebViewState extends State<WebView> {
  late InAppWebViewController _webViewController;
  double progress = 0;
  late WebUri urlUri;

  @override
  void initState() {
    urlUri = WebUri(widget.url);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: Column(children: [
        GlassContainer(
          rounding: BorderRadius.only(),
          width: screenWidth,
          padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
          child: TextDisplay(
            text: widget.muraPolicies ? "www.mura.fit/policies" : widget.url,
            textAlign: TextAlign.center,
          ),
        ),
        Container(child: progress < 1.0 ? LinearProgressIndicator(value: progress) : Container()),
        Expanded(
          child: Stack(children: [
            InAppWebView(
              initialUrlRequest: URLRequest(url: urlUri),
              onWebViewCreated: (InAppWebViewController controller) {
                _webViewController = controller;
              },
              onLoadStart: (InAppWebViewController controller, WebUri? url) {
                if (url != null) setState(() => urlUri = url);
              },
              onLoadStop: (InAppWebViewController controller, WebUri? url) async {
                if (url != null) setState(() => urlUri = url);
              },
              onProgressChanged: (InAppWebViewController controller, int currProgress) {
                setState(() => progress = currProgress / 100);
              },
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: GlassContainer(
                border: Border(),
                rounding: BorderRadius.only(),
                child: Stack(children: [
                  ButtonBar(
                    alignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        child: Icon(Icons.arrow_back),
                        onPressed: () => _webViewController.goBack(),
                      ),
                      ElevatedButton(
                        child: Icon(Icons.arrow_forward),
                        onPressed: () => _webViewController.goForward(),
                      ),
                    ],
                  ),
                  ButtonBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Icon(Icons.cancel_outlined),
                      ),
                      ElevatedButton(
                        child: Icon(Icons.refresh),
                        onPressed: () => _webViewController.reload(),
                      ),
                    ],
                  )
                ]),
              ),
            ),
          ]),
        )
      ]),
    );
  }
}