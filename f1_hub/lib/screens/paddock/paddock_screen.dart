// =============================================================================
// BOX BOX — Paddock Screen
// =============================================================================
// Dashboard for interactive fan features (Radio Generator, Reaction Game, Wallpapers).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/banner_ad_widget.dart';
import 'team_radio_screen.dart';
import 'reaction_test_screen.dart';
import 'wallpapers_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class PaddockScreen extends StatelessWidget {
  const PaddockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INTERACTIVE HUB',
                      style: AppTypography.labelMedium.copyWith(
                        letterSpacing: 2.0,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'PADDOCK',
                      style: AppTypography.displayMedium.copyWith(fontSize: 32),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Unlock your inner race engineer, test your start line speed, or customize your device.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Navigation Grid — SliverList so we can inject a banner ad between tiles
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Card 1 — Team Radio
                  _buildMenuCard(
                    context,
                    title: 'TEAM RADIO',
                    subtitle: 'Custom radio message generator',
                    description: 'Simulate official F1 team radio graphics and overlay cards.',
                    icon: Icons.podcasts,
                    gradientColors: [const Color(0xFF1E1010), const Color(0xFF0F0707)],
                    accentColor: AppColors.f1Red,
                    screen: const TeamRadioScreen(),
                  ),
                  const SizedBox(height: 16),

                  // Card 2 — Reaction Game
                  _buildMenuCard(
                    context,
                    title: 'START REACTION',
                    subtitle: 'F1 gantry lights reaction game',
                    description: 'Test your start line speed against F1 driver reaction speeds.',
                    icon: Icons.timer,
                    gradientColors: [const Color(0xFF1A1A05), const Color(0xFF0F0F03)],
                    accentColor: AppColors.racingGold,
                    screen: const ReactionTestScreen(),
                  ),
                  const SizedBox(height: 16),

                  // --- BANNER AD between tiles 2 & 3 ---
                  const Center(child: BannerAdWidget()),
                  const SizedBox(height: 16),

                  // Card 3 — Wallpapers
                  _buildMenuCard(
                    context,
                    title: 'F1 WALLPAPERS',
                    subtitle: 'Curated high-res wallpaper gallery',
                    description: 'Download and browse stunning high-quality racing wallpapers.',
                    icon: Icons.wallpaper,
                    gradientColors: [const Color(0xFF051C1A), const Color(0xFF030F0E)],
                    accentColor: AppColors.tealAccent,
                    screen: const WallpapersScreen(),
                  ),
                  const SizedBox(height: 16),

                  // Card 4 — Chat with Fans
                  _buildMenuCard(
                    context,
                    title: 'CHAT WITH FANS',
                    subtitle: 'Join the community',
                    description: 'Connect with other F1 fans in our official WhatsApp community.',
                    icon: Icons.chat_bubble_outline,
                    gradientColors: [const Color(0xFF071C0F), const Color(0xFF040E07)],
                    accentColor: const Color(0xFF25D366),
                    url: 'https://chat.whatsapp.com/KcUlGGAfQZy2DpBUVVOAEh',
                  ),
                ]),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 32),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required List<Color> gradientColors,
    required Color accentColor,
    Widget? screen,
    String? url,
  }) {
    return GestureDetector(
      onTap: () async {
        if (url != null) {
          final uri = Uri.parse(url);
          try {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } catch (e) {
            debugPrint('Could not launch url: $e');
          }
        } else if (screen != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderHighlight, width: 1),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Background subtle icon decoration
            Positioned(
              right: -20,
              bottom: -20,
              child: Opacity(
                opacity: 0.05,
                child: Icon(
                  icon,
                  size: 140,
                  color: Colors.white,
                ),
              ),
            ),
            // Accent left border
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                color: accentColor,
              ),
            ),
            // Card Content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: accentColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        subtitle.toUpperCase(),
                        style: GoogleFonts.titilliumWeb(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: GoogleFonts.titilliumWeb(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            // Go Icon
            Positioned(
              right: 16,
              top: 16,
              child: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.textTertiary.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
