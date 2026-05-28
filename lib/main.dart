import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_routes.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'services/product_service.dart';
import 'services/order_service.dart';
import 'services/address_service.dart';
import 'services/wishlist_service.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/address_provider.dart';
import 'providers/wishlist_provider.dart';
import 'providers/user_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/search/search_screen.dart';
import 'screens/product/product_listing_screen.dart';
import 'screens/product/product_details_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/checkout/checkout_screen.dart';
import 'screens/checkout/order_confirmed_screen.dart';
import 'screens/orders/order_history_screen.dart';
import 'screens/orders/track_order_screen.dart';
import 'screens/wishlist/wishlist_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/feedback/feedback_screen.dart';
import 'screens/help/help_support_screen.dart';
import 'screens/categories/women_screen.dart';
import 'screens/categories/men_screen.dart';
import 'screens/categories/kids_screen.dart';
import 'screens/categories/footwear_screen.dart';
import 'screens/categories/bags_screen.dart';
import 'screens/categories/jewellery_screen.dart';
import 'screens/profile/personal_details_screen.dart';
import 'screens/address/addresses_screen.dart';
import 'screens/address/add_address_screen.dart';
import 'screens/payment/payment_details_screen.dart';
import 'screens/orders/order_details_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const TrendNestApp());
}

class TrendNestApp extends StatelessWidget {
  const TrendNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authService: AuthService(),
            userService: UserService(),
          ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(
            service: ProductService(),
          ),
        ),
        ChangeNotifierProvider<CartProvider>(
          create: (_) => CartProvider(),
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => OrderProvider(
            service: OrderService(),
          ),
        ),
        ChangeNotifierProvider<AddressProvider>(
          create: (_) => AddressProvider(
            service: AddressService(),
          ),
        ),
        ChangeNotifierProvider<WishlistProvider>(
          create: (_) => WishlistProvider(
            service: WishlistService(),
          ),
        ),
        ChangeNotifierProvider<UserProvider>(
          create: (_) => UserProvider(
            service: UserService(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'TrendNest',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.background,
          primaryColor: AppColors.primary,
          textTheme: GoogleFonts.poppinsTextTheme(),
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            titleTextStyle: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (context) => const SplashScreen(),
          AppRoutes.onboarding: (context) => const OnboardingScreen(),
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.register: (context) => const RegisterScreen(),
          AppRoutes.home: (context) => const HomeScreen(),
          AppRoutes.search: (context) => const SearchScreen(),
          AppRoutes.productListing: (context) => const ProductListingScreen(),
          AppRoutes.productDetails: (context) => const ProductDetailsScreen(),
          AppRoutes.cart: (context) => const CartScreen(),
          AppRoutes.checkout: (context) => const CheckoutScreen(),
          AppRoutes.orderConfirmed: (context) => const OrderConfirmedScreen(),
          AppRoutes.orderHistory: (context) => const OrderHistoryScreen(),
          AppRoutes.trackOrder: (context) => const TrackOrderScreen(),
          AppRoutes.wishlist: (context) => const WishlistScreen(),
          AppRoutes.profile: (context) => const ProfileScreen(),
          AppRoutes.notifications: (context) => const NotificationsScreen(),
          AppRoutes.settings: (context) => const SettingsScreen(),
          AppRoutes.feedback: (context) => const FeedbackScreen(),
          AppRoutes.helpSupport: (context) => const HelpSupportScreen(),
          AppRoutes.categoryWomen: (context) => const WomenScreen(),
          AppRoutes.categoryMen: (context) => const MenScreen(),
          AppRoutes.categoryKids: (context) => const KidsScreen(),
          AppRoutes.categoryFootwear: (context) => const FootwearScreen(),
          AppRoutes.categoryBags: (context) => const BagsScreen(),
          AppRoutes.categoryJewellery: (context) => const JewelleryScreen(),
          AppRoutes.personalDetails: (context) => const PersonalDetailsScreen(),
          AppRoutes.addresses: (context) => const AddressesScreen(),
          AppRoutes.addAddress: (context) => const AddAddressScreen(),
          AppRoutes.paymentDetails: (context) => const PaymentDetailsScreen(),
          AppRoutes.orderDetails: (context) => const OrderDetailsScreen(),
        },
      ),
    );
  }
}
