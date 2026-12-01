import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/scheme.dart';
import '../providers/app_provider.dart';
import '../theme.dart';
import 'score_badge.dart';
import 'scheme_sheet.dart';

/// Displays a single scheme summary card with Central/State badge, match score,
/// 2-line summary, color-coded deadline, source trust badge, and action buttons.
class SchemeCard extends StatelessWidget {
  final Scheme scheme;

  const SchemeCard({super.key, required this.scheme});

  Future<void> _openOfficialSite(BuildContext context, AppProvider provider) async {
    final uri = Uri.tryParse(scheme.officialUrl);
    if (uri == null) {
      _showUrlError(context, provider);
      return;
    }
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        _showUrlError(context, provider);
      }
    } catch (_) {
      if (context.mounted) {
        _showUrlError(context, provider);
      }
    }
  }

  void _showUrlError(BuildContext context, AppProvider provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          provider.tr('url_launch_error', params: {'url': scheme.officialUrl}),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 760) {
      // Desktop / wide tablet: centered modal dialog
      showDialog(
        context: context,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680, maxHeight: 760),
            child: SchemeDetailsContent(scheme: scheme, isDialog: true),
          ),
        ),
      );
    } else {
      // Mobile: draggable modal bottom sheet
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => DraggableScrollableSheet(
          initialChildSize: 0.88,
          minChildSize: 0.5,
          maxChildSize: 0.96,
          expand: false,
          builder: (ctx, scrollController) => SchemeDetailsContent(
            scheme: scheme,
            scrollController: scrollController,
            isDialog: false,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrgent = scheme.isDeadlineUrgent;
    final hasDeadline = scheme.deadline != null && scheme.deadline!.trim().isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top badges row: Central/State + Category + Match Score
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LevelBadge(level: scheme.level),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        scheme.category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                ScoreBadge(
                  score: scheme.matchScore,
                  label: provider.tr(
                    'match_score_label',
                    params: {'score': '${scheme.matchScore}'},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Scheme Name
            Text(
              scheme.name,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),

            // 2-line plain-language summary
            Text(
              scheme.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                color: isDark ? Colors.grey[300] : const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 14),

            // Deadline & Source Trust Row
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Deadline pill (Red if within 15 days; neutral if null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: 18,
                      color: isUrgent
                          ? Colors.red.shade700
                          : (isDark ? Colors.grey[400] : Colors.grey[700]),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasDeadline
                          ? '${provider.tr('deadline_prefix')} ${scheme.deadline}'
                          : provider.tr('no_fixed_deadline'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isUrgent ? FontWeight.w700 : FontWeight.w600,
                        color: isUrgent
                            ? (isDark ? Colors.red.shade300 : Colors.red.shade700)
                            : (isDark ? Colors.grey[300] : const Color(0xFF334155)),
                      ),
                    ),
                    if (isUrgent) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          provider.tr('urgent_deadline_tag'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                // Source verification badge (.gov.in / .nic.in vs unverified)
                _SourceBadge(
                  isOfficial: scheme.isOfficialSource,
                  label: scheme.isOfficialSource
                      ? provider.tr('official_source_badge')
                      : provider.tr('unverified_source_badge'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action Buttons: "View details" + "Apply on official site"
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openDetails(context),
                  icon: const Icon(Icons.info_outline_rounded, size: 19),
                  label: Text(provider.tr('view_details_btn')),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openOfficialSite(context, provider),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(provider.tr('apply_official_btn')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final String level;
  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    final isCentral = level.toLowerCase() == 'central';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isCentral
            ? AppTheme.primaryBlue
            : AppTheme.saffronAccent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        level,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  final bool isOfficial;
  final String label;

  const _SourceBadge({
    required this.isOfficial,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isOfficial
        ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
        : (isDark ? const Color(0xFF7C2D12) : const Color(0xFFFFF7ED));
    final fgColor = isOfficial
        ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : (isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOfficial ? Icons.shield_rounded : Icons.warning_amber_rounded,
            size: 15,
            color: fgColor,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}