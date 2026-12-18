import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityViewModel extends ChangeNotifier {
  ConnectivityViewModel({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity() {
    _listen();
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool online = true;

  Future<void> _listen() async {
    final current = await _connectivity.checkConnectivity();
    online = _isOnline(current);
    notifyListeners();
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final next = _isOnline(results);
      if (next == online) {
        return;
      }
      online = next;
      notifyListeners();
    });
  }

  bool _isOnline(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
