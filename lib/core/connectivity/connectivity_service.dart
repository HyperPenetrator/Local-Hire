import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityService {
  ConnectivityService({
    required this.connectivity,
    required this.firestore,
    this.reachabilityPing,
    Duration? pingTimeout,
    Duration? checkInterval,
  }) : pingTimeout = pingTimeout ?? const Duration(seconds: 3),
       checkInterval = checkInterval ?? const Duration(seconds: 10);

  final Connectivity connectivity;
  final FirebaseFirestore firestore;
  final Future<void> Function()? reachabilityPing;
  final Duration pingTimeout;
  final Duration checkInterval;

  Stream<bool> get isOnline => connectivity.onConnectivityChanged.asyncMap(
    (result) => _reachabilityCheck(result),
  );

  Future<bool> _reachabilityCheck(List<ConnectivityResult> results) async {
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      return false;
    }

    if (reachabilityPing != null) {
      try {
        await reachabilityPing!().timeout(pingTimeout);
        return true;
      } catch (_) {
        return false;
      }
    }

    try {
      await firestore
          .collection('_reachability')
          .doc('ping')
          .get(GetOptions(source: Source.server))
          .timeout(pingTimeout);
      return true;
    } catch (_) {
      return results.any((r) => r != ConnectivityResult.none);
    }
  }

  Future<bool> checkOnce() async {
    try {
      final results = await connectivity.checkConnectivity();
      if (results == null) return true;
      return _reachabilityCheck(results);
    } catch (_) {
      return true;
    }
  }

  void startPeriodicCheck(Function() onChange) {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(checkInterval, (_) async {
      await checkOnce();
      onChange();
    });
  }

  void stopPeriodicCheck() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  Timer? _periodicTimer;
}

class OnlineStateNotifier extends Notifier<bool> {
  late final Stream<bool> _stream;
  StreamSubscription<bool>? _subscription;

  @override
  bool build() {
    try {
      final service = ref.watch(connectivityServiceProvider);

      service.checkOnce().then((isOnline) {
        state = isOnline;
      });

      _stream = service.isOnline;
      _subscription = _stream.listen((value) {
        state = value;
      });
      ref.onDispose(() => _subscription?.cancel());
    } catch (_) {
      return true;
    }
    return true;
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  throw UnimplementedError('connectivityServiceProvider must be overridden');
});

final isOnlineProvider = NotifierProvider<OnlineStateNotifier, bool>(
  OnlineStateNotifier.new,
);
