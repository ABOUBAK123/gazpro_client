import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/store.dart';
import '../providers/cart_provider.dart';
import '../providers/store_provider.dart';
import 'cart_screen.dart';

class StoreDetailScreen extends StatelessWidget {
  final Store store;
  final bool embedded;
  const StoreDetailScreen({super.key, required this.store, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'fr_FR');
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: kSurface,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 130,
          pinned: true,
          backgroundColor: kPrimary,
          automaticallyImplyLeading: !embedded,
          leading: embedded ? null : BackButton(color: Colors.white),
          actions: [_CartBadge(store: store)],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [kPrimary, kPrimaryDk], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: SafeArea(child: Padding(
                padding: const EdgeInsets.fromLTRB(56, 48, 56, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(store.storeName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  if (store.address != null)
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 13, color: Colors.white70),
                      const SizedBox(width: 3),
                      Text(store.address!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ]),
                ]),
              )),
            ),
          ),
        ),

        // Info du magasin
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(children: [
            const Icon(Icons.person_outlined, size: 16, color: kPrimary),
            const SizedBox(width: 6),
            Text(store.ownerName, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (store.phone != null) ...[
              const SizedBox(width: 16),
              const Icon(Icons.phone_outlined, size: 16, color: kPrimary),
              const SizedBox(width: 6),
              Text(store.phone!, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ]),
        )),

        // Titre
        const SliverToBoxAdapter(child: Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text('Bouteilles disponibles', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        )),

        // Grille produits
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.72,
            ),
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _ProductCard(
                store: store,
                product: store.products[i],
                deliveryFee: context.watch<StoreProvider>().deliveryFee,
              ),
              childCount: store.products.length,
            ),
          ),
        ),
      ]),

      // Bouton panier flottant
      bottomNavigationBar: cart.isEmpty || cart.store?.id != store.id ? null :
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.shopping_cart_checkout),
              const SizedBox(width: 10),
              Text('Voir le panier (${cart.itemCount}) — ${fmt.format(cart.total)} FCFA',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ]),
          ),
        )),
    );
  }
}

class _CartBadge extends StatelessWidget {
  final Store store;
  const _CartBadge({required this.store});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    if (cart.isEmpty || cart.store?.id != store.id) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Stack(alignment: Alignment.topRight, children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
        ),
        Positioned(
          right: 6, top: 6,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            child: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ),
      ]),
    );
  }
}

// ─── Card produit ─────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final Store store;
  final GasProduct product;
  final double deliveryFee;
  const _ProductCard({required this.store, required this.product, required this.deliveryFee});

  Color _brandColor() => switch (product.brand.toLowerCase()) {
    'total'  => const Color(0xFFE31937),
    'shell'  => const Color(0xFFFFCC00),
    'oryx'   => const Color(0xFF0055A5),
    'sodigaz'=> const Color(0xFF00843D),
    _ => kPrimary,
  };

  Color _brandTextColor() => switch (product.brand.toLowerCase()) {
    'shell' => Colors.black,
    _ => Colors.white,
  };

  @override
  Widget build(BuildContext context) {
    final fmt  = NumberFormat('#,###', 'fr_FR');
    final cart = context.watch<CartProvider>();
    final qty  = cart.qtyOf(product.id);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Column(children: [
        // Image bouteille
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: _brandColor().withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (product.brandLogoUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.brandLogoUrl!,
                    width: 64, height: 64, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => _GasBottleIcon(color: _brandColor()),
                  ),
                )
              else
                _GasBottleIcon(color: _brandColor()),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: _brandColor(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(product.brand, style: TextStyle(color: _brandTextColor(), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ]),
          ),
        ),

        // Infos + panier
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${product.weight} kg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text('${fmt.format(product.unitPrice)} FCFA', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
            if (deliveryFee > 0)
              Row(children: [
                const Icon(Icons.local_shipping_outlined, size: 11, color: Colors.orange),
                const SizedBox(width: 3),
                Text('+${fmt.format(deliveryFee)} livraison',
                    style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.w500)),
              ]),
            Text('Stock: ${product.quantity}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 8),

            // Contrôle quantité
            if (qty == 0)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: product.quantity == 0 ? null : () => context.read<CartProvider>().add(store, product),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Ajouter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              )
            else
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                InkWell(
                  onTap: () => context.read<CartProvider>().decrement(product.id),
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.remove, size: 16),
                  ),
                ),
                Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                InkWell(
                  onTap: qty < product.quantity ? () => context.read<CartProvider>().add(store, product) : null,
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                      color: qty < product.quantity ? kPrimary : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.add, size: 16, color: qty < product.quantity ? Colors.white : Colors.grey),
                  ),
                ),
              ]),
          ]),
        ),
      ]),
    );
  }
}

// ─── Icône bouteille de gaz ────────────────────────────────────────────────────

class _GasBottleIcon extends StatelessWidget {
  final Color color;
  const _GasBottleIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54, height: 70,
      child: CustomPaint(painter: _BottlePainter(color: color)),
    );
  }
}

class _BottlePainter extends CustomPainter {
  final Color color;
  const _BottlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = color.withOpacity(0.6)..style = PaintingStyle.stroke..strokeWidth = 1.5;

    final w = size.width;
    final h = size.height;

    // Bouchon
    final capRect = RRect.fromRectAndRadius(Rect.fromLTWH(w*0.35, 0, w*0.3, h*0.1), const Radius.circular(3));
    canvas.drawRRect(capRect, paint);

    // Col
    final neckPath = Path()
      ..moveTo(w*0.35, h*0.1)
      ..lineTo(w*0.25, h*0.2)
      ..lineTo(w*0.75, h*0.2)
      ..lineTo(w*0.65, h*0.1)
      ..close();
    canvas.drawPath(neckPath, paint);

    // Corps principal
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w*0.1, h*0.2, w*0.8, h*0.72),
      Radius.circular(w*0.35),
    );
    canvas.drawRRect(bodyRect, paint);

    // Reflet
    final reflectPaint = Paint()..color = Colors.white.withOpacity(0.3)..style = PaintingStyle.fill;
    final reflectRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w*0.2, h*0.28, w*0.18, h*0.35),
      const Radius.circular(6),
    );
    canvas.drawRRect(reflectRect, reflectPaint);

    // Ligne de séparation bas
    canvas.drawLine(Offset(w*0.15, h*0.82), Offset(w*0.85, h*0.82), strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
