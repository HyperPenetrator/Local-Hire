import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../../core/connectivity/connectivity_service.dart';
import '../../l10n/app_localizations.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({
    super.key,
    required this.child,
    this.offlineDelay = const Duration(seconds: 3),
    this.backOnlineDelay = const Duration(seconds: 3),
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
            child: Container(
              color: AppColors.amber,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi_off,
                      color: AppColors.amberText,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.offlineBannerMessage,
                        style: TextStyle(
                          color: AppColors.amberText,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_showBackOnline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              color: AppColors.riverTint,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi,
                      color: AppColors.river,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.backOnlineMessage,
                        style: TextStyle(
                          color: AppColors.river,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
