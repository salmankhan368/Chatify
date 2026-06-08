import 'package:chatify/pages/chat/chatListPage.dart';
import 'package:chatify/pages/home/home_page.dart';
import 'package:chatify/pages/home/profile/profile_screen.dart';
import 'package:chatify/pages/user_list/user_list_page.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

/// PROVIDER
class NavigationProvider extends ChangeNotifier {
  int selectedIndex = 0;

  final List<Widget> screens = [UsersListPage(), ChatListPage(), ProfilePage()];

  void changeIndex(int index) {
    selectedIndex = index;
    notifyListeners();
  }
}

/// NAVIGATION MENU
class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NavigationProvider(),

      child: Consumer<NavigationProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            bottomNavigationBar: NavigationBar(
              height: 80,
              elevation: 0,

              selectedIndex: provider.selectedIndex,

              onDestinationSelected: (index) {
                provider.changeIndex(index);
              },

              destinations: const [
                NavigationDestination(
                  icon: Icon(Iconsax.profile_2user),
                  label: 'People',
                ),

                NavigationDestination(
                  icon: Icon(Iconsax.message),
                  label: 'Chat',
                ),

                // NavigationDestination(
                //   icon: Icon(Iconsax.heart),
                //   label: 'Wishlist',
                // ),
                NavigationDestination(
                  icon: Icon(Iconsax.user),
                  label: 'Profile',
                ),
              ],
            ),

            body: provider.screens[provider.selectedIndex],
          );
        },
      ),
    );
  }
}
