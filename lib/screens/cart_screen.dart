import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/store_provider.dart';
import '../models/order.dart';
import 'order_success_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _form    = GlobalKey<FormState>();
  final _name    = TextEditingController();
  final _phone   = TextEditingController();
  final _address = TextEditingController();
  final _note    = TextEditingController();
  bool _loading  = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _name.text  = user['name']  ?? '';
      _phone.text = user['phone'] ?? '';
    }
  }

  @override void dispose() {
    _name.dispose(); _phone.dispose(); _address.dispose(); _note.dispose();
    super.dispose();
  }

  Future<void> _commander() async {
    if (!_form.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    final sp   = context.read<StoreProvider>();

    setState(() => _loading = true);
    try {
      // Crée une commande par article du panier
      final orders = <Order>[];
      for (final item in cart.items) {
        final order = await sp.createOrder(
          storeId:         item.store.id,
          storeName:       item.store.storeName,
          brand:           item.product.brand,
          weight:          item.product.weight,
          quantity:        item.qty,
          unitPrice:       item.product.unitPrice,
          deliveryFee:     cart.deliveryFee,
          deliveryAddress: _address.text.trim(),
          clientName:      _name.text.trim(),
          clientPhone:     _phone.text.trim(),
          note:            _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
        orders.add(order);
      }
      cart.clear();
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(orders: orders),
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final sp   = context.watch<StoreProvider>();
    final fmt  = NumberFormat('#,###', 'fr_FR');

    // Sync delivery fee from store settings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cart.deliveryFee != sp.deliveryFee) {
        context.read<CartProvider>().setDeliveryFee(sp.deliveryFee);
      }
    });

    return Scaffold(
      backgroundColor: kSurface,
      appBar: AppBar(
        title: Text('Panier (${cart.itemCount} article${cart.itemCount > 1 ? "s" : ""})'),
        backgroundColor: kPrimary, foregroundColor: Colors.white,
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () => _showClearDialog(context),
              child: const Text('Vider', style: TextStyle(color: Colors.white70)),
            ),
        ],
      ),
      body: cart.isEmpty
          ? const _EmptyCart()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // Articles du panier
                  ...cart.items.map((item) => _CartItemCard(item: item)),
                  const SizedBox(height: 4),

                  // Total
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text('Sous-total', style: TextStyle(color: Colors.grey, fontSize: 14)),
                          Text('${fmt.format(cart.subtotal)} FCFA', style: const TextStyle(color: Colors.grey, fontSize: 14)),
                        ]),
                        if (cart.deliveryFee > 0) ...[
                          const SizedBox(height: 6),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Row(children: [
                              const Icon(Icons.local_shipping_outlined, size: 14, color: Colors.orange),
                              const SizedBox(width: 4),
                              const Text('Frais de livraison', style: TextStyle(color: Colors.orange, fontSize: 14)),
                            ]),
                            Text('${fmt.format(cart.deliveryFee)} FCFA',
                                style: const TextStyle(color: Colors.orange, fontSize: 14, fontWeight: FontWeight.w600)),
                          ]),
                        ],
                        const Divider(height: 16),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text('Total à payer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${fmt.format(cart.total)} FCFA',
                              style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 20)),
                        ]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Formulaire livraison
                  const Text('Informations de livraison', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  _field(_name,  'Nom complet',          Icons.person_outlined,   required: true),
                  const SizedBox(height: 12),
                  _field(_phone, 'Téléphone',            Icons.phone_outlined,    required: true, keyboard: TextInputType.phone),
                  const SizedBox(height: 12),
                  _field(_address, 'Adresse de livraison', Icons.location_on_outlined, required: true),
                  const SizedBox(height: 12),
                  _field(_note, 'Note (optionnel)',      Icons.note_outlined,     required: false, maxLines: 2),
                  const SizedBox(height: 28),

                  ElevatedButton.icon(
                    onPressed: _loading ? null : _commander,
                    icon: _loading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _loading ? 'Envoi en cours…' : 'Confirmer la commande — ${fmt.format(cart.total)} FCFA',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimary, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {required bool required, TextInputType? keyboard, int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: maxLines == 1 ? Icon(icon, color: kPrimary) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kPrimary, width: 2)),
        filled: true, fillColor: Colors.white,
      ),
      validator: required ? (v) => (v == null || v.isEmpty) ? 'Requis' : null : null,
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Vider le panier ?'),
        content: const Text('Tous les articles seront supprimés.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () { context.read<CartProvider>().clear(); Navigator.pop(context); },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Vider'),
          ),
        ],
      ),
    );
  }
}

// ─── Carte article ────────────────────────────────────────────────────────────

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final fmt  = NumberFormat('#,###', 'fr_FR');
    final cart = context.read<CartProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text('${item.product.weight}kg', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 13))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.product.label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${fmt.format(item.product.unitPrice)} FCFA / u', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ])),
          // Contrôle quantité
          Row(children: [
            _QtyBtn(icon: Icons.remove, onTap: () => cart.decrement(item.product.id)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            _QtyBtn(icon: Icons.add, onTap: item.qty < item.product.quantity ? () => cart.add(item.store, item.product) : null),
          ]),
          const SizedBox(width: 8),
          Text('${fmt.format(item.subtotal)}\nFCFA',
              textAlign: TextAlign.right,
              style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () => cart.remove(item.product.id),
          ),
        ]),
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: onTap != null ? kPrimary.withOpacity(0.12) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 15, color: onTap != null ? kPrimary : Colors.grey),
    ),
  );
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.shopping_cart_outlined, size: 72, color: Colors.black26),
      const SizedBox(height: 16),
      const Text('Votre panier est vide', style: TextStyle(fontSize: 16, color: Colors.black45)),
      const SizedBox(height: 20),
      ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white),
        child: const Text('Parcourir les magasins'),
      ),
    ]),
  );
}
