import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:motareb/core/theme/app_theme.dart';
import 'package:motareb/core/extensions/loc_extension.dart';
import 'package:flutter/gestures.dart';
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.loc.privacyPolicy,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildSectionCard(
              context,
              title: context.loc.privacyPolicyTitle,
              icon: Icons.payments_outlined,
              content: context.loc.privacyPolicyContent,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _buildSectionCard(
              context,
              title: context.loc.websiteTitle,
              icon: Icons.language,
              content: context.loc.websiteContent,
              isDark: isDark,
              onTap: () async {
                const url = 'https://5lek-oraeb.vercel.app/';
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url));
                }
              },
            ),
            const SizedBox(height: 20),
            _buildSectionCard(
              context,
              title: context.loc.chatPolicyTitle,
              icon: Icons.chat_bubble_outline,
              content: context.loc.chatPolicyContent,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _buildSectionCard(
              context,
              title: context.loc.refundPolicyTitle,
              icon: Icons.assignment_return_outlined,
              content: context.loc.refundPolicyContent,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _buildSectionCard(
              context,
              title: context.loc.contactInfoTitle,
              icon: Icons.contact_support_outlined,
              content: context.loc.contactInfoContent,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _buildSectionCard(
              context,
              title: context.loc.businessAddressTitle,
              icon: Icons.business_outlined,
              content: context.loc.businessAddressContent,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _buildSectionCard(
              context,
              title: context.loc.aboutAppTitle,
              icon: Icons.info_outline,
              content: context.loc.aboutAppContent,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String content,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: const Color(0xFF008695).withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF39BB5E).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          color: const Color(0xFF39BB5E),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _buildContentText(content, isDark, context),
          ],
        ),
      ),
    );
  }

  Widget _buildContentText(String content, bool isDark, BuildContext context) {
    final style = GoogleFonts.cairo(
      fontSize: 14,
      height: 1.8,
      color: isDark ? Colors.grey[300] : Colors.grey[700],
    );
    final linkStyle = GoogleFonts.cairo(
      fontSize: 14,
      height: 1.8,
      color: const Color(0xFF008695),
      fontWeight: FontWeight.bold,
      decoration: TextDecoration.underline,
      decorationColor: const Color(0xFF008695),
    );

    if (!content.contains('01129455770') && !content.contains('khalekqoraeb@gmail.com')) {
      return Text(content, style: style, textAlign: TextAlign.justify);
    }

    final spans = <TextSpan>[];
    String temp = content;

    void extractLink(String link, String url) {
      if (!temp.contains(link)) return;
      final parts = temp.split(link);
      if (parts[0].isNotEmpty) {
        spans.add(TextSpan(text: parts[0], style: style));
      }
      spans.add(TextSpan(
        text: link,
        style: linkStyle,
        recognizer: TapGestureRecognizer()
          ..onTap = () async {
            final uri = Uri.parse(url);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
      ));
      temp = parts.sublist(1).join(link);
    }

    // Extract email then phone
    extractLink('khalekqoraeb@gmail.com', 'mailto:khalekqoraeb@gmail.com');
    extractLink('01129455770', 'tel:01129455770');

    if (temp.isNotEmpty) {
      spans.add(TextSpan(text: temp, style: style));
    }

    return RichText(
      textAlign: TextAlign.justify,
      text: TextSpan(children: spans),
    );
  }
}
