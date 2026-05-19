import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/store_provider.dart';

class OrdersHistoryScreen extends StatefulWidget {
  final bool embedded;
  const OrdersHistoryScreen({super.key, this.embedded = false});
  @override State<OrdersHistoryScreen> createState() => _OrdersHistoryScreenState();
}

class _OrdersHistoryScreenState extends State<OrdersHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final auth = context.read<AuthProvider>();
    if (auth.isAuth && auth.user?['phone'] != null) {
      context.read<StoreProvider>().fetchMyOrders(auth.user!['phone']);
    }
  }

  Color _statusColor(String s) => switch (s) {
    'confirmed' => Colors.blue,
    'en_route'  => Colors.orange,
    'delivered' => Colors.green,
    'cancelled' => Colors.red,
    _ => const Color(0xFFEA580C),
  };

  IconData _statusIcon(String s) => switch (s) {
    'confirmed' => Icons.thumb_up_outlined,
    'en_route'  => Icons.delivery_dining_outlined,
    'delivered' => Icons.check_circle_outline,
    'cancelled' => Icons.cancel_outlined,
    _ => Icons.access_time,
  };

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sp   = context.watch<StoreProvider>();
    final fmt  = NumberFormat('#,###', 'fr_FR');
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

    Widget body;
    if (!auth.isAuth) {
      body = Center(child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.receipt_long_outlined, size: 64, color: Colors.black26),
          const SizedBox(height: 16),
          const Text('Connectez-vous pour voir vos commandes', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white),
            child: const Text('Se connecter'),
          ),
        ]),
      ));
    } else if (sp.loading) {
      body = const Center(child: CircularProgressIndicator(color: kPrimary));
    } else if (sp.orders.isEmpty) {
      body = Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.inbox_outlined, size: 64, color: Colors.black26),
        const SizedBox(height: 12),
        const Text('Aucune commande pour le moment', style: TextStyle(color: Colors.black45)),
        const SizedBox(height: 16),
        TextButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
      ]));
    } else {
      body = RefreshIndicator(
        color: kPrimary,
        onRefresh: () async => _load(),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sp.orders.length,
          itemBuilder: (ctx, i) {
            final o = sp.orders[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor(o.status).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(_statusIcon(o.status), size: 14, color: _statusColor(o.status)),
                        const SizedBox(width: 4),
                        Text(o.statusLabel, style: TextStyle(color: _statusColor(o.status), fontSize: 12, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                    const Spacer(),
                    Text(dateFmt.format(o.createdAt), style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ]),
                  const SizedBox(height: 10),
                  Text('${o.brand} ${o.weight}kg × ${o.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(o.storeName, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(child: Text(o.deliveryAddress, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                    Text('${fmt.format(o.totalPrice)} FCFA', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold)),
                  ]),
                ]),
              ),
            );
          },
        ),
      );
    }

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: kSurface,
      appBar: AppBar(
        title: const Text('Mes commandes'),
        backgroundColor: kPrimary, foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: body,
    );
  }
}
