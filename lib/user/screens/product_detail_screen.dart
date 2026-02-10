import 'package:flutter/material.dart';
import '../widgets/product_card.dart';
import '../widgets/cart_side_sheet.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String? productId; // Add productId
  final String productName;
  final String price;
  final String rating;

  const ProductDetailScreen({
    super.key,
    this.productId,
    this.productName = 'Premium UI Kit',
    this.price = 'Rs.49',
    this.rating = '4.9',
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentImageIndex = 0;

  final List<String> _productImages = [
    'https://picsum.photos/400/300?random=1',
    'https://picsum.photos/400/300?random=2',
    'https://picsum.photos/400/300?random=3',
    'https://picsum.photos/400/300?random=4',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

    final String name = args?['productName'] ?? widget.productName;
    final String productPrice = args?['price'] ?? widget.price;
    final String productRating = args?['rating'] ?? widget.rating;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Carousel
                    _buildImageCarousel(),

                    // Product Info Card
                    _buildProductInfo(name, productPrice, productRating),

                    const SizedBox(height: 16),

                    // Tabs Section
                    _buildTabSection(),

                    const SizedBox(height: 16),

                    // Reviews Section
                    _buildReviewsSection(),

                    const SizedBox(height: 16),

                    // Similar Products
                    _buildSimilarProducts(),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildBottomSheet(productPrice),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF5F5F5),
              padding: const EdgeInsets.all(12),
            ),
          ),
          const Text(
            'Product Detail',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sharing product...')),
              );
            },
            icon: const Icon(Icons.share),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF5F5F5),
              padding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageCarousel() {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final String? id = args?['id'] ?? widget.productId;
    final String name = args?['productName'] ?? widget.productName;
    final String priceStr = args?['price'] ?? widget.price;

    return Container(
      height: 300,
      color: Colors.white,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: _productImages.length,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(_productImages[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
          // Favorite Button
          Positioned(
            top: 16,
            right: 36,
            child: Consumer<WishlistProvider>(
              builder: (context, wishlist, child) {
                final bool isInWishlist =
                    id != null && wishlist.isInWishlist(id);
                return IconButton(
                  onPressed: () {
                    if (id == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Cannot add demo product to wishlist'),
                        ),
                      );
                      return;
                    }
                    if (isInWishlist) {
                      wishlist.removeItem(id);
                    } else {
                      wishlist.addItem({
                        'id': id,
                        'name': name,
                        'price': _parsePrice(priceStr),
                        'image': _productImages[0],
                        'category': 'Digital',
                        'seller': 'Creative Studio',
                      });
                    }
                  },
                  icon: Icon(
                    isInWishlist ? Icons.favorite : Icons.favorite_border,
                    color: isInWishlist ? Colors.red : Colors.white,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.9),
                    padding: const EdgeInsets.all(12),
                  ),
                );
              },
            ),
          ),
          // Dots Indicator
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _productImages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentImageIndex == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentImageIndex == index
                        ? const Color(0xFFF43F5E)
                        : Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfo(String name, String price, String rating) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF43F5E),
                    ),
                  ),
                  Text(
                    '\$99',
                    style: TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.lineThrough,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Rating and Reviews
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB347).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFB347), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      rating,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(384 reviews)',
                style: TextStyle(color: const Color(0xFF64748B)),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2DD4BF).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '1.2k sold',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2DD4BF),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Category Tags
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTag('UI Kit', Icons.dashboard_customize),
              _buildTag('Mobile', Icons.phone_android),
              _buildTag('Premium', Icons.star),
            ],
          ),

          const SizedBox(height: 16),

          // Seller Info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?img=8',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Creative Studio Pro',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Verified Seller',
                        style: TextStyle(
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.verified, color: const Color(0xFF2DD4BF), size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF334155)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: const Color(0xFF334155)),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFFF43F5E),
            unselectedLabelColor: const Color(0xFF64748B),
            indicatorColor: const Color(0xFFF43F5E),
            tabs: const [
              Tab(text: 'Description'),
              Tab(text: 'Features'),
              Tab(text: 'Preview'),
            ],
          ),
          SizedBox(
            height: 200,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDescriptionTab(),
                _buildFeaturesTab(),
                _buildPreviewTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Text(
          'This premium UI kit includes over 150+ beautifully designed screens and components. '
          'Perfect for creating stunning mobile applications with modern design principles. '
          'Includes dark mode support, animations, and fully customizable components.\n\n'
          'Compatible with React Native, Flutter, and iOS/Android native development.',
          style: TextStyle(
            fontSize: 14,
            color: const Color(0xFF334155),
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturesTab() {
    final features = [
      '150+ Screen Templates',
      'Dark Mode Support',
      'Fully Customizable',
      'Regular Updates',
      'Premium Support',
      'Documentation Included',
    ];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: ListView.builder(
        itemCount: features.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF2DD4BF),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  features[index],
                  style: TextStyle(
                    fontSize: 14,
                    color: const Color(0xFF334155),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreviewTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.8,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: NetworkImage(
                  'https://picsum.photos/200/250?random=$index',
                ),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReviewsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reviews',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...List.generate(3, (index) => _buildReviewItem(index)),
        ],
      ),
    );
  }

  Widget _buildReviewItem(int index) {
    final names = ['John Doe', 'Emma Watson', 'Michael Chen'];
    final reviews = [
      'Excellent quality! The designs are modern and easy to customize.',
      'Great value for money. Highly recommended for developers.',
      'Amazing UI kit with beautiful components. Worth every penny!',
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(
                  'https://i.pravatar.cc/150?img=${index + 20}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      names[index],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          Icons.star,
                          size: 14,
                          color: i < 4
                              ? const Color(0xFFFFB347)
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '2 days ago',
                style: TextStyle(fontSize: 12, color: const Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reviews[index],
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFF334155),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimilarProducts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Similar Products',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(onPressed: () {}, child: const Text('View All')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 260,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (context, index) {
              final productName = 'Product ${index + 1}';
              final price = 'Rs. ${(30 + index * 10)}';
              final rating = '4.${8 - index}';

              return ProductCard(
                title: productName,
                price: price,
                image:
                    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?q=80&w=2670&auto=format&fit=crop',
                bgColor: const Color(0xFFF5F5F5),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(
                        productName: productName,
                        price: price,
                        rating: rating,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSheet(String productPrice) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
        top: false,
        child: Row(
          children: [
            // Price Display
            Text(
              productPrice,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
            const Spacer(),

            // Favorite Button (Circle)
            Consumer<WishlistProvider>(
              builder: (context, wishlist, child) {
                final args =
                    ModalRoute.of(context)!.settings.arguments
                        as Map<String, dynamic>?;
                final String? id = args?['id'] ?? widget.productId;
                final String name = args?['productName'] ?? widget.productName;
                final String priceStr = args?['price'] ?? widget.price;
                final bool isInWishlist =
                    id != null && wishlist.isInWishlist(id);

                return Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isInWishlist
                          ? Colors.red
                          : const Color(0xFFCBD5E1),
                    ),
                    color: isInWishlist ? Colors.red.withOpacity(0.1) : null,
                  ),
                  child: IconButton(
                    icon: Icon(
                      isInWishlist
                          ? Icons.favorite
                          : Icons.favorite_border_rounded,
                      size: 22,
                    ),
                    color: isInWishlist ? Colors.red : const Color(0xFF0F172A),
                    onPressed: () {
                      if (id == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Cannot add demo product to wishlist',
                            ),
                          ),
                        );
                        return;
                      }
                      if (isInWishlist) {
                        wishlist.removeItem(id);
                      } else {
                        wishlist.addItem({
                          'id': id,
                          'name': name,
                          'price': _parsePrice(priceStr),
                          'image': _productImages[0],
                          'category': 'Digital',
                          'seller': 'Creative Studio',
                        });
                      }
                    },
                    padding: EdgeInsets.zero,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),

            // Cart Button (Circle) - Triggers Side Sheet
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, size: 22),
                color: const Color(0xFF0F172A),
                onPressed: () {
                  // Add to cart before showing the side sheet
                  final String name =
                      (ModalRoute.of(context)!.settings.arguments
                          as Map<String, dynamic>?)?['productName'] ??
                      widget.productName;
                  final String priceStr =
                      (ModalRoute.of(context)!.settings.arguments
                          as Map<String, dynamic>?)?['price'] ??
                      widget.price;
                  // Parse price from string like "Rs. 2998" or "Rs.49"
                  double price = 0.0;
                  try {
                    // Remove "Rs" or "Rs." and any other non-digit except for decimal points
                    String cleanedPrice = priceStr
                        .replaceAll('Rs.', '')
                        .replaceAll('Rs', '')
                        .replaceAll(RegExp(r'[^0-9.]'), '')
                        .trim();
                    price = double.parse(cleanedPrice);
                  } catch (e) {
                    price = 49.0; // Fallback
                  }

                  if (context.mounted) {
                    Provider.of<CartProvider>(context, listen: false).addItem(
                      id: name.hashCode, // Unique ID based on name for now
                      name: name,
                      price: price,
                      image: 'https://picsum.photos/200', // Placeholder
                      seller: 'Creative Studio Pro',
                    );

                    showGeneralDialog(
                      context: context,
                      barrierDismissible: true,
                      barrierLabel: 'Cart',
                      transitionDuration: const Duration(milliseconds: 300),
                      pageBuilder: (context, animation, secondaryAnimation) {
                        return const CartSideSheet();
                      },
                      transitionBuilder:
                          (context, animation, secondaryAnimation, child) {
                            return SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: const Offset(1, 0),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: child,
                            );
                          },
                    );
                  }
                },
                padding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(width: 12),

            // Buy Now Button (Pill)
            ElevatedButton(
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

                // 2. Add to cart before navigating to checkout
                final String name =
                    (ModalRoute.of(context)!.settings.arguments
                        as Map<String, dynamic>?)?['productName'] ??
                    widget.productName;
                final String priceStr =
                    (ModalRoute.of(context)!.settings.arguments
                        as Map<String, dynamic>?)?['price'] ??
                    widget.price;
                final String image =
                    (ModalRoute.of(context)!.settings.arguments
                        as Map<String, dynamic>?)?['image'] ??
                    'https://picsum.photos/400/300?random=1';

                double price = 0.0;
                try {
                  String cleanedPrice = priceStr
                      .replaceAll('Rs.', '')
                      .replaceAll('Rs', '')
                      .replaceAll(RegExp(r'[^0-9.]'), '')
                      .trim();
                  price = double.parse(cleanedPrice);
                } catch (e) {
                  price = 49.0;
                }

                Provider.of<CartProvider>(context, listen: false).addItem(
                  id: name.hashCode,
                  name: name,
                  price: price,
                  image: image,
                  seller: 'Creative Studio Pro',
                );

                Navigator.pushNamed(context, '/checkout');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6), // Purple color
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Buy Now',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _parsePrice(String priceStr) {
    try {
      String cleanedPrice = priceStr
          .replaceAll('Rs.', '')
          .replaceAll('Rs', '')
          .replaceAll(RegExp(r'[^0-9.]'), '')
          .trim();
      return double.parse(cleanedPrice);
    } catch (e) {
      return 49.0;
    }
  }
}
