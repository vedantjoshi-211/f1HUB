// =============================================================================
// BOX BOX — Terms & Conditions Screen
// =============================================================================
// Displays terms of use and trademark disclaimers required for Play Store.
// Built with BOX BOX design patterns and typography.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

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
          'TERMS & CONDITIONS',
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
              title: '1. ACCEPTANCE OF TERMS',
              content: 'By downloading, installing, or using BOX BOX, you agree to be bound by these Terms and Conditions. If you do not agree to these terms, please immediately uninstall the application and discontinue any use of our services.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '2. INTELLECTUAL PROPERTY & DISCLAIMER',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BOX BOX is an UNOFFICIAL, community-driven fan application. This app is not associated in any way with the Formula 1 companies, FOM, or any racing teams.',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildAlertBox(
                    'IMPORTANT IP NOTICE:\n'
                    'F1, FORMULA ONE, FORMULA 1, FIA FORMULA ONE WORLD CHAMPIONSHIP, GRAND PRIX, and related marks are trademarks of Formula One Licensing B.V. and the Fédération Internationale de l\'Automobile (FIA).\n\n'
                    'All copyright, logos, team names, driver names, race schedules, and news assets belong to their respective trademark and copyright holders. No infringement is intended.\n\n'
                    'Note on Assets: BOX BOX does not bundle or host copyrighted images within its application package. Any team or driver imagery displayed is dynamically fetched from third-party APIs and public content delivery networks (CDNs) strictly for editorial, informational, and fan-reporting purposes under Fair Use principles.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '3. USER ACCOUNTS & SECURITY',
              content: 'You must maintain the confidentiality of your credentials (such as email/Google Sign-In) used to access BOX BOX. You are solely responsible for all activities occurring under your account. We reserve the right to suspend or terminate accounts that violate our community standards or engage in disruptive behavior.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '4. SERVICE AVAILABILITY & WARRANTY',
              content: 'BOX BOX retrieves sports statistics, news feed highlights, and schedules from public data feeds. While we strive to present accurate, up-to-date information, the application is provided "as is" and "as available". We do not guarantee uninterrupted access, real-time accuracy, or error-free updates.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '5. USER CONDUCT & ACCEPTABLE USE',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'When interacting with the app or sending feedback, you agree not to:',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildBulletPoint('Abuse the Service', 'Reverse engineer, exploit, or scrape application APIs and data.'),
                  _buildBulletPoint('Falsify Identity', 'Create accounts with malicious intent or impersonate others.'),
                  _buildBulletPoint('Harmful Activity', 'Attempt to bypass any security layers or access other users\' data.'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '6. LIMITATION OF LIABILITY',
              content: 'To the maximum extent permitted by law, BOX BOX, its developers, and contributors shall not be liable for any direct, indirect, incidental, or consequential damages resulting from your use of, or inability to use, the application.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '7. CHANGES TO THESE TERMS',
              content: 'We reserve the right to update or modify these Terms & Conditions at any time. Any changes will be posted immediately on this screen. Your continued use of the app after modifications constitutes your acceptance of the updated terms.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: '8. CONTACT INFORMATION',
              content: 'If you have any questions, bug reports, or legal inquiries regarding these terms, please contact us through the "Contact Us" option under the Support section in the profile page.',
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
                'BOX BOX SERVICE AGREEMENT',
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
            'Welcome to BOX BOX. These Terms & Conditions outline the rules, rights, and responsibilities associated with using our fan application.',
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
          const Icon(Icons.warning_amber_rounded, color: AppColors.f1Red, size: 20),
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
