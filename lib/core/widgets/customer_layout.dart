import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'bottom_nav.dart';
/// Layout wrapper for customer screens with bottom navbar
/// 
/// Wraps screens and adds a bottom navbar. The child screen should have its own Scaffold.
/// The navbar will be displayed at the bottom, and the Scaffold's body will be inset
/// from the bottom to avoid overlapping with the navbar.
class CustomerLayout extends StatelessWidget {
  final Widget child;
  final bool showNavbar;

  const CustomerLayout({
    super.key,
    required this.child,
    this.showNavbar = true,
  });

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final navbarHeight = showNavbar ? 90.0 : 0.0;

    return Stack(
      children: [
        // Add padding to bottom to make room for navbar
        Padding(
          padding: EdgeInsets.only(bottom: navbarHeight),
          child: child,
        ),
        // Navbar at bottom
         if (showNavbar)
           Positioned(
             bottom: 0,
             left: 0,
             right: 0,
             child: SizedBox(
               height: navbarHeight,
               child:
               BottomNavBar(
                 currentRoute: currentRoute,
                 isAdmin: false,
               ),
             ),
           ),
      ],
    );
  }
}

