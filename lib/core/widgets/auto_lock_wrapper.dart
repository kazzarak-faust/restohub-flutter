import 'dart:async';
import 'package:flutter/material.dart';
import '../../features/auth/presentation/pin_lock_screen.dart';

class AutoLockWrapper extends StatefulWidget {
  final Widget child;
  final Duration timeoutDuration;

  const AutoLockWrapper({
    super.key,
    required this.child,
    this.timeoutDuration = const Duration(minutes: 5), // Auto-lock 5 menit
  });

  @override
  State<AutoLockWrapper> createState() => _AutoLockWrapperState();
}

class _AutoLockWrapperState extends State<AutoLockWrapper> {
  Timer? _idleTimer;
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    _resetIdleTimer();
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    if (!_isLocked) {
      _idleTimer = Timer(widget.timeoutDuration, () {
        setState(() {
          _isLocked = true;
        });
      });
    }
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLocked) {
      return PinLockScreen(
        onUnlocked: () {
          setState(() {
            _isLocked = false;
          });
          _resetIdleTimer();
        },
      );
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetIdleTimer(),
      onPointerMove: (_) => _resetIdleTimer(),
      child: widget.child,
    );
  }
}