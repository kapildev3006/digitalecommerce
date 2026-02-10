import 'package:flutter/material.dart';
import 'dart:async';
import '../widgets/product_card.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import 'main_layout.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 50 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 50 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });

    _pageController = PageController(initialPage: 0);

    // Auto-scroll banners
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (mounted) {
        if (_currentPage < 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }

        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 400),
            builder: (context, value, child) {
              return Opacity(opacity: value, child: child);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                _buildHeader(),
                const SizedBox(height: 12),

                // Categories Section
                _buildCategoriesSection(),
                const SizedBox(height: 16),

                // Promotional Banners (Full Background Image)
                _buildBannersSection(),
                const SizedBox(height: 20),

                // Trending Products Section
                _buildSectionHeader('Trending Now', () {
                  MainLayout.jumpToTab(
                    context,
                    1,
                    arguments: {
                      'category': 'Tech',
                      'color': const Color(0xFFF43F5E),
                    },
                  );
                }),
                const SizedBox(height: 12),
                _buildHorizontalProductList(0, true),
                const SizedBox(height: 20),

                // Best Sellers Section
                _buildSectionHeader('Best Sellers', () {
                  MainLayout.jumpToTab(
                    context,
                    1,
                    arguments: {
                      'category': 'Templates',
                      'color': const Color(0xFF2DD4BF),
                    },
                  );
                }),
                const SizedBox(height: 12),
                _buildHorizontalProductList(5, false),
                const SizedBox(height: 20),

                // Featured Collections Section
                _buildSectionHeader('Featured Collections', () {
                  Navigator.pushNamed(context, '/categories');
                }),
                const SizedBox(height: 12),
                _buildFeaturedCollections(),
                const SizedBox(height: 20),

                // Recommended For You Section
                _buildSectionHeader('Recommended For You', () {
                  MainLayout.jumpToTab(
                    context,
                    1,
                    arguments: {
                      'category': 'All',
                      'color': const Color(0xFFF43F5E),
                    },
                  );
                }),
                const SizedBox(height: 12),
                _buildHorizontalProductList(15, false),
                const SizedBox(height: 20),

                // New Arrivals Section
                _buildSectionHeader('New Arrivals', () {
                  MainLayout.jumpToTab(
                    context,
                    1,
                    arguments: {
                      'category': 'E-books',
                      'color': const Color(0xFFFFB347),
                    },
                  );
                }),
                const SizedBox(height: 12),
                _buildHorizontalProductList(10, true),
                const SizedBox(height: 20),

                // 1. Top Developers Section
                _buildSectionHeader('Top Developers', () {}),
                const SizedBox(height: 12),
                _buildTopCreatorsSection(),
                const SizedBox(height: 20),

                // 2. Bundle Deals Section
                _buildSectionHeader('Bundle Deals', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(20, false),
                const SizedBox(height: 20),

                // 3. Free Assets Section
                _buildSectionHeader('Free Assets', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(25, true),
                const SizedBox(height: 20),

                // 4. Most Popular Section
                _buildSectionHeader('Most Popular', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(30, false),
                const SizedBox(height: 20),

                // 5. Custom UI Kits Section
                _buildSectionHeader('Custom UI Kits', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(35, true),
                const SizedBox(height: 20),

                // 6. Admin's Choice Section
                _buildSectionHeader("Admin's Choice", () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(40, false),
                const SizedBox(height: 20),

                // 7. Latest Plugins Section
                _buildSectionHeader('Latest Plugins', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(45, true),
                const SizedBox(height: 20),

                // 8. Market Analysis Kits Section
                _buildSectionHeader('Market Analysis Kits', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(50, false),
                const SizedBox(height: 20),

                // 9. Premium Bundles Section
                _buildSectionHeader('Premium Bundles', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(55, true),
                const SizedBox(height: 20),

                // 10. Weekly Specials Section
                _buildSectionHeader('Weekly Specials', () {}),
                const SizedBox(height: 12),
                _buildHorizontalProductList(60, false),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: Colors.white,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF43F5E), Color(0xFFFB923C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bolt, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: const Color(0xFF94A3B8), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search digital assets...',
                        hintStyle: TextStyle(
                          color: const Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onTap: () => MainLayout.jumpToTab(context, 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/notifications'),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF43F5E).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 24,
                color: Color(0xFFF43F5E),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => MainLayout.jumpToTab(context, 2),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Consumer<CartProvider>(
                builder: (context, cart, child) {
                  return Badge(
                    label: Text(cart.totalItems.toString()),
                    isLabelVisible: cart.totalItems > 0,
                    backgroundColor: const Color(0xFF6366F1),
                    child: const Icon(
                      Icons.shopping_cart_outlined,
                      size: 24,
                      color: Color(0xFF6366F1),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    final categories = [
      {
        'icon': Icons.phone_android,
        'label': 'Full Apps',
        'color': const Color(0xFFF43F5E),
      },
      {
        'icon': Icons.dashboard_customize,
        'label': 'UI Kits',
        'color': const Color(0xFF2DD4BF),
      },
      {
        'icon': Icons.code,
        'label': 'Scripts',
        'color': const Color(0xFF6366F1),
      },
      {
        'icon': Icons.view_in_ar,
        'label': '3D Assets',
        'color': const Color(0xFFFFB347),
      },
      {
        'icon': Icons.menu_book,
        'label': 'E-books',
        'color': const Color(0xFF95E1D3),
      },
      {
        'icon': Icons.grid_view_rounded,
        'label': 'More',
        'color': const Color(0xFF607D8B),
      },
    ];

    return SizedBox(
      height: 90,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          if (index == 5) {
            return _buildCategoryItem(
              cat['icon'] as IconData,
              cat['label'] as String,
              cat['color'] as Color,
              onTap: () => Navigator.pushNamed(context, '/categories'),
            );
          }
          return _buildCategoryItem(
            cat['icon'] as IconData,
            cat['label'] as String,
            cat['color'] as Color,
          );
        },
      ),
    );
  }

  Widget _buildCategoryItem(
    IconData icon,
    String label,
    Color color, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: GestureDetector(
        onTap:
            onTap ??
            () => MainLayout.jumpToTab(
              context,
              1,
              arguments: {'category': label, 'color': color},
            ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF2C3E50), const Color(0xFF000428)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannersSection() {
    final banners = [
      {
        'title': 'Premium UI Kits',
        'subtitle': '150+ Mobile Screens',
        'image':
            'https://images.unsplash.com/photo-1551288049-bebda4e38f71?q=80&w=1000&auto=format&fit=crop',
      },
      {
        'title': 'Dev Assets Pack',
        'subtitle': 'Ready-to-use Components',
        'image':
            'https://images.unsplash.com/photo-1587620962725-abab7fe55159?q=80&w=1000&auto=format&fit=crop',
      },
    ];

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (int index) => setState(() => _currentPage = index),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];
              return _buildBannerItem(
                banner['title'] as String,
                banner['subtitle'] as String,
                banner['image'] as String,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            2,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 8,
              width: _currentPage == index ? 24 : 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? const Color(0xFFF43F5E)
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerItem(String title, String subtitle, String imageUrl) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            const Color(0xFF0F172A).withValues(alpha: 0.3),
            BlendMode.darken,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: const Text(
              'See All',
              style: TextStyle(
                color: Color(0xFFF43F5E),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalProductList(int startIndex, bool isTech) {
    final List<String> techImages = [
      'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=400&q=80',
      'https://images.unsplash.com/photo-1581291518633-83b4ebd1d83e?w=400&q=80',
      'https://images.unsplash.com/photo-1558655146-d09347e92766?w=400&q=80',
      'https://images.unsplash.com/photo-1621839673705-6617adf9e890?w=400&q=80',
      'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=400&q=80',
    ];

    final List<String> templateImages = [
      'https://images.unsplash.com/photo-1586717791821-3f44a563eb4c?w=400&q=80',
      'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=400&q=80',
      'https://images.unsplash.com/photo-1507238691740-187a5b1d37b8?w=400&q=80',
      'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=400&q=80',
      'https://images.unsplash.com/photo-1454165833767-027508492211?w=400&q=80',
    ];

    return SizedBox(
      height: 250,
      child: Consumer<WishlistProvider>(
        builder: (context, wishlist, child) {
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: 5,
            itemBuilder: (context, index) {
              final id =
                  'demo_prod_${startIndex + index + 1}'; // Dummy but string ID
              final title = isTech
                  ? 'Asset Pack ${startIndex + index + 1}'
                  : 'UI Bundle ${startIndex + index + 1}';
              final price = 'Rs. ${(index + 1) * 1499}';
              final imageUrl = isTech
                  ? techImages[index]
                  : templateImages[index];

              return ProductCard(
                title: title,
                price: price,
                image: imageUrl,
                bgColor: const Color(0xFFF5F7FA),
                isInWishlist: wishlist.isInWishlist(id),
                onFavoriteToggle: () {
                  if (wishlist.isInWishlist(id)) {
                    wishlist.removeItem(id);
                  } else {
                    wishlist.addItem({
                      'id': id,
                      'name': title,
                      'price': (index + 1) * 1499.0,
                      'image': imageUrl,
                      'category': isTech ? 'Tech' : 'Templates',
                      'seller': 'Digital Store',
                    });
                  }
                },
                onTap: () => Navigator.pushNamed(
                  context,
                  '/product-detail',
                  arguments: {
                    'id': id,
                    'productName': title,
                    'price': price,
                    'image': imageUrl,
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFeaturedCollections() {
    final List<Map<String, String>> collections = [
      {
        'title': 'SaaS Dashboard',
        'img':
            'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=400&q=80',
      },
      {
        'title': 'Mobile Kit',
        'img':
            'https://images.unsplash.com/photo-1581291518633-83b4ebd1d83e?w=400&q=80',
      },
      {
        'title': '3D Graphics',
        'img':
            'https://images.unsplash.com/photo-1558655146-d09347e92766?w=400&q=80',
      },
      {
        'title': 'Code Scripts',
        'img':
            'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=400&q=80',
      },
    ];

    return SizedBox(
      height: 120,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final collection = collections[index];
          return GestureDetector(
            onTap: () => Navigator.pushNamed(
              context,
              '/products',
              arguments: {
                'category': collection['title'],
                'color': const Color(0xFFF43F5E),
              },
            ),
            child: Container(
              width: 140,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: NetworkImage(collection['img']!),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      const Color(0xFF0F172A).withValues(alpha: 0.7),
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    collection['title']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopCreatorsSection() {
    final List<Map<String, String>> creators = [
      {'name': 'Alex Design', 'img': 'https://i.pravatar.cc/150?img=1'},
      {'name': 'Dev Studio', 'img': 'https://i.pravatar.cc/150?img=2'},
      {'name': 'Creative Co', 'img': 'https://i.pravatar.cc/150?img=3'},
      {'name': 'UI Master', 'img': 'https://i.pravatar.cc/150?img=4'},
      {'name': 'Code Lab', 'img': 'https://i.pravatar.cc/150?img=5'},
    ];

    return SizedBox(
      height: 100,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: creators.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(creators[index]['img']!),
                ),
                const SizedBox(height: 8),
                Text(
                  creators[index]['name']!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
