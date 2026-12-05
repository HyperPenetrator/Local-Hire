import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/l10n/app_localizations.dart';

const Duration _defaultOfflineDelay = Duration(seconds: 3);
const Duration _defaultBackOnlineDelay = Duration(seconds: 3);

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({
    super.key,
    required this.child,
    this.offlineDelay = _defaultOfflineDelay,
    this.backOnlineDelay = _defaultBackOnlineDelay,
  });

  final Widget child;
  final Duration offlineDelay;
  final Duration backOnlineDelay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _OfflineBannerListener(
      offlineDelay: offlineDelay,
      backOnlineDelay: backOnlineDelay,
      child: child,
    );
  }
}

class _OfflineBannerListener extends ConsumerStatefulWidget {
  const _OfflineBannerListener({
    required this.offlineDelay,
    required this.backOnlineDelay,
    required this.child,
  });

  final Widget child;
  final Duration offlineDelay;
  final Duration backOnlineDelay;

  @override
  ConsumerState<_OfflineBannerListener> createState() => _OfflineBannerListenerState();
}

class _OfflineBannerListenerState extends ConsumerState<_OfflineBannerListener> {
  Timer? _offlineTimer;
  Timer? _onlineTimer;
  bool _showBanner = false;
  bool _showBackOnline = false;
  bool? _previousOnline;

  @override
  void dispose() {
    _offlineTimer?.cancel();
    _onlineTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);
    final l10n = AppLocalizations.of(context);

    if (_previousOnline != null && _previousOnline != isOnline) {
      if (_previousOnline! && !isOnline) {
        _offlineTimer?.cancel();
        _offlineTimer = Timer(widget.offlineDelay, () {
          if (mounted && !ref.read(isOnlineProvider)) {
            setState(() {
              _showBanner = true;
              _showBackOnline = false;
            });
          }
        });
      } else if (!_previousOnline! && isOnline) {
        _offlineTimer?.cancel();
        if (_showBanner) {
          setState(() {
            _showBanner = false;
            _showBackOnline = true;
          });
          _onlineTimer?.cancel();
          _onlineTimer = Timer(widget.backOnlineDelay, () {
            if (mounted) {
              setState(() {
                _showBackOnline = false;
              });
            }
          });
        }
      }
    }
    _previousOnline = isOnline;

    return Stack(
      children: [
        widget.child,
        if (_showBanner)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Material(
              elevation: 4,
              color: Theme.of(context).colorScheme.errorContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.offlineBannerMessage,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onErrorContainer,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_showBackOnline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Material(
              elevation: 4,
              color: Theme.of(context).colorScheme.primaryContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.backOnlineMessage,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}