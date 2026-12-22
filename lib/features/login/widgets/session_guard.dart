import 'dart:async';

import 'package:flutter/material.dart';

import '../services/login_service.dart';

class SessionGuard extends StatefulWidget {
  const SessionGuard({
    super.key,
    required this.loginService,
    required this.builder,
  });

  final LoginService loginService;
  final Widget Function(BuildContext context, VoidCallback onLogout) builder;

  @override
  State<SessionGuard> createState() => _SessionGuardState();
}

class _SessionGuardState extends State<SessionGuard>
    with WidgetsBindingObserver {
  Timer? _expirationTimer;
  bool _verified = false;
  bool _checking = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkSession();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkSession();
    }
  }

  Future<void> _checkSession() async {
    if (_checking || _closing) {
      return;
    }
    _checking = true;
    try {
      if (!await widget.loginService.isAuthenticated()) {
        await _endSession();
        return;
      }
      final expiration = await widget.loginService.getTokenExpiration();
      if (!mounted || _closing) {
        return;
      }
      if (expiration == null || !expiration.isAfter(DateTime.now())) {
        await _endSession();
        return;
      }
      _expirationTimer?.cancel();
      _expirationTimer = Timer(
        expiration.difference(DateTime.now()),
        _endSession,
      );
      setState(() => _verified = true);
    } catch (_) {
      await _endSession();
    } finally {
      _checking = false;
    }
  }

  Future<void> _endSession() async {
    if (!mounted || _closing) {
      return;
    }
    _closing = true;
    _expirationTimer?.cancel();
    setState(() => _verified = false);
    var storageFailed = false;
    try {
      await widget.loginService.logout();
    } catch (_) {
      storageFailed = true;
    }
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    if (storageFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudieron borrar los datos de sesion.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _expirationTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_verified) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return widget.builder(context, _endSession);
  }
}
