import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme.dart';
import '../widgets/app_header.dart';

/// Screen 3: Animated step-by-step AI agent progress indicator,
/// plus a friendly cold-start notice if the backend takes >8 seconds.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  int _activeStep = 0;
  Timer? _stepTimer;

  static const List<String> _stepKeys = [
    'loading_step_1',
    'loading_step_2',
    'loading_step_3',
    'loading_step_4',
  ];

  @override
  void initState() {
    super.initState();
    _stepTimer = Timer.periodic(const Duration(milliseconds: 900), (timer) {
      if (!mounted) return;
      if (_activeStep < _stepKeys.length - 1) {
        setState(() => _activeStep++);
      }
    });
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: const AppHeader(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 56,
                        height: 56,
                        child: CircularProgressIndicator(strokeWidth: 5),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        provider.tr('loading_title'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 4 Animated Steps
                      ...List.generate(_stepKeys.length, (index) {
                        final isDone = index < _activeStep;
                        final isCurrent = index == _activeStep;

                        return AnimatedOpacity(
                          duration: const Duration(milliseconds: 350),
                          opacity: index <= _activeStep ? 1.0 : 0.4,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                if (isDone)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.green.shade600,
                                    size: 24,
                                  )
                                else if (isCurrent)
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.8,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.radio_button_unchecked_rounded,
                                    size: 24,
                                    color: Colors.grey,
                                  ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    provider.tr(_stepKeys[index]),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isCurrent
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      // Cold-start backend notice shown after 8 seconds
                      if (provider.isServerWakingUp) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.saffronAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.saffronAccent.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.cloud_sync_rounded,
                                color: AppTheme.saffronAccent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  provider.tr('server_waking_notice'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}