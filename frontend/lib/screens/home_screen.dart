import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme.dart';
import '../widgets/app_header.dart';

/// Screen 1: Home / Hero screen with clear value proposition,
/// big CTA button, 3 trust pillars, and persistent disclaimer.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final savedCount = provider.searchResponse?.schemes.length ?? 0;

    return Scaffold(
      appBar: const AppHeader(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.saffronAccent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              provider.tr('hero_badge'),
                              style: const TextStyle(
                                color: AppTheme.saffronAccent,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            provider.tr('hero_headline'),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            provider.tr('hero_subtitle'),
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 26),

                          // Primary CTA button (min 48px height for accessibility)
                          Wrap(
                            spacing: 14,
                            runSpacing: 12,
                            children: [
                              ElevatedButton.icon(
                                onPressed: provider.goToForm,
                                icon: const Icon(Icons.arrow_forward_rounded),
                                label: Text(provider.tr('check_eligibility_btn')),
                              ),
                              if (savedCount > 0)
                                OutlinedButton.icon(
                                  onPressed: provider.goToSavedResults,
                                  icon: const Icon(Icons.history_rounded),
                                  label: Text(
                                    provider.tr(
                                      'view_saved_results_btn',
                                      params: {'count': '$savedCount'},
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 3 Trust Points (Responsive: 3 columns on desktop, stacked on mobile)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 700;
                      final cards = [
                        _TrustCard(
                          icon: Icons.verified_user_rounded,
                          title: provider.tr('trust_1_title'),
                          description: provider.tr('trust_1_desc'),
                        ),
                        _TrustCard(
                          icon: Icons.volunteer_activism_rounded,
                          title: provider.tr('trust_2_title'),
                          description: provider.tr('trust_2_desc'),
                        ),
                        _TrustCard(
                          icon: Icons.translate_rounded,
                          title: provider.tr('trust_3_title'),
                          description: provider.tr('trust_3_desc'),
                        ),
                      ];

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: cards[0]),
                            const SizedBox(width: 14),
                            Expanded(child: cards[1]),
                            const SizedBox(width: 14),
                            Expanded(child: cards[2]),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          cards[0],
                          const SizedBox(height: 12),
                          cards[1],
                          const SizedBox(height: 12),
                          cards[2],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Persistent Disclaimer
                  _DisclaimerBanner(text: provider.tr('persistent_disclaimer')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _TrustCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _DisclaimerBanner extends StatelessWidget {
  final String text;
  const _DisclaimerBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}