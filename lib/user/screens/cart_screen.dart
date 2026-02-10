import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/congrats_dialog.dart';
import '../providers/cart_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/auth_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color _primaryColor = Color(0xFFF43F5E);

  final List<Map<String, dynamic>> _availableVouchers = [
    {
      'code': 'WELCOME50',
      'title': 'New User Discount',
      'discount': 500.0,
      'minSpend': 1000.0,
      'description': 'Flat Rs. 500 off on your first order',
    },
    {
      'code': 'GOLD1000',
      'title': 'Gold Jewelry Offer',
      'discount': 1000.0,
      'minSpend': 50000.0,
      'description': 'Save Rs. 1000 on Gold Jewelry above 50k',
    },
    {
      'code': 'JEWEL5',
      'title': 'Premium Jewelry',
      'discount': 5000.0,
      'minSpend': 200000.0,
      'description': 'Rs. 5000 off on premium purchases',
    },
  ];

  String _promoCode = '';
  double _discount = 0.0;
  final TextEditingController _promoController = TextEditingController();

  void _handlePromoCode(double subtotal) {
    if (_discount > 0) {
      setState(() {
        _discount = 0.0;
        _promoCode = '';
        _promoController.clear();
      });
      return;
    }

    final code = _promoController.text.toUpperCase();
    if (code.isNotEmpty) {
      final voucher = _availableVouchers.firstWhere(
        (v) => v['code'] == code,
        orElse: () => {},
      );

      if (voucher.isNotEmpty) {
        if (subtotal >= voucher['minSpend']) {
          setState(() {
            _discount = (voucher['discount'] as num).toDouble();
            _promoCode = code;
          });
          _showSuccessDialog(code, _discount, subtotal);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Minimum spend criteria not met'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid Promo Code'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSuccessDialog(String code, double amount, double subtotal) {
    final tax = subtotal * 0.18;
    final total = subtotal + tax - amount;
    showGeneralDialog(
      context: context,
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (dialogContext, _, _) {
        return CongratsDialog(
          amount: amount,
          subtotal: subtotal,
          tax: tax,
          total: total,
        );
      },
      transitionBuilder: (_, anim, _, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
          child: child,
        );
      },
    );
  }

  void _showVouchers(double subtotal) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Available Coupons',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _availableVouchers.length,
                itemBuilder: (context, index) {
                  final voucher = _availableVouchers[index];
                  final bool isApplicable = subtotal >= voucher['minSpend'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isApplicable
                          ? _primaryColor.withValues(alpha: 0.05)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isApplicable
                            ? _primaryColor
                            : const Color(0xFFE2E8F0),
                        width: isApplicable ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isApplicable
                                ? _primaryColor.withValues(alpha: 0.1)
                                : const Color(0xFFE2E8F0),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_offer,
                            color: isApplicable
                                ? _primaryColor
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                voucher['code'],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isApplicable
                                      ? const Color(0xFF0F172A)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                voucher['description'],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isApplicable
                                      ? const Color(0xFF64748B)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                              if (!isApplicable)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Add Rs. ${(voucher['minSpend'] - subtotal).toInt()} more',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (isApplicable)
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              if (_discount > 0) {
                                setState(() {
                                  _discount = 0.0;
                                  _promoCode = '';
                                });
                              }
                              _promoController.text = voucher['code'];
                              _handlePromoCode(subtotal);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                            ),
                            child: const Text('Apply'),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final subtotal = cart.subtotal;
        final tax = cart.tax;
        final total = subtotal + tax - _discount;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF43F5E), Color(0xFFFB923C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              onPressed: () {
                final nav = Provider.of<NavigationProvider>(
                  context,
                  listen: false,
                );
                if (Navigator.of(context).canPop()) {
                  Navigator.pop(context);
                } else {
                  nav.setTab(0);
                }
              },
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            title: const Text(
              'My Cart',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            centerTitle: true,
            actions: [
              if (cart.items.isNotEmpty)
                IconButton(
                  onPressed: () => _clearCart(cart),
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  tooltip: 'Clear Cart',
                ),
            ],
          ),
          body: cart.items.isEmpty
              ? _buildEmptyCart()
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          ...cart.items.map(
                            (item) => _buildCartItem(cart, item),
                          ),
                          const SizedBox(height: 16),
                          _buildBillSummary(subtotal, tax, total),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                    _buildCheckoutButton(total),
                  ],
                ),
        );
      },
    );
  }

  void _clearCart(CartProvider cart) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to remove all items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          TextButton(
            onPressed: () {
              cart.clearCart();
              Navigator.pop(ctx);
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartProvider cart, CartListItem item) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_outline, color: Colors.red, size: 28),
      ),
      onDismissed: (_) => cart.removeItem(item.id),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/product-detail',
            arguments: {
              'name': item.name,
              'price': item.price,
              'image': item.image,
            },
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  item.image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rs. ${item.price.toInt()}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _buildQtyButton(
                    icon: Icons.remove,
                    onTap: () => cart.updateQuantity(item.id, -1),
                    isOrange: false,
                  ),
                  Container(
                    width: 30,
                    alignment: Alignment.center,
                    child: Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _buildQtyButton(
                    icon: Icons.add,
                    onTap: () => cart.updateQuantity(item.id, 1),
                    isOrange: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQtyButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isOrange,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isOrange ? _primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isOrange ? null : Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isOrange ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
    );
  }

  Widget _buildBillSummary(double subtotal, double tax, double total) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _promoController,
                    enabled: _discount == 0,
                    decoration: InputDecoration(
                      hintText: _discount > 0 ? _promoCode : 'Promo Code',
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        color: _discount > 0
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF64748B),
                        fontWeight: _discount > 0
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => _handlePromoCode(subtotal),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _discount > 0
                      ? Colors.redAccent
                      : _primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(100, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  _discount > 0 ? 'Remove' : 'Apply',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showVouchers(subtotal),
              child: const Text(
                'View Available Coupons',
                style: TextStyle(
                  color: _primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildSummaryRow('Subtotal', 'Rs. ${subtotal.toInt()}'),
          const SizedBox(height: 12),
          _buildSummaryRow('Tax (GST 18%)', 'Rs. ${tax.toInt()}'),
          if (_discount > 0) ...[
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Discount',
              '- Rs. ${_discount.toInt()}',
              isGreen: true,
            ),
          ],
          const SizedBox(height: 12),
          _buildSummaryRow('Shipping', 'FREE', isGreen: true),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              Text(
                'Rs. ${total.toInt()}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton(double total) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () async {
              // 1. Authenticate User if Guest
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );

              if (!authProvider.isAuthenticated) {
                final result = await Navigator.of(
                  context,
                  rootNavigator: true,
                ).pushNamed('/login', arguments: {'returnResult': true});

                if (result != true) return; // User cancelled login
              }

              if (!mounted) return;

              // 2. Proceed to Checkout
              Navigator.pushNamed(context, '/checkout');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 2,
            ),
            child: const Text(
              'Proceed to Checkout',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isGreen = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isGreen ? Colors.green : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 100,
            color: const Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 24),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Provider.of<NavigationProvider>(
              context,
              listen: false,
            ).setTab(0),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Continue Shopping',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
