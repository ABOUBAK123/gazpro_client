import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/store_lock_service.dart';
import '../providers/auth_provider.dart';
import '../providers/store_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
    _init();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final storeProvider = context.read<StoreProvider>();
    final lockedId = await StoreLockService.getLockedStoreId()
        ?? await StoreLockService.tryBindFromClipboard();

    if (lockedId != null) {
      final store = await storeProvider.fetchStoreDetail(lockedId);
      if (store != null) {
        storeProvider.setLockedStore(store);
      }
    }
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    await auth.tryAutoLogin();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, auth.isAuth ? '/home' : '/login');
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kPrimary, kPrimaryDk],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ScaleTransition(
            scale: _scale,
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: const Icon(Icons.local_fire_department_rounded, size: 56, color: kPrimary),
            ),
          ),
          const SizedBox(height: 24),
          const Text('GazPro', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),
          const SizedBox(height: 6),
          const Text('Votre gaz livré à domicile', style: TextStyle(fontSize: 14, color: Colors.white70)),
          const SizedBox(height: 48),
          const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        ]),
      ),
    ),
  );
}
