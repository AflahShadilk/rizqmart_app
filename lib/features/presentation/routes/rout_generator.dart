import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_bloc.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/entities/main/saved_card_entity.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/pages/auth/forgot_password.dart';
import 'package:rizqmart/features/presentation/pages/auth/login_page.dart';
import 'package:rizqmart/features/presentation/pages/auth/sign_up_page.dart';
import 'package:rizqmart/features/presentation/pages/main/address/address_display_page.dart';
import 'package:rizqmart/features/presentation/pages/main/address/add_edit_address_page.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/chat_page.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/checkout_page.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/notifications_page.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/see_all_page.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/product_by_category_page.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/navigation_bar.dart';
import 'package:rizqmart/features/presentation/pages/main/order/orders_page.dart';
import 'package:rizqmart/features/presentation/pages/main/order/order_details_page.dart';
import 'package:rizqmart/features/presentation/pages/main/order/success_page.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/payment_processing_page.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/view_details_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/edit_user_details_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/show_details_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/payment/saved_cards_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/settings_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/help_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/about_us_page.dart';
import 'package:rizqmart/features/presentation/pages/main/wishlist/wish_list_page.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/splash_screen.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/welcome1.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/common/not_found_page.dart';

class RouteGenerator {
  static List<Route<dynamic>> initialRoutes(String name) =>
      [onGenerate(RouteSettings(name: name))];

  static Route<dynamic> onGenerate(RouteSettings settings) {
    final args = settings.arguments;
    Route<dynamic> page(WidgetBuilder builder) =>
        MaterialPageRoute(settings: settings, builder: builder);
    Route<dynamic> error() => page((_) => const NotFoundPage());

    switch (settings.name) {
      case AppRoutes.root:
      case AppRoutes.splash:
        return page((_) => const SplashScreen());
      case AppRoutes.welcome:
        return page((_) => const WelcomeFlow());
      case AppRoutes.login:
        return page((_) => const LoginPage());
      case AppRoutes.signUp:
        return page((_) => const SignUpPage());
      case AppRoutes.forgot:
        return page((_) => const ForgotPassword());
      case AppRoutes.navigationBar:
        final index = args ?? NavigationCubit.home;
        if (index is! int || index < 0 || index >= NavigationCubit.tabCount) {
          return error();
        }
        return page((_) => NavigationBarPage(initialIndex: index));
      case AppRoutes.dashBoard:
        return page((_) => const NavigationBarPage());
      case AppRoutes.explore:
        return page((_) =>
            const NavigationBarPage(initialIndex: NavigationCubit.explore));
      case AppRoutes.cookTonight:
        return page(
            (_) => const NavigationBarPage(initialIndex: NavigationCubit.ai));
      case AppRoutes.cart:
        return page(
            (_) => const NavigationBarPage(initialIndex: NavigationCubit.cart));
      case AppRoutes.profile:
        return page((_) =>
            const NavigationBarPage(initialIndex: NavigationCubit.account));
      case AppRoutes.wishList:
        return page((_) => const FavoritePage());
      case AppRoutes.allProduct:
        if (args is! List<ProductEntities>) {
          return error();
        }
        return page((_) => AllProductsPage(products: args));
      case AppRoutes.productDetails:
        if (args is! Map) {
          return error();
        }
        final product = args['product'];
        final variant = args['variantIndex'] ?? 0;
        if (product is! ShowProductEntities ||
            variant is! int ||
            variant < 0 ||
            variant >= product.variantDetails.length) {
          return error();
        }
        return page(
            (_) => ProductDetailsPage(product: product, variantIndex: variant));
      case AppRoutes.productByCategory:
        if (args is! String || args.trim().isEmpty) {
          return error();
        }
        return page((_) => BlocProvider(
            create: (_) => sl<ExploreBloc>(),
            child: ProductByCategoryPage(categoryName: args)));
      case AppRoutes.profileDetails:
      case AppRoutes.editProfileDetails:
        if (args is! UserProfileBloc || args.isClosed) {
          return error();
        }
        return settings.name == AppRoutes.profileDetails
            ? page((_) => ShowDetailsPage(profileBloc: args))
            : page((_) => EditUserDetailsPage(profileBloc: args));
      case AppRoutes.checkout:
        return page((_) => const CheckoutPage());
      case AppRoutes.userAddress:
      case AppRoutes.selectAddress:
        final userId = args is Map ? args['userId'] : args;
        final selectedId = args is Map ? args['selectedAddressId'] : null;
        if (userId is! String ||
            userId.trim().isEmpty ||
            (selectedId != null && selectedId is! String)) {
          return error();
        }
        return page((_) => AddressDisplayPage(
            userId: userId,
            initialSelectedId: selectedId as String?,
            isSelecting: settings.name == AppRoutes.selectAddress));
      case AppRoutes.addAddress:
        if (args is! String || args.trim().isEmpty) {
          return error();
        }
        return page((_) => AddEditAddressPage(userId: args));
      case AppRoutes.editAddress:
        if (args is! Map) {
          return error();
        }
        final userId = args['userId'];
        final address = args['address'];
        if (userId is! String ||
            userId.trim().isEmpty ||
            address is! AddressEntities) {
          return error();
        }
        return page(
            (_) => AddEditAddressPage(userId: userId, address: address));
      case AppRoutes.paymentProcessing:
        if (args is! Map) {
          return error();
        }
        final order = args['order'];
        final method = args['paymentMethod'];
        final card = args['savedCard'];
        if (order is! OrderEntities ||
            method is! String ||
            !const {'cod', 'stripe', 'wallet', 'saved_card'}.contains(method) ||
            (card != null && card is! SavedCardEntity) ||
            (method == 'saved_card' && card is! SavedCardEntity)) {
          return error();
        }
        return page((_) => PaymentProcessingPage(
            order: order,
            paymentMethod: method,
            savedCard: card as SavedCardEntity?));
      case AppRoutes.orderSuccess:
        if (args == null) return page((_) => const SuccessPage());
        if (args is! List<CartEntities>) {
          return error();
        }
        return page((_) => SuccessPage(items: args));
      case AppRoutes.orderDetails:
        if (args is! OrderEntities) {
          return error();
        }
        return page((_) => OrderDetailsPage(order: args));
      case AppRoutes.chat:
        if (args is! Map) {
          return error();
        }
        final orderId = args['orderId'];
        final displayId = args['orderDisplayId'];
        final partner = args['deliveryPartnerName'];
        if (orderId is! String ||
            orderId.trim().isEmpty ||
            displayId is! String ||
            partner is! String ||
            !const [
              'productId',
              'productName',
              'productImage',
              'sellerId',
              'orderStatus'
            ].every((key) => args[key] == null || args[key] is String)) {
          return error();
        }
        return page((_) => ChatPage(
              orderId: orderId,
              orderDisplayId: displayId,
              deliveryPartnerName: partner,
              productId: args['productId'] as String?,
              productName: args['productName'] as String?,
              productImage: args['productImage'] as String?,
              sellerId: args['sellerId'] as String?,
              orderStatus: args['orderStatus'] as String? ?? 'active',
            ));
      case AppRoutes.orders:
        return page((_) => const OrdersPage());
      case AppRoutes.savedCards:
        return page((_) => const SavedCardsPage());
      case AppRoutes.settings:
        return page((_) => const SettingsPage());
      case AppRoutes.help:
        return page((_) => const HelpPage());
      case AppRoutes.aboutUs:
        return page((_) => const AboutUsPage());
      case AppRoutes.notifications:
        return page((_) => const NotificationsPage());
      default:
        return error();
    }
  }
}
