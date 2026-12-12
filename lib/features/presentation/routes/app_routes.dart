/// Static class containing all predefined route names for app navigation.
class AppRoutes {
  static const root = '/';
  static const shellRoutes = {
    navigationBar,
    dashBoard,
    explore,
    cookTonight,
    cart,
    profile
  };
  static bool isShellRoute(String? name) => shellRoutes.contains(name);
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String signUp = '/signUp';
  static const String login = '/login';
  static const String forgot = '/forgot';
  static const String navigationBar = '/navigationBar';
  static const String dashBoard = '/dashBoard';
  static const String allProduct = '/allProduct';
  static const String productDetails = '/productDetails';
  static const String productByCategory = '/productByCategory';
  static const String explore = '/explore';
  static const String wishList = '/wishList';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderSuccess = '/orderSuccess';
  static const String profile = '/profile';
  static const String orders = '/orders';
  static const String orderDetails = '/order_details';
  static const String profileDetails = '/profileDetails';
  static const String editProfileDetails = '/editProfileDetails';
  static const String userAddress = '/userAddress';
  static const String selectAddress = '/selectAddress';
  static const String addAddress = '/addAddress';
  static const String editAddress = '/editAddress';
  static const String paymentProcessing = '/paymentProcessing';
  static const String savedCards = '/savedCards';
  static const String settings = '/settings';
  static const String help = '/help';
  static const String aboutUs = '/aboutUs';
  static const String chat = '/chat';
  static const String notifications = '/notifications';
  static const String cookTonight = '/cookTonight';
}
