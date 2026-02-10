import 'package:flutter/material.dart';
import '../widgets/product_card.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'main_layout.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _selectedFilter = 'All';
  String _selectedSort = 'Popular';
  String _selectedCategory = 'All';
  int _selectedRating = 0;
  double _maxPrice = 20000.0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, List<Map<String, dynamic>>> categoryProducts = {
    'Tech': [
      {
        'name': 'AI Chatbot Script',
        'price': 4999.0,
        'originalPrice': 8999.0,
        'rating': 4.9,
        'reviews': 342,
        'image':
            'https://images.unsplash.com/photo-1531297484001-80022131f5a1?q=80&w=2620&auto=format&fit=crop',
        'seller': 'Tech Masters',
        'isBestSeller': true,
        'isNew': false,
        'date': '2023-10-01',
      },
      {
        'name': 'Smart Home Dashboard',
        'price': 2500.0,
        'originalPrice': 4500.0,
        'rating': 4.8,
        'reviews': 287,
        'image':
            'https://images.unsplash.com/photo-1558346490-a72e53ae2d4f?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Code Hub',
        'isBestSeller': false,
        'isNew': true,
        'date': '2023-11-15',
      },
      {
        'name': 'IoT Device Manager',
        'price': 7500.0,
        'originalPrice': 12000.0,
        'rating': 4.7,
        'reviews': 198,
        'image':
            'https://images.unsplash.com/photo-1518770660439-4636190af475?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Smart Solutions',
        'isBestSeller': true,
        'isNew': false,
        'date': '2023-09-20',
      },
      {
        'name': 'Cyber Security Kit',
        'price': 12000.0,
        'originalPrice': 18000.0,
        'rating': 4.9,
        'reviews': 156,
        'image':
            'https://images.unsplash.com/photo-1550751827-4bd374c3f58b?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Security Pro',
        'isBestSeller': true,
        'isNew': true,
        'date': '2023-12-01',
      },
    ],
    'E-books': [
      {
        'name': 'Web Development 2024',
        'price': 1500.0,
        'originalPrice': 2500.0,
        'rating': 4.8,
        'reviews': 523,
        'image':
            'https://images.unsplash.com/photo-1498050108023-c5249f4df085?q=80&w=2672&auto=format&fit=crop',
        'seller': 'Tech Books',
        'isBestSeller': true,
        'isNew': true,
        'date': '2023-11-20',
      },
      {
        'name': 'Mastering UI/UX',
        'price': 2200.0,
        'originalPrice': 3500.0,
        'rating': 4.9,
        'reviews': 689,
        'image':
            'https://images.unsplash.com/photo-1586717791821-3f44a563eb4c?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Design Academy',
        'isBestSeller': true,
        'isNew': false,
        'date': '2023-08-15',
      },
      {
        'name': 'Python for Data Science',
        'price': 1800.0,
        'originalPrice': 3200.0,
        'rating': 4.7,
        'reviews': 412,
        'image':
            'https://images.unsplash.com/photo-1527471204121-096892bb6648?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Data Wiz',
        'isBestSeller': false,
        'isNew': true,
        'date': '2023-12-05',
      },
      {
        'name': 'The Art of Marketing',
        'price': 999.0,
        'originalPrice': 1500.0,
        'rating': 4.5,
        'reviews': 234,
        'image':
            'https://images.unsplash.com/photo-1533750349088-cd871a92f312?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Marketing Hub',
        'isBestSeller': false,
        'isNew': false,
        'date': '2023-10-10',
      },
    ],
    'Templates': [
      {
        'name': 'E-commerce React Template',
        'price': 4500.0,
        'originalPrice': 7500.0,
        'rating': 4.8,
        'reviews': 456,
        'image':
            'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Template Kings',
        'isBestSeller': true,
        'isNew': false,
        'date': '2023-09-05',
      },
      {
        'name': 'Agency Portfolio',
        'price': 3200.0,
        'originalPrice': 5500.0,
        'rating': 4.7,
        'reviews': 312,
        'image':
            'https://images.unsplash.com/photo-1460925895917-afdab827c52f?q=80&w=2426&auto=format&fit=crop',
        'seller': 'Web Wizards',
        'isBestSeller': false,
        'isNew': true,
        'date': '2023-12-10',
      },
      {
        'name': 'Admin Dashboard UI',
        'price': 5500.0,
        'originalPrice': 9000.0,
        'rating': 4.9,
        'reviews': 678,
        'image':
            'https://images.unsplash.com/photo-1551288049-bebda4e38f71?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Dashboard Plus',
        'isBestSeller': true,
        'isNew': false,
        'date': '2023-07-20',
      },
      {
        'name': 'SaaS Landing Page',
        'price': 2800.0,
        'originalPrice': 4500.0,
        'rating': 4.6,
        'reviews': 189,
        'image':
            'https://images.unsplash.com/photo-1481487196290-c152efe083f5?q=80&w=2662&auto=format&fit=crop',
        'seller': 'Page Pro',
        'isBestSeller': false,
        'isNew': true,
        'date': '2023-11-30',
      },
    ],
    'Graphics': [
      {
        'name': 'Modern Icon Pack',
        'price': 1200.0,
        'originalPrice': 2000.0,
        'rating': 4.9,
        'reviews': 854,
        'image':
            'https://images.unsplash.com/photo-1626785774573-4b799315345d?q=80&w=2671&auto=format&fit=crop',
        'seller': 'Iconic',
        'isBestSeller': true,
        'isNew': false,
        'date': '2023-06-15',
      },
      {
        'name': '3D Illustration Set',
        'price': 3500.0,
        'originalPrice': 5500.0,
        'rating': 4.8,
        'reviews': 421,
        'image':
            'https://images.unsplash.com/photo-1633356122544-f134324a6cee?q=80&w=2670&auto=format&fit=crop',
        'seller': 'Dimension Hub',
        'isBestSeller': true,
        'isNew': true,
        'date': '2023-12-12',
      },
    ],
  };

  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        if (args.containsKey('query')) {
          _searchQuery = args['query'] as String;
          _searchController.text = _searchQuery;
        }
        if (args.containsKey('category')) {
          _selectedCategory = args['category'] as String;
          if (_selectedCategory == 'Shopping') _selectedCategory = 'All';
        }
      }
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final Color categoryColor = args?['color'] ?? const Color(0xFFF43F5E);
    final List<Color> gradient =
        (args?['gradient'] as List?)?.cast<Color>() ??
        [const Color(0xFFF43F5E), const Color(0xFFFB923C)];

    // Flatten all products for 'All' view or searching across everything
    final List<Map<String, dynamic>> allProducts = [];
    categoryProducts.forEach((key, value) {
      for (var product in value) {
        allProducts.add({...product, 'category': key});
      }
    });

    // Determine current products based on selected category (always copy to avoid mutation)
    List<Map<String, dynamic>> currentProducts = List.from(
      (_selectedCategory == 'All')
          ? allProducts
          : (categoryProducts[_selectedCategory] ??
                categoryProducts['Tech'] ??
                []),
    );

    // Filter based on Chip selection
    if (_selectedFilter != 'All') {
      currentProducts = currentProducts.where((p) {
        if (_selectedFilter == 'Best Seller') return p['isBestSeller'] == true;
        if (_selectedFilter == 'New') return p['isNew'] == true;
        if (_selectedFilter == 'Top Rated') {
          return (p['rating'] as num).toDouble() >= 4.7;
        }
        return true;
      }).toList();
    }

    // Filter based on Rating
    if (_selectedRating > 0) {
      currentProducts = currentProducts
          .where((p) => (p['rating'] as num).toDouble() >= _selectedRating)
          .toList();
    }

    // Filter based on Price
    currentProducts = currentProducts
        .where((p) => (p['price'] as double) <= _maxPrice)
        .toList();

    // Apply Live Search Filter
    if (_searchQuery.isNotEmpty) {
      currentProducts = currentProducts
          .where(
            (p) =>
                p['name'].toString().toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                p['seller'].toString().toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
          )
          .toList();
    }

    // Apply Sorting
    currentProducts.sort((a, b) {
      if (_selectedSort == 'Price: Low to High') {
        return (a['price'] as double).compareTo(b['price'] as double);
      } else if (_selectedSort == 'Price: High to Low') {
        return (b['price'] as double).compareTo(a['price'] as double);
      } else if (_selectedSort == 'Rating') {
        return (b['rating'] as double).compareTo(a['rating'] as double);
      } else if (_selectedSort == 'Newest') {
        return (b['date'] as String).compareTo(a['date'] as String);
      } else if (_selectedSort == 'Popular') {
        // Popular = High Rating + Many Reviews
        int ratingComp = (b['rating'] as double).compareTo(
          a['rating'] as double,
        );
        if (ratingComp != 0) return ratingComp;
        return (b['reviews'] as int).compareTo(a['reviews'] as int);
      }
      return 0;
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header with gradient
            SliverToBoxAdapter(
              child: _buildHeader(_selectedCategory, gradient),
            ),

            // Filter and Sort Bar
            SliverToBoxAdapter(child: _buildFilterBar()),

            // Products Grid
            if (currentProducts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = currentProducts[index];
                    return ProductCard(
                      title: product['name'] as String,
                      price: 'Rs. ${product['price'].toInt()}',
                      image: product['image'] as String,
                      bgColor: categoryColor.withValues(alpha: 0.1),
                      isHorizontal: false,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/product-detail',
                        arguments: {
                          'productName': product['name'],
                          'price': 'Rs. ${product['price'].toInt()}',
                          'image': product['image'],
                          'rating': product['rating'].toString(),
                        },
                      ),
                    );
                  }, childCount: currentProducts.length),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String category, List<Color> gradient) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  padding: const EdgeInsets.all(12),
                ),
              ),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: () {
                  MainLayout.jumpToTab(context, 2);
                },
                icon: Consumer<CartProvider>(
                  builder: (context, cart, child) {
                    return Badge(
                      label: Text(cart.totalItems.toString()),
                      isLabelVisible: cart.totalItems > 0,
                      backgroundColor: const Color(0xFF6366F1),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.white.withValues(alpha: 0.8)),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search in $category...',
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          const SizedBox(width: 16),
          // Filter Chips
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All', Icons.apps),
                  _buildFilterChip('Best Seller', Icons.star),
                  _buildFilterChip('New', Icons.fiber_new),
                  _buildFilterChip('Top Rated', Icons.trending_up),
                ],
              ),
            ),
          ),
          // Sort Button
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: IconButton(
              onPressed: _showSortOptions,
              icon: const Icon(Icons.tune),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF43F5E).withValues(alpha: 0.1),
                foregroundColor: const Color(0xFFF43F5E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    final isSelected = _selectedFilter == label;

    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : const Color(0xFFF43F5E),
            ),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        onSelected: (selected) {
          setState(() {
            if (selected) {
              _selectedFilter = label;
            } else {
              _selectedFilter = 'All';
            }
          });
        },
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFF43F5E),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFFF43F5E),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected
                ? const Color(0xFFF43F5E)
                : const Color(0xFFCBD5E1),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 100,
            color: const Color(0xFF94A3B8),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Products Found',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new items',
            style: TextStyle(fontSize: 14, color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sort & Filter',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            _selectedCategory = 'All';
                            _selectedRating = 0;
                            _maxPrice = 20000.0;
                            _selectedSort = 'Popular';
                          });
                          setState(() {});
                        },
                        child: Text(
                          'Reset All',
                          style: TextStyle(
                            color: Colors.red[400],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sort Criteria',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        [
                          'Popular',
                          'Newest',
                          'Price: Low to High',
                          'Price: High to Low',
                          'Rating',
                        ].map((sort) {
                          final isSelected = _selectedSort == sort;
                          return GestureDetector(
                            onTap: () {
                              setModalState(() => _selectedSort = sort);
                              setState(() {});
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(
                                        0xFFF43F5E,
                                      ).withValues(alpha: 0.1)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFF43F5E)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Text(
                                sort,
                                style: TextStyle(
                                  color: isSelected
                                      ? const Color(0xFFF43F5E)
                                      : const Color(0xFF0F172A),
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Category',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: ['All', ...categoryProducts.keys].map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () {
                          setModalState(() => _selectedCategory = cat);
                          setState(() {});
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF43F5E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFF43F5E)
                                  : const Color(0xFFE2E8F0),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFF43F5E,
                                      ).withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Rating',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [5, 4, 3, 2, 1].map((star) {
                      final isSelected = _selectedRating == star;
                      return GestureDetector(
                        onTap: () {
                          setModalState(() => _selectedRating = star);
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF43F5E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFF43F5E)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '$star',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF0F172A),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.star,
                                size: 16,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFFFFB347),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Price Range',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Rs. ${_maxPrice.toInt()}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFF43F5E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFFF43F5E),
                      inactiveTrackColor: const Color(0xFFF1F5F9),
                      trackHeight: 6.0,
                      thumbColor: Colors.white,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 12.0,
                        pressedElevation: 8.0,
                      ),
                      overlayColor: const Color(
                        0xFFF43F5E,
                      ).withValues(alpha: 0.1),
                    ),
                    child: Slider(
                      value: _maxPrice,
                      min: 0,
                      max: 20000,
                      onChanged: (value) {
                        setModalState(() => _maxPrice = value);
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF43F5E),
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: const Color(
                          0xFFF43F5E,
                        ).withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Apply Filters',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
