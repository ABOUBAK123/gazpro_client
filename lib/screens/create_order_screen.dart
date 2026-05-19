import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/store.dart';
import '../providers/auth_provider.dart';
import '../providers/store_provider.dart';
import 'order_success_screen.dart';

class CreateOrderScreen extends StatefulWidget {
  final Store store;
  final GasProduct product;
  const CreateOrderScreen({super.key, required this.store, required this.product});
  @override State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _form    = GlobalKey<FormState>();
  final _name    = TextEditingController();
  final _phone   = TextEditingController();
  final _address = TextEditingController();
  final _note    = TextEditingController();
  int _qty       = 1;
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

  double get _total => widget.product.unitPrice * _qty;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final order = await context.read<StoreProvider>().createOrder(
        storeId: widget.store.id,
        storeName: widget.store.storeName,
        brand: widget.product.brand,
        weight: widget.product.weight,
        quantity: _qty,
        unitPrice: widget.product.unitPrice,
        deliveryAddress: _address.text.trim(),
        clientName: _name.text.trim(),
        clientPhone: _phone.text.trim(),
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)));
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
    final fmt = NumberFormat('#,###', 'fr_FR');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Passer une commande'),
        backgroundColor: kPrimary, foregroundColor: Colors.white,
      ),
      backgroundColor: kSurface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Récap produit
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Row(children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(color: kPrimary.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                      child: Center(child: Text('${widget.product.weight}kg', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.product.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(widget.store.storeName, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ])),
                    Text('${fmt.format(widget.product.unitPrice)} F', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                  ]),
                  const Divider(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Quantité', style: TextStyle(fontWeight: FontWeight.w600)),
                    Row(children: [
                      IconButton(
                        onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                        icon: const Icon(Icons.remove_circle_outline), color: kPrimary,
                      ),
                      Text('$_qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        onPressed: _qty < widget.product.quantity ? () => setState(() => _qty++) : null,
                        icon: const Icon(Icons.add_circle_outline), color: kPrimary,
                      ),
                    ]),
                  ]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${fmt.format(_total)} FCFA', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                  ]),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Vos informations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: _deco('Nom complet', Icons.person_outlined),
              validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: _deco('Téléphone', Icons.phone_outlined),
              validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: _deco('Adresse de livraison', Icons.location_on_outlined),
              validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              maxLines: 2,
              decoration: _deco('Note (optionnel)', Icons.note_outlined),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.shopping_cart_checkout),
              label: Text(_loading ? 'Envoi…' : 'Commander — ${fmt.format(_total)} FCFA',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  InputDecoration _deco(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: kPrimary),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kPrimary, width: 2)),
    filled: true, fillColor: Colors.white,
  );
}
