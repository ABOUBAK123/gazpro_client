import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../models/order.dart';

class OrderSuccessScreen extends StatelessWidget {
  final List<Order> orders;
  const OrderSuccessScreen({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final fmt   = NumberFormat('#,###', 'fr_FR');
    final total = orders.fold(0.0, (s, o) => s + o.totalPrice);

    return Scaffold(
      backgroundColor: kSurface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
              child: Icon(Icons.check_circle, color: Colors.green.shade600, size: 64),
            ),
            const SizedBox(height: 20),
            const Text('Commande envoyée !', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${orders.length} article${orders.length > 1 ? "s" : ""} commandé${orders.length > 1 ? "s" : ""}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),

            Expanded(
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  // Entête
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kPrimary.withOpacity(0.08),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.storefront_outlined, color: kPrimary, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(orders.first.storeName,
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                    ]),
                  ),
                  // Articles
                  Expanded(child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const Divider(height: 8),
                    itemBuilder: (_, i) {
                      final o = orders[i];
                      return Row(children: [
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Center(child: Text('${o.weight}kg', style: const TextStyle(color: kPrimary, fontSize: 11, fontWeight: FontWeight.bold))),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${o.brand} ${o.weight}kg', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text('× ${o.quantity}  •  ${fmt.format(o.unitPrice)} FCFA/u', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                        ])),
                        Text('${fmt.format(o.totalPrice)} FCFA',
                            style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                      ]);
                    },
                  )),
                  // Total
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: Colors.grey.shade200)),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Total payé', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('${fmt.format(total)} FCFA',
                          style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(child: Text(orders.first.deliveryAddress,
                          style: const TextStyle(color: Colors.grey, fontSize: 12))),
                    ]),
                  ),
                ]),
              ),
            ),

            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text("Retour à l'accueil", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            )),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false),
              child: const Text('Voir mes commandes', style: TextStyle(color: kPrimary)),
            ),
          ]),
        ),
      ),
    );
  }
}
