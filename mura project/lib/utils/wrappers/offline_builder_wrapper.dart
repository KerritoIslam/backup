import 'package:flutter/material.dart';
import 'package:flutter_offline/flutter_offline.dart';
import 'package:mura/utils/wrappers/offline_builder_model.dart';

class OfflineBuilderWrapper extends StatefulWidget {
  final Widget child;
  const OfflineBuilderWrapper({super.key, required this.child});

  @override
  State<OfflineBuilderWrapper> createState() => _OfflineBuilderWrapperState();
}

class _OfflineBuilderWrapperState extends State<OfflineBuilderWrapper> {
  late var offlineBuilderModel = OfflineBuilderModel.of(context);

  @override
  void initState() {
    super.initState();
  }

  Future connectionchangedJustnow(ConnectivityResult connectivity) async {
    await Future.delayed(Duration(seconds: 2));
    if (connectivity != offlineBuilderModel.connectivityResult) {
      setState(() {
        offlineBuilderModel.setConnectivityResult = connectivity;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OfflineBuilder(
      connectivityBuilder: (
        BuildContext context,
        List<ConnectivityResult> connectivity,
        Widget child,
      ) {
        final bool connected = connectivity.isNotEmpty && connectivity.last != ConnectivityResult.none;
        connectionchangedJustnow(connectivity.last);
        if (!connected || (connected && connectivity.last != offlineBuilderModel.connectivityResult && !offlineBuilderModel.firstTime)) {
          return Scaffold(
            body: SafeArea(
              child: Stack(
                children: [
                  child,
                  Positioned(
                    height: 24.0,
                    left: 0.0,
                    right: 0.0,
                    child: Container(
                      color: connected ? Color(0xFF00EE44) : Color(0xFFEE4400),
                      child: Center(
                        child: Text(
                          connected ? 'ONLINE' : 'OFFLINE',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return child;
        }
      },
      child: widget.child,
    );
  }
}
