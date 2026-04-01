import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../providers/home_provider.dart';
import '../widgets/chat_content.dart';
import '../widgets/custom_nav_bar.dart';
import '../widgets/home_content.dart';
import '../widgets/profile_content.dart';
import '../widgets/search_content.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ramadan_overlay.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<HomeProvider>();


    return RamadanOverlay(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            // Ambient Gradient Background (Glows - Enhanced Diffusion)
            Positioned(
              top: -150,
              right: -150,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.ambientGlow.withOpacity(
                        Theme.of(context).brightness == Brightness.dark
                            ? 0.12
                            : 0.5,
                      ),
                      AppTheme.ambientGlow.withOpacity(0),
                    ],
                    stops: const [0.2, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -150,
              left: -150,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.ambientGlow.withOpacity(
                        Theme.of(context).brightness == Brightness.dark
                            ? 0.12
                            : 0.5,
                      ),
                      AppTheme.ambientGlow.withOpacity(0),
                    ],
                    stops: const [0.2, 1.0],
                  ),
                ),
              ),
            ),
            // Dynamic Content Body with Padding
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: 65 + 20 + MediaQuery.of(context).padding.bottom + 10,
                ),
                child: _buildBody(homeProvider.selectedIndex),
              ),
            ),

            // Bottom Navigation Bar
            Positioned(
              bottom: 20 + MediaQuery.of(context).padding.bottom,
              left: 20,
              right: 20,
              child: const CustomNavBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(int selectedIndex) {
    switch (selectedIndex) {
      case 0:
        return HomeContent();
      case 1:
        return const SearchContent();
      case 2:
        return const ChatContent();
      case 3:
        return const ProfileContent();
      default:
        return HomeContent();
    }
  }
}
