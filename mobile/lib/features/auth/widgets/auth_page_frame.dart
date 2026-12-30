import 'package:flutter/material.dart';

import '../auth_helpers.dart';

/// Khung giao diện dùng chung: header cam và thẻ nội dung màu trắng.
class AuthPageFrame extends StatelessWidget {
  const AuthPageFrame({
    super.key,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.sectionTitle,
    required this.sectionSubtitle,
    required this.child,
    required this.footerPrompt,
    required this.footerActionLabel,
    required this.onFooterAction,
  });

  final String headerTitle;
  final String headerSubtitle;
  final String sectionTitle;
  final String sectionSubtitle;
  final Widget child;
  final String footerPrompt;
  final String footerActionLabel;
  final VoidCallback onFooterAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Stack(
                children: [
                  Container(
                    height: 270,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AuthColors.orangeLight,
                          Color(0xFFFFA33D),
                          AuthColors.orange,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 205),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 22),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x18000000),
                            blurRadius: 18,
                            offset: Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sectionTitle,
                            style: const TextStyle(
                              color: AuthColors.text,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sectionSubtitle,
                            style: const TextStyle(
                              color: AuthColors.secondaryText,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 24),
                          child,
                          const SizedBox(height: 18),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  footerPrompt,
                                  style: const TextStyle(
                                    color: AuthColors.secondaryText,
                                  ),
                                ),
                                TextButton(
                                  onPressed: onFooterAction,
                                  child: Text(
                                    footerActionLabel,
                                    style: const TextStyle(
                                      color: AuthColors.orange,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 24,
                    left: 24,
                    right: 24,
                    child: _AuthHeaderContent(
                      title: headerTitle,
                      subtitle: headerSubtitle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthHeaderContent extends StatelessWidget {
  const _AuthHeaderContent({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'BOOK STORE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuthColors.text,
                      fontSize: 27,
                      height: 1.12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF53351C),
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
