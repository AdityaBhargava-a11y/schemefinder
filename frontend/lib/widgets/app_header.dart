import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../providers/app_provider.dart';
import '../theme.dart';

/// Top navigation bar with "SchemeFinder" text logo, Demo badge when USE_MOCK=true,
/// accessible font size switcher (A- / A+), and English / Hindi language toggle button.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final VoidCallback? onBack;

  const AppHeader({
    super.key,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scalePercent = (provider.fontScale * 100).round();
    final isWideAppBar = MediaQuery.sizeOf(context).width >= 600;

    return AppBar(
      toolbarHeight: 64,
      elevation: 0,
      scrolledUnderElevation: 2,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: provider.tr('back_btn'),
              onPressed: onBack ?? provider.goToHome,
            )
          : null,
      title: InkWell(
        onTap: provider.goToHome,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                provider.tr('app_name'),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.primary,
                  letterSpacing: -0.3,
                ),
              ),
              if (useMock && isWideAppBar) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.saffronAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.saffronAccent.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    provider.tr('mock_badge'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.saffronAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: provider.tr('font_decrease_semantics'),
                child: IconButton(
                  onPressed:
                      provider.canDecreaseFont ? provider.decreaseFontScale : null,
                  tooltip: provider.tr('font_decrease_semantics'),
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: const Text(
                    'A-',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              ),
              if (isWideAppBar)
                InkWell(
                  onTap: provider.resetFontScale,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Text(
                      provider.tr(
                        'font_scale_label',
                        params: {'percent': '$scalePercent'},
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Semantics(
                button: true,
                label: provider.tr('font_increase_semantics'),
                child: IconButton(
                  onPressed:
                      provider.canIncreaseFont ? provider.increaseFontScale : null,
                  tooltip: provider.tr('font_increase_semantics'),
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: const Text(
                    'A+',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Semantics(
                button: true,
                label: provider.tr('lang_toggle_semantics'),
                child: OutlinedButton.icon(
                  onPressed: provider.toggleLanguage,
                  icon: const Icon(Icons.translate_rounded, size: 18),
                  label: Text(provider.tr('lang_toggle_label')),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}