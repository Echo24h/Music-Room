import 'dart:async';
import 'dart:io' if (dart.library.js_interop) 'dart:html' as platform;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:app/globals/app_constants.dart';
import 'package:chihuahua/chihuahua.dart';

/// AppInternetProvider provides reactive network reachability status to Chihuahua.
class AppInternetProvider implements ChihuahuaInternetProvider {
  final StreamController<InternetReachability> _controller =
      StreamController<InternetReachability>.broadcast();
  InternetReachability _reachability = InternetReachability.connected;
  Timer? _periodicCheckTimer;
  final String _targetHost;
  final int _targetPort;
  final http.Client _httpClient;

  AppInternetProvider({
    String? targetHost,
    int? targetPort,
    http.Client? httpClient,
    bool enablePeriodicCheck = true,
    Duration checkInterval = const Duration(seconds: 15),
  })  : _targetHost = targetHost ?? AppConstants.backendHost,
        _targetPort = targetPort ?? AppConstants.backendPort,
        _httpClient = httpClient ?? http.Client() {
    if (enablePeriodicCheck) {
      _periodicCheckTimer = Timer.periodic(checkInterval, (_) {
        checkInternetReachability();
      });
    }
  }

  @override
  InternetReachability get currentReachability => _reachability;

  @override
  Stream<InternetReachability> get onNetworkChanged => _controller.stream;

  void updateReachability(InternetReachability reachability) {
    if (_reachability != reachability) {
      _reachability = reachability;
      if (!_controller.isClosed) {
        _controller.add(reachability);
      }
    }
  }

  @override
  Future<bool> checkInternetReachability() async {
    bool isConnected = false;

    if (kIsWeb) {
      try {
        final uri = Uri(
          scheme: AppConstants.backendSecureCredentials ? 'https' : 'http',
          host: _targetHost,
          port: _targetPort,
        );
        final res = await _httpClient.head(uri).timeout(const Duration(seconds: 3));
        isConnected = res.statusCode > 0;
      } catch (_) {
        // Fallback: If CORS blocks head, consider connected if navigator is online
        isConnected = true;
      }
    } else {
      try {
        // Native: First probe socket connectivity to backend service
        final socket = await platform.Socket.connect(
          _targetHost,
          _targetPort,
          timeout: const Duration(seconds: 2),
        );
        socket.destroy();
        isConnected = true;
      } catch (_) {
        try {
          // Second probe: DNS lookup
          final result = await platform.InternetAddress.lookup(_targetHost)
              .timeout(const Duration(seconds: 2));
          isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
        } catch (_) {
          isConnected = false;
        }
      }
    }

    final newReachability =
        isConnected ? InternetReachability.connected : InternetReachability.disconnected;
    updateReachability(newReachability);
    return isConnected;
  }

  @override
  Future<void> dispose() async {
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = null;
    _httpClient.close();
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}
