// =============================================================================
// BOX BOX — Privacy Policy Screen
// =============================================================================
// Displays the privacy policy terms required for Play Store publication.
// Built with BOX BOX design patterns and typography.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'PRIVACY POLICY',
          style: GoogleFonts.titilliumWeb(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: 1.5,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.divider),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 24),
            _buildSection(
              title: '1. INTRODUCTION',
              content: 'BOX BOX ("we", "us", or "our") is a fan-centric application dedicated to motorsport enthusiasts. We respect your privacy and are committed to protecting the personal data you share with us. This Privacy Policy explains how we collect, use, and safeguard your information when you use our mobile application.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '2. INFORMATION WE COLLECT',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'We only collect information that is necessary to provide you with the services and features of BOX BOX:',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildBulletPoint(
                    'Account Credentials',
                    'When you register or sign in, we collect your email address, display name, and profile picture (if using Google Authentication). This authentication is handled securely via Firebase.',
                  ),
                  _buildBulletPoint(
                    'Device & Notification Tokens',
                    'To deliver real-time news updates and session reminders, we collect Firebase Cloud Messaging (FCM) push notification tokens unique to your device.',
                  ),
                  _buildBulletPoint(
                    'Usage Information',
                    'We collect anonymous logs about app interactions (e.g., button clicks, viewed pages) to diagnose performance issues and improve user experience.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '3. HOW WE USE YOUR INFORMATION',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your data is processed based on legitimate interest to provide a secure and functional application:',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildBulletPoint('Authentication', 'To identify you and secure your personalized app settings.'),
                  _buildBulletPoint('Push Notifications', 'To send you race countdown reminders and breaking news alerts.'),
                  _buildBulletPoint('Analytics & Optimization', 'To monitor app performance and fix crashes or bugs.'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '4. THIRD-PARTY SERVICES & CONTENT',
              content: 'BOX BOX utilizes trusted third-party SDKs and public APIs that process data in accordance with their own privacy policies. These include:\n\n'
                  '• Google Play Services\n'
                  '• Firebase Authentication (User management and login)\n'
                  '• Firebase Cloud Messaging (Notification delivery)\n'
                  '• Firebase Crashlytics (Crash reporting)\n'
                  '• Ergast / OpenF1 Developer APIs (For retrieving public sports statistics and schedules)\n'
                  '• Cloudinary / Public CDNs (For dynamically fetching driver and team imagery)\n\n'
                  'Please note that BOX BOX acts as a client that dynamically fetches sports data and assets from these public providers. We do not host, store, or own the imagery fetched from these third-party CDNs.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '5. DATA RETENTION & ACCOUNT DELETION',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'We retain your account information for as long as your account is active. You have full control over your personal data.',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildAlertBox(
                    'Want to delete your account?\n'
                    'You can request complete account and data deletion at any time by using the "Contact Us" option in the Support section of the app. Your account details and stored settings will be permanently erased from our databases within 7 business days.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '6. CHILDREN\'S PRIVACY',
              content: 'Our application does not address anyone under the age of 13. We do not knowingly collect personally identifiable information from children under 13. If we discover that a child under 13 has provided us with personal information, we immediately delete this from our servers.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '7. CHANGES TO THIS POLICY',
              content: 'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page. You are advised to review this page periodically for any modifications.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '8. CONTACT US',
              content: 'If you have any questions or suggestions regarding our Privacy Policy, do not hesitate to contact us through the "Contact Us" option under the Support section in the profile page.',
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.f1Red,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'BOX BOX OFFICIAL POLICY',
                style: GoogleFonts.titilliumWeb(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.f1Red,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'This Privacy Policy describes the rules and guidelines governing user data collection, security, and usage in BOX BOX. Please read it carefully.',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Effective Date:', style: AppTypography.bodySmall),
              Text('August 7, 2026', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, String? content, Widget? child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.titilliumWeb(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          if (content != null)
            Text(
              content,
              style: AppTypography.bodyMedium.copyWith(height: 1.5),
            ),
          ?child,
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4, right: 8),
            child: Icon(Icons.lens, size: 6, color: AppColors.f1Red),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTypography.bodyMedium.copyWith(height: 1.4),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: description),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertBox(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.f1Red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.f1Red.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.f1Red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
