import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_state.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/search_helper/search_bar.dart';
import 'widgets/notification_button.dart';

class TopBarItems extends StatefulWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final FirebaseAuth? auth;
  const TopBarItems(
      {super.key,
      required this.searchController,
      required this.onSearch,
      this.auth});
  @override
  State<TopBarItems> createState() => _TopBarItemsState();
}

class _TopBarItemsState extends State<TopBarItems> {
  AddressEntities? _address;
  String? _location;
  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;
  void _readAddresses(AddressState state) {
    if (state is AddressesLoadedState) {
      _address ??=
          state.addresses.where((address) => address.isDefault).firstOrNull;
    }
    if (state is LocationLoadedState) _location = state.addressName;
  }

  @override
  void initState() {
    super.initState();
    _readAddresses(context.read<AddressBloc>().state);
  }

  Future<void> _chooseAddress() async {
    final user = _auth.currentUser;
    if (user == null) {
      AppNavigation.showSignIn(context);
      return;
    }
    final action = await showModalBottomSheet<String>(
        context: context,
        useSafeArea: true,
        builder: (sheetContext) => SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Delivery location',
                      style: Theme.of(context).textTheme.titleLarge)),
              ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Choose a saved address'),
                  onTap: () => Navigator.pop(sheetContext, 'saved')),
              ListTile(
                  leading: const Icon(Icons.my_location_outlined),
                  title: const Text('Use current location'),
                  subtitle: const Text('Location permission may be requested.'),
                  onTap: () => Navigator.pop(sheetContext, 'location')),
              TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Cancel')),
            ])));
    if (!mounted) return;
    if (action == 'saved') {
      final address = await Navigator.pushNamed(
          context, AppRoutes.selectAddress,
          arguments: user.uid);
      if (mounted && address is AddressEntities) {
        setState(() {
          _address = address;
          _location = null;
        });
      }
    } else if (action == 'location') {
      context.read<AddressBloc>().add(GetCurrentLocationEvent());
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AddressBloc, AddressState>(listener: (context, state) {
        if (state is AddressesLoadedState || state is LocationLoadedState) {
          setState(() => _readAddresses(state));
        }
        if (state is AddressErrorState &&
            context.read<NavigationCubit>().state == NavigationCubit.home &&
            (ModalRoute.of(context)?.isCurrent ?? false)) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      }, builder: (context, state) {
        final theme = Theme.of(context);
        final text = _location ??
            (_address == null
                ? 'Choose a delivery location'
                : '${_address!.label} · ${_address!.address1}, ${_address!.city} ${_address!.pincode}');
        return SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Image.asset('assets/icons_and_images/appIcon.png',
                          width: 32, height: 32, excludeFromSemantics: true),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text('Rizq Mart',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800))),
                      IconButton(
                          tooltip: 'Wishlist',
                          onPressed: () {
                            if (_auth.currentUser == null) {
                              AppNavigation.showSignIn(context);
                              return;
                            }
                            Navigator.pushNamed(context, AppRoutes.wishList);
                          },
                          icon: const Icon(Icons.favorite_border_rounded)),
                      const NotificationButton(),
                      _auth.currentUser == null
                          ? const LoginButton()
                          : ProfileButton(auth: _auth),
                    ]),
                    Tooltip(
                        message: text,
                        child: InkWell(
                            onTap: _chooseAddress,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 4),
                                child: Row(children: [
                                  Icon(Icons.location_on_rounded,
                                      size: 20,
                                      color: theme.colorScheme.primary),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text.rich(
                                        TextSpan(children: [
                                          TextSpan(
                                              text: 'Deliver to ',
                                              style: TextStyle(
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant)),
                                          TextSpan(
                                              text:
                                                  state is LocationLoadingState
                                                      ? 'Finding your location…'
                                                      : text,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                        ]),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium),
                                  ),
                                  Icon(Icons.keyboard_arrow_down_rounded,
                                      color: theme.colorScheme.primary),
                                ])))),
                    const SizedBox(height: 4),
                    SearchField(
                        controller: widget.searchController,
                        onChanged: widget.onSearch,
                        hint: 'Search groceries, brands or categories',
                        padding: EdgeInsets.zero),
                  ]),
            ));
      });
}

class ProfileButton extends StatelessWidget {
  final FirebaseAuth? auth;
  const ProfileButton({super.key, this.auth});
  @override
  Widget build(BuildContext context) => IconButton(
      tooltip: 'Account',
      onPressed: () => AppNavigation.openTab(context, NavigationCubit.account),
      icon: const Icon(Icons.person_outline));
}

class LoginButton extends StatelessWidget {
  const LoginButton({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
      tooltip: 'Sign in',
      onPressed: () => AppNavigation.showSignIn(context),
      icon: const Icon(Icons.login));
}
