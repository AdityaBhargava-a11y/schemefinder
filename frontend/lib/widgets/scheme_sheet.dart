import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/scheme.dart';
import '../providers/app_provider.dart';
import 'score_badge.dart';

/// Full details view rendered inside a bottom sheet on phones and a modal dialog on desktop.
/// Includes a persistent document checklist stored per scheme ID in shared_preferences.
class SchemeDetailsContent extends StatelessWidget {
  final Scheme scheme;
  final ScrollController? scrollController;
  final bool isDialog;

  const SchemeDetailsContent({
    super.key,
    required this.scheme,
    this.scrollController,
    this.isDialog = false,
  });

  Future<void> _launchOfficialUrl(BuildContext context, AppProvider provider) async {
    final uri = Uri.tryParse(scheme.officialUrl);
    if (uri != null) {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (ok) return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.tr('url_launch_error', params: {'url': scheme.officialUrl}),
          ),
        ),
      );
    }
  }

  Future<void> _openNearbyCscCenters(BuildContext context, AppProvider provider) async {
    final stateName = provider.lastRequest?.state.trim() ?? '';
    final query = stateName.isNotEmpty
        ? 'CSC Jan Seva Kendra near $stateName'
        : 'CSC Jan Seva Kendra near me';

    final uri = Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': query},
    );

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.tr('url_launch_error', params: {'url': uri.toString()}),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final checkedDocs = provider.getCheckedDocuments(scheme.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        if (!isDialog)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        // Header bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: ScoreBadge(
                  score: scheme.matchScore,
                  label: provider.tr(
                    'match_score_label',
                    params: {'score': '${scheme.matchScore}'},
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: provider.tr('close_btn'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Scrollable details body
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                scheme.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                scheme.summary,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: isDark ? Colors.grey[200] : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 20),

              // Why you qualify
              if (scheme.whyYouQualify.isNotEmpty) ...[
                _SectionHeading(
                  icon: Icons.check_circle_outline_rounded,
                  title: provider.tr('why_you_qualify'),
                ),
                const SizedBox(height: 8),
                ...scheme.whyYouQualify.map(
                  (item) => _BulletItem(text: item, highlight: true),
                ),
                const SizedBox(height: 18),
              ],

              // Benefits
              if (scheme.benefits.isNotEmpty) ...[
                _SectionHeading(
                  icon: Icons.volunteer_activism_rounded,
                  title: provider.tr('benefits_heading'),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    scheme.benefits,
                    style: const TextStyle(fontSize: 15, height: 1.45),
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // Eligibility list
              if (scheme.eligibility.isNotEmpty) ...[
                _SectionHeading(
                  icon: Icons.rule_rounded,
                  title: provider.tr('eligibility_criteria'),
                ),
                const SizedBox(height: 8),
                ...scheme.eligibility.map((item) => _BulletItem(text: item)),
                const SizedBox(height: 18),
              ],

              // Required Documents Tickable Checklist (persisted in shared_preferences)
              if (scheme.documentsRequired.isNotEmpty) ...[
                _SectionHeading(
                  icon: Icons.checklist_rounded,
                  title: provider.tr('documents_checklist'),
                ),
                const SizedBox(height: 4),
                Text(
                  provider.tr('documents_saved_hint'),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                ...scheme.documentsRequired.map((doc) {
                  final isChecked = checkedDocs.contains(doc);
                  return CheckboxListTile(
                    value: isChecked,
                    onChanged: (_) => provider.toggleDocumentTick(scheme.id, doc),
                    title: Text(
                      doc,
                      style: TextStyle(
                        fontSize: 15,
                        decoration: isChecked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: false,
                  );
                }),
                const SizedBox(height: 16),
              ],

              // Metadata box: source domain, official badge, last verified
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          scheme.isOfficialSource
                              ? Icons.verified_user_rounded
                              : Icons.warning_amber_rounded,
                          size: 18,
                          color: scheme.isOfficialSource
                              ? Colors.green.shade700
                              : Colors.orange.shade800,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            scheme.isOfficialSource
                                ? provider.tr('official_source_badge')
                                : provider.tr('unverified_source_badge'),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.isOfficialSource
                                  ? (isDark
                                      ? Colors.green.shade300
                                      : Colors.green.shade800)
                                  : (isDark
                                      ? Colors.orange.shade300
                                      : Colors.orange.shade900),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${provider.tr('source_domain_label')} ${scheme.sourceDomain}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    if (scheme.lastVerified.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${provider.tr('last_verified_label')} ${scheme.lastVerified}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Apply button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _launchOfficialUrl(context, provider),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(provider.tr('apply_official_btn')),
                ),
              ),
              const SizedBox(height: 10),

              // Nearby CSC / Jan Seva Kendra button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openNearbyCscCenters(context, provider),
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(provider.tr('find_csc_btn')),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                provider.tr('find_csc_subtitle'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeading({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  final bool highlight;

  const _BulletItem({required this.text, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(
              highlight ? Icons.check_circle_rounded : Icons.circle,
              size: highlight ? 18 : 8,
              color: highlight
                  ? Colors.green.shade600
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}