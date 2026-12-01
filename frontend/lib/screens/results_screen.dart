import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/scheme.dart';
import '../providers/app_provider.dart';
import '../widgets/app_header.dart';
import '../widgets/filter_bar.dart';
import '../widgets/scheme_card.dart';

/// Screen 4: Displays matched schemes, category & Central/State filters,
/// sorting, share summary button, error/empty states, and persistent disclaimer.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  Future<void> _shareResults(AppProvider provider, List<Scheme> schemes) async {
    final buffer = StringBuffer();
    buffer.writeln(provider.tr('share_header'));
    buffer.writeln();

    for (int i = 0; i < schemes.length; i++) {
      final s = schemes[i];
      buffer.writeln('${i + 1}. ${s.name} (${s.matchScore}% match)');
      buffer.writeln('   ${s.benefits}');
      buffer.writeln('   Apply: ${s.officialUrl}');
      buffer.writeln();
    }

    buffer.writeln(provider.tr('share_footer'));
    await Share.share(buffer.toString());
  }

  String _listSignature(AppProvider provider, List<Scheme> schemes) {
    final ids = schemes.map((s) => '${s.id}:${s.matchScore}').join(',');
    return '${provider.selectedLevel ?? 'all'}|${provider.selectedCategory ?? 'all'}|${provider.sortOption.name}|$ids';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final error = provider.errorMessage;
    final response = provider.searchResponse;
    final totalSchemes = response?.schemes.length ?? 0;
    final visibleSchemes = provider.filteredSchemes;
    final listKeyValue = _listSignature(provider, visibleSchemes);

    return Scaffold(
      appBar: AppHeader(
        showBackButton: true,
        onBack: provider.goToForm,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: error != null
                ? _ErrorView(
                    message: error,
                    onRetry: provider.retryLastSearch,
                    onEdit: provider.goToForm,
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Summary Header + Share & Edit buttons
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              provider.tr(
                                                'results_summary',
                                                params: {'count': '$totalSchemes'},
                                              ),
                                              style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          _BouncyCountPill(
                                            count: visibleSchemes.length,
                                          ),
                                        ],
                                      ),
                                      if (visibleSchemes.length != totalSchemes) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          provider.tr(
                                            'results_filtered_summary',
                                            params: {
                                              'shown': '${visibleSchemes.length}',
                                              'total': '$totalSchemes',
                                            },
                                          ),
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ],
                                  ),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    children: [
                                      _SpringActionButton(
                                        child: OutlinedButton.icon(
                                          onPressed: provider.goToForm,
                                          icon: const Icon(Icons.edit_rounded, size: 18),
                                          label: Text(provider.tr('new_search_btn')),
                                        ),
                                      ),
                                      if (visibleSchemes.isNotEmpty)
                                        _SpringActionButton(
                                          child: ElevatedButton.icon(
                                            onPressed: () =>
                                                _shareResults(provider, visibleSchemes),
                                            icon: const Icon(Icons.share_rounded, size: 18),
                                            label: Text(provider.tr('share_btn')),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Divider(height: 1),
                              const SizedBox(height: 14),
                              const FilterBar(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Empty State vs Staggered Scheme Cards
                      if (visibleSchemes.isEmpty)
                        _EmptyView(
                          key: ValueKey('empty_$listKeyValue'),
                          onResetFilters: provider.resetFilters,
                          onEditForm: provider.goToForm,
                        )
                      else
                        ...List.generate(
                          visibleSchemes.length,
                          (index) {
                            final scheme = visibleSchemes[index];
                            return Padding(
                              key: ValueKey('${listKeyValue}_${scheme.id}'),
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _StaggeredSchemeEntry(
                                index: index,
                                child: SchemeCard(scheme: scheme),
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 8),

                      // Persistent Disclaimer
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                provider.tr('persistent_disclaimer'),
                                style: const TextStyle(fontSize: 13, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Staggers each card's slide + fade + gentle spring entrance when results or filters update.
class _StaggeredSchemeEntry extends StatefulWidget {
  final int index;
  final Widget child;

  const _StaggeredSchemeEntry({
    required this.index,
    required this.child,
  });

  @override
  State<_StaggeredSchemeEntry> createState() => _StaggeredSchemeEntryState();
}

class _StaggeredSchemeEntryState extends State<_StaggeredSchemeEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    final springCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(springCurve);

    _scale = Tween<double>(
      begin: 0.975,
      end: 1.0,
    ).animate(springCurve);

    final delayMs = (widget.index.clamp(0, 8)) * 45;
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(
          scale: _scale,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Springy pill showing how many schemes match current filters.
class _BouncyCountPill extends StatelessWidget {
  final int count;

  const _BouncyCountPill({required this.count});

  @override
  Widget build(BuildContext context) {
    final schemeColor = Theme.of(context).colorScheme;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.7, end: 1.0).animate(animation),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(count),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: schemeColor.primaryContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '$count',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: schemeColor.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

/// Adds a tactile spring press response to top action buttons.
class _SpringActionButton extends StatefulWidget {
  final Widget child;

  const _SpringActionButton({required this.child});

  @override
  State<_SpringActionButton> createState() => _SpringActionButtonState();
}

class _SpringActionButtonState extends State<_SpringActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onEdit;

  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 54, color: Colors.red.shade600),
              const SizedBox(height: 16),
              Text(
                provider.tr('error_title'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 1.45),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(provider.tr('try_again_btn')),
                  ),
                  OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_rounded),
                    label: Text(provider.tr('edit_details_btn')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onResetFilters;
  final VoidCallback onEditForm;

  const _EmptyView({
    super.key,
    required this.onResetFilters,
    required this.onEditForm,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, size: 54, color: Colors.grey),
            const SizedBox(height: 14),
            Text(
              provider.tr('empty_title'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              provider.tr('empty_subtitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: onResetFilters,
                  child: Text(provider.tr('clear_filters_btn')),
                ),
                OutlinedButton(
                  onPressed: onEditForm,
                  child: Text(provider.tr('edit_details_btn')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}