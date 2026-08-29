import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/store_lock_service.dart';
import '../providers/auth_provider.dart';
import '../providers/store_provider.dart';
import '../providers/cart_provider.dart';
import '../models/store.dart';
import 'store_detail_screen.dart';
import 'orders_history_screen.dart';
import 'profile_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStores());
  }

  // Give the store-lock a second chance here: if the splash screen's
  // attempt failed (e.g. a transient network hiccup right at cold start),
  // the store id is still saved locally (StoreLockService persists it as
  // soon as the clipboard token is read, independently of the API call
  // that follows) — retry it before falling back to the full marketplace.
  Future<void> _loadStores() async {
    final sp = context.read<StoreProvider>();
    if (sp.isLocked) return;

    final lockedId = await StoreLockService.getLockedStoreId();
    if (lockedId != null) {
      final store = await sp.fetchStoreDetail(lockedId);
      if (store != null) {
        sp.setLockedStore(store);
        return;
      }
    }

    if (!mounted) return;
    await context.read<StoreProvider>().fetchStores();
  }

  @override void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sp = context.watch<StoreProvider>();
    final isLocked = sp.isLocked;

    return Scaffold(
      backgroundColor: kSurface,
      body: IndexedStack(index: _tab, children: [
        isLocked
            ? StoreDetailScreen(store: sp.lockedStore!, embedded: true)
            : _StoresTab(query: _query, searchCtrl: _search, onSearch: (v) => setState(() => _query = v)),
        const OrdersHistoryScreen(embedded: true),
        const CartScreen(),
        ProfileScreen(embedded: true),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (i == 1 && !auth.isAuth) {
            Navigator.pushNamed(context, '/login');
            return;
          }
          setState(() => _tab = i);
        },
        destinations: [
          NavigationDestination(
            icon: Icon(isLocked ? Icons.store_outlined : Icons.storefront_outlined),
            selectedIcon: Icon(isLocked ? Icons.store : Icons.storefront),
            label: isLocked ? 'Boutique' : 'Magasins',
          ),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Commandes'),
          NavigationDestination(
            icon: _CartNavIcon(),
            selectedIcon: _CartNavIcon(selected: true),
            label: 'Panier',
          ),
          const NavigationDestination(icon: Icon(Icons.person_outlined), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class _StoresTab extends StatelessWidget {
  final String query;
  final TextEditingController searchCtrl;
  final ValueChanged<String> onSearch;
  const _StoresTab({required this.query, required this.searchCtrl, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<StoreProvider>();
    final stores = sp.stores.where((s) =>
      query.isEmpty ||
      s.storeName.toLowerCase().contains(query.toLowerCase()) ||
      (s.address?.toLowerCase().contains(query.toLowerCase()) ?? false)
    ).toList();

    return CustomScrollView(slivers: [
      SliverAppBar(
        expandedHeight: 160,
        pinned: true,
        backgroundColor: kPrimary,
        flexibleSpace: FlexibleSpaceBar(
          background: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [kPrimary, kPrimaryDk], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Bonjour !', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const Text('Commandez votre gaz', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: searchCtrl,
                    onChanged: onSearch,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un magasin…',
                      prefixIcon: const Icon(Icons.search, color: kPrimary),
                      filled: true, fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
      if (sp.loading)
        const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: kPrimary)))
      else if (sp.error != null && stores.isEmpty)
        SliverFillRemaining(
          child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.black26),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(sp.error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black45)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.read<StoreProvider>().fetchStores(),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white),
            ),
          ])),
        )
      else if (stores.isEmpty)
        const SliverFillRemaining(
          child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.storefront_outlined, size: 64, color: Colors.black26),
            SizedBox(height: 12),
            Text('Aucun magasin disponible', style: TextStyle(color: Colors.black45)),
          ])),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(delegate: SliverChildBuilderDelegate(
            (ctx, i) => _StoreCard(store: stores[i]),
            childCount: stores.length,
          )),
        ),
    ]);
  }
}

class _StoreCard extends StatelessWidget {
  final Store store;
  const _StoreCard({required this.store});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StoreDetailScreen(store: store))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(color: kPrimary.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.local_fire_department_rounded, color: kPrimary, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(store.storeName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              if (store.address != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(child: Text(store.address!, style: const TextStyle(color: Colors.grey, fontSize: 12), overflow: TextOverflow.ellipsis)),
                ]),
              ],
              const SizedBox(height: 6),
              Text('${store.products.length} produit(s)', style: const TextStyle(color: kPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
            ])),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ]),
        ),
      ),
    );
  }
}

// ─── Icône panier avec badge ───────────────────────────────────────────────────
class _CartNavIcon extends StatelessWidget {
  final bool selected;
  const _CartNavIcon({this.selected = false});
  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().itemCount;
    return Stack(alignment: Alignment.topRight, clipBehavior: Clip.none, children: [
      Icon(selected ? Icons.shopping_cart : Icons.shopping_cart_outlined),
      if (count > 0)
        Positioned(
          right: -6, top: -6,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ),
        ),
    ]);
  }
}
