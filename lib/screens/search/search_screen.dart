import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/bottom_nav_bar.dart';
import '../../core/widgets/product_image.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  List<Product> _searchResults = [];
  bool _isSearching = false;

  final List<Map<String, dynamic>> _categories = const [
    {
      "name": "Women",
      "color": Color(0xFFFFD5D5),
      "route": AppRoutes.categoryWomen,
      "image": "assets/images/categories/search_women.png",
    },
    {
      "name": "Men",
      "color": Color(0xFFD5E8FF),
      "route": AppRoutes.categoryMen,
      "image": "assets/images/categories/search2.png",
    },
    {
      "name": "Kids",
      "color": Color(0xFFFFF3D5),
      "route": AppRoutes.categoryKids,
      "image": "assets/images/categories/search_kids.png",
    },
    {
      "name": "Footwear",
      "color": Color(0xFFD5FFE8),
      "route": AppRoutes.categoryFootwear,
      "image": "assets/images/categories/search_footwear.png",
    },
    {
      "name": "Bags",
      "color": Color(0xFFF0D5FF),
      "route": AppRoutes.categoryBags,
      "image": "assets/images/categories/search_bags.png",
    },
    {
      "name": "Jewellery",
      "color": Color(0xFFFFEDD5),
      "route": AppRoutes.categoryJewellery,
      "image": "assets/images/categories/search_jwell.png",
    },
  ];

  final List<Map<String, dynamic>> _brands = const [
    {"name": "Nike", "letter": "N"},
    {"name": "Gucci", "letter": "G"},
    {"name": "Adidas", "letter": "A"},
    {"name": "Prada", "letter": "P"},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }
    final allProducts = context.read<ProductProvider>().products;
    setState(() {
      _searchResults = allProducts.where((p) =>
        p.name.toLowerCase().contains(query) ||
        p.brand.toLowerCase().contains(query)
      ).toList();
      _isSearching = true;
    });
  }

  void _onTagTapped(String tag) {
    _searchController.text = tag;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: tag.length),
    );
    _searchFocus.requestFocus();
  }

  List<String> _getTrendingTags(List<Product> products) {
    final names = products.map((p) => p.name).where((n) => n.isNotEmpty).toSet().toList();
    names.shuffle();
    return names.take(10).toList();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final allProducts = productProvider.products;
    final trendingTags = _getTrendingTags(allProducts);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      bottomNavigationBar: const TrendNestBottomNavBar(currentIndex: 1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 4, bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.menu, size: 24, color: Color(0xFF1A1A1A)),
                  Text(
                    "TrendNest",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 24,
                    color: Color(0xFF1A1A1A),
                  ),
                ],
              ),
            ),

            Text(
              "Discover",
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 22, color: Color(0xFF888888)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocus,
                      decoration: InputDecoration(
                        hintText: "Search for products, brands...",
                        hintStyle: GoogleFonts.inter(
                          fontSize: 14,
                          color: const Color(0xFFBBBBBB),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          _searchResults = [];
                          _isSearching = false;
                        });
                      },
                      child: const Icon(Icons.clear, size: 20, color: Color(0xFF888888)),
                    )
                  else
                    const Icon(
                      Icons.mic_outlined,
                      size: 22,
                      color: AppColors.accent,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (!_isSearching) ...[
              Text(
                "Trending Searches",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              productProvider.isLoading
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text("Loading products...",
                          style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
                    )
                  : trendingTags.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text("No products available",
                              style: GoogleFonts.inter(fontSize: 13, color: Color(0xFF888888))),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: trendingTags.map((tag) => _buildChip(tag)).toList(),
                        ),
              const SizedBox(height: 24),

              Text(
                "Browse Categories",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.8,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: _categories
                    .map((cat) => _buildCategoryCard(context, cat))
                    .toList(),
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Popular Brands",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    "View All",
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _brands
                      .map((brand) => _buildBrandItem(brand))
                      .toList(),
                ),
              ),
              const SizedBox(height: 24),

              Container(
                height: 130,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.primary,
                  image: const DecorationImage(
                    image: AssetImage('assets/images/banners/banner1.png'),
                    fit: BoxFit.cover,
                    opacity: 0.45,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "EDITOR'S PICK",
                        style: GoogleFonts.inter(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Modern Essentials",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Curated styles & more",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Explore Now →",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            if (_isSearching) ...[
              Text(
                _searchResults.isEmpty
                    ? "No results found"
                    : "${_searchResults.length} result${_searchResults.length == 1 ? '' : 's'} found",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _searchResults.isEmpty
                  ? SizedBox(
                      height: 200,
                      child: Center(
                        child: Text("Try a different search term",
                            style: GoogleFonts.inter(fontSize: 14, color: Color(0xFF888888))),
                      ),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: _searchResults.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.54,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 12,
                      ),
                      itemBuilder: (context, index) {
                        return _buildProductCard(context, _searchResults[index]);
                      },
                    ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label) {
    return GestureDetector(
      onTap: () => _onTagTapped(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF555555),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, Map<String, dynamic> cat) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, cat["route"]),
      child: Container(
        decoration: BoxDecoration(
          color: cat["color"],
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 80,
              child: Image.asset(
                cat["image"],
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            ),
            Positioned(
              bottom: 10,
              left: 10,
              child: Text(
                cat["name"],
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandItem(Map<String, dynamic> brand) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Color(0xFFF5F5F5),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                brand["letter"],
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            brand["name"],
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          Text(
            "120+ Items",
            style: GoogleFonts.inter(
              fontSize: 10,
              color: const Color(0xFF888888),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.productDetails, arguments: product.id),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: ProductImage(
                    imagePath: product.image,
                    height: 195,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    fallbackColor: Color(product.color),
                  ),
                ),
                if (product.badge != null)
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: product.isSoldOut ? const Color(0xFF9E9E9E) : const Color(0xFFFF6B6B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(product.badge!,
                          style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.26), shape: BoxShape.circle),
                    child: Icon(
                      product.isWishlisted ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: product.isWishlisted ? const Color(0xFFFF6B6B) : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.brand,
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF888888))),
                  const SizedBox(height: 2),
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.formattedPrice,
                              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                          if (product.formattedOldPrice != null)
                            Text(product.formattedOldPrice!,
                                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888), decoration: TextDecoration.lineThrough)),
                        ],
                      ),
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: product.isSoldOut ? const Color(0xFFE0E0E0) : const Color(0xFF2C2C54),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.add, size: 18,
                            color: product.isSoldOut ? const Color(0xFF888888) : Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}