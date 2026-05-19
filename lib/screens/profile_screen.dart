import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  final bool embedded;
  const ProfileScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    Widget body;
    if (!auth.isAuth) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.person_outlined, size: 72, color: Colors.black26),
            const SizedBox(height: 16),
            const Text('Connectez-vous pour accéder à votre profil', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 15)),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Se connecter', style: TextStyle(fontSize: 16)),
            )),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              style: OutlinedButton.styleFrom(foregroundColor: kPrimary, side: const BorderSide(color: kPrimary),
                  padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Créer un compte', style: TextStyle(fontSize: 16)),
            )),
          ]),
        ),
      );
    } else {
      final user = auth.user!;
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [kPrimary, kPrimaryDk]),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                (user['name'] as String? ?? 'U').substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(user['name'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          if (user['phone'] != null) Text(user['phone'], style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 28),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              _Tile(Icons.receipt_long_outlined, 'Mes commandes', onTap: () => Navigator.pushNamed(context, '/orders')),
              const Divider(height: 0, indent: 56),
              _Tile(Icons.storefront_outlined, 'Parcourir les magasins', onTap: () => Navigator.pushNamed(context, '/home')),
            ]),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: _Tile(Icons.logout, 'Se déconnecter', color: Colors.red,
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Déconnexion'),
                    content: const Text('Voulez-vous vous déconnecter ?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        child: const Text('Déconnecter'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ),
          const SizedBox(height: 32),
          const Text('GazPro v1.0', style: TextStyle(color: Colors.black26, fontSize: 12)),
          const Text('Votre gaz livré à domicile', style: TextStyle(color: Colors.black26, fontSize: 11)),
        ]),
      );
    }

    if (embedded) return body;
    return Scaffold(
      backgroundColor: kSurface,
      appBar: AppBar(title: const Text('Profil'), backgroundColor: kPrimary, foregroundColor: Colors.white),
      body: body,
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  const _Tile(this.icon, this.title, {required this.onTap, this.color});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: color ?? kPrimary),
    title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    onTap: onTap,
  );
}
