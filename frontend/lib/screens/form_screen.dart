import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../models/search_request.dart';
import '../providers/app_provider.dart';
import '../translations.dart';
import '../widgets/app_header.dart';

/// Screen 2: Eligibility Form with validated inputs, responsive 2-column desktop grid,
/// and animated voice waveform + live partial transcript feedback for hi_IN and en_IN.
class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _gender = 'female';
  String _maritalStatus = 'single';
  String _state = 'Rajasthan';
  String _residenceArea = 'urban';
  String _education = 'graduate';
  String _incomeRange = '1-2.5L';
  String _bplStatus = 'none';
  String _category = 'OBC';
  String _occupation = 'student';
  bool _disability = false;

  // Speech-to-text + pulse/waveform animation state
  final SpeechToText _speech = SpeechToText();
  late final AnimationController _pulseController;
  bool _speechAvailable = false;
  bool _isListening = false;
  String _activeLocale = 'hi_IN';
  String _baseDescription = '';
  String _livePartialWords = '';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Pre-fill from last saved search if available
    final prev = context.read<AppProvider>().lastRequest;
    if (prev != null) {
      _ageController.text = prev.age.toString();
      _gender = prev.gender;
      _maritalStatus = prev.maritalStatus;
      if (AppTranslations.indianStatesAndUTs.contains(prev.state)) {
        _state = prev.state;
      }
      _residenceArea = prev.residenceArea;
      _education = prev.education;
      _incomeRange = prev.incomeRange;
      _bplStatus = prev.bplStatus;
      _category = prev.category;
      _occupation = prev.occupation;
      _disability = prev.disability;
      _descriptionController.text = prev.description;
    }
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            _stopListeningVisuals();
          }
        },
        onError: (_) {
          if (mounted) {
            _stopListeningVisuals();
          }
        },
      );
      if (mounted) {
        setState(() => _speechAvailable = available);
      }
    } catch (_) {
      // Gracefully hide mic on unsupported desktop environments
      if (mounted) {
        setState(() => _speechAvailable = false);
      }
    }
  }

  void _startListeningVisuals(String localeId, String baseText) {
    _pulseController.repeat(reverse: true);
    setState(() {
      _isListening = true;
      _activeLocale = localeId;
      _baseDescription = baseText;
      _livePartialWords = '';
    });
  }

  void _stopListeningVisuals() {
    _pulseController.stop();
    _pulseController.reset();
    if (mounted) {
      setState(() {
        _isListening = false;
        _livePartialWords = '';
      });
    }
  }

  Future<void> _toggleListening(String localeId) async {
    final provider = context.read<AppProvider>();

    if (_isListening) {
      await _speech.stop();
      _stopListeningVisuals();
      return;
    }

    try {
      final existingText = _descriptionController.text.trim();
      _startListeningVisuals(localeId, existingText);

      await _speech.listen(
        listenOptions: SpeechListenOptions(
          partialResults: true,
          localeId: localeId,
        ),
        onResult: (result) {
          if (!mounted) return;
          final spoken = result.recognizedWords.trim();
          final merged = _baseDescription.isEmpty
              ? spoken
              : (spoken.isEmpty ? _baseDescription : '$_baseDescription $spoken');

          setState(() {
            _livePartialWords = spoken;
            _descriptionController.text = merged;
            _descriptionController.selection = TextSelection.fromPosition(
              TextPosition(offset: _descriptionController.text.length),
            );
          });

          if (result.finalResult) {
            _baseDescription = merged;
          }
        },
      );
    } catch (_) {
      _stopListeningVisuals();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.tr('mic_denied'))),
        );
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    _ageController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isListening) {
      _speech.stop();
      _stopListeningVisuals();
    }
    final provider = context.read<AppProvider>();

    final request = SearchRequest(
      age: int.parse(_ageController.text.trim()),
      gender: _gender,
      state: _state,
      education: _education,
      incomeRange: _incomeRange,
      category: _category,
      occupation: _occupation,
      disability: _disability,
      maritalStatus: _maritalStatus,
      residenceArea: _residenceArea,
      bplStatus: _bplStatus,
      description: _descriptionController.text.trim(),
      language: provider.language,
    );

    provider.submitSearch(request);
  }

  Widget _buildMicButton({
    required AppProvider provider,
    required String localeId,
    required String idleLabelKey,
    required IconData idleIcon,
  }) {
    final isThisActive = _isListening && _activeLocale == localeId;
    final isOtherActive = _isListening && _activeLocale != localeId;
    final label = isThisActive
        ? provider.tr('mic_listening')
        : provider.tr(idleLabelKey);

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulseValue = isThisActive ? _pulseController.value : 0.0;
        final scale = isThisActive ? 1.0 + (pulseValue * 0.04) : 1.0;
        final glowAlpha = ((0.18 + pulseValue * 0.24) * 255).round();

        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: isOtherActive ? 0.55 : 1.0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: isThisActive
                    ? [
                        BoxShadow(
                          color: Colors.red.withAlpha(glowAlpha),
                          blurRadius: 12 + (pulseValue * 8),
                          spreadRadius: 1 + (pulseValue * 2),
                        ),
                      ]
                    : null,
              ),
              child: isThisActive
                  ? ElevatedButton.icon(
                      onPressed: () => _toggleListening(localeId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.stop_circle_rounded),
                      label: Text(label),
                    )
                  : OutlinedButton.icon(
                      onPressed: () => _toggleListening(localeId),
                      icon: Icon(idleIcon),
                      label: Text(label),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLiveSpeechPanel(AppProvider provider) {
    if (!_isListening && _livePartialWords.isEmpty) {
      return const SizedBox.shrink();
    }

    final isHindiLocale = _activeLocale == 'hi_IN';
    final statusText = isHindiLocale
        ? (provider.language == 'hi'
            ? 'लाइव हिंदी आवाज़ पहचानी जा रही है...'
            : 'Listening live in Hindi (hi_IN)...')
        : (provider.language == 'hi'
            ? 'लाइव अंग्रेज़ी आवाज़ पहचानी जा रही है...'
            : 'Listening live in English (en_IN)...');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _VoiceWaveformBars(animation: _pulseController),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.red.shade700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _toggleListening(_activeLocale),
                icon: const Icon(Icons.stop_rounded, size: 18),
                label: Text(provider.tr('close_btn')),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 120),
            child: Text(
              _livePartialWords.isNotEmpty
                  ? '“$_livePartialWords”'
                  : (provider.language == 'hi'
                      ? 'बोलना शुरू करें...'
                      : 'Start speaking now...'),
              key: ValueKey(_livePartialWords),
              style: TextStyle(
                fontSize: 14,
                fontStyle: _livePartialWords.isEmpty
                    ? FontStyle.italic
                    : FontStyle.normal,
                fontWeight: _livePartialWords.isNotEmpty
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppHeader(
        showBackButton: true,
        onBack: provider.goToHome,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          provider.tr('form_title'),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          provider.tr('form_subtitle'),
                          style: const TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 22),

                        // Responsive 2-column layout on desktop (>= 650px), 1-column on mobile
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 650;
                            final fieldWidth = isWide
                                ? (constraints.maxWidth - 16) / 2
                                : constraints.maxWidth;

                            return Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                // 1. Age (1-100 validated)
                                SizedBox(
                                  width: fieldWidth,
                                  child: TextFormField(
                                    controller: _ageController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: InputDecoration(
                                      labelText: provider.tr('age_label'),
                                      hintText: provider.tr('age_hint'),
                                      prefixIcon: const Icon(Icons.cake_outlined),
                                    ),
                                    validator: (value) {
                                      final age = int.tryParse(value?.trim() ?? '');
                                      if (age == null || age < 1 || age > 100) {
                                        return provider.tr('age_error');
                                      }
                                      return null;
                                    },
                                  ),
                                ),

                                // 2. Gender
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _gender,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('gender_label'),
                                      prefixIcon: const Icon(Icons.person_outline_rounded),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'male',
                                        child: Text(provider.tr('gender_male')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'female',
                                        child: Text(provider.tr('gender_female')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'other',
                                        child: Text(provider.tr('gender_other')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'prefer_not_to_say',
                                        child: Text(provider.tr('gender_prefer_not')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _gender = val);
                                    },
                                  ),
                                ),

                                // 3. Marital Status
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _maritalStatus,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('marital_label'),
                                      prefixIcon: const Icon(Icons.favorite_border_rounded),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'single',
                                        child: Text(provider.tr('marital_single')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'married',
                                        child: Text(provider.tr('marital_married')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'widowed',
                                        child: Text(provider.tr('marital_widowed')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'divorced',
                                        child: Text(provider.tr('marital_divorced')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _maritalStatus = val);
                                    },
                                  ),
                                ),

                                // 4. Indian State / UT
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _state,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('state_label'),
                                      prefixIcon: const Icon(Icons.location_on_outlined),
                                    ),
                                    items: AppTranslations.indianStatesAndUTs
                                        .map(
                                          (st) => DropdownMenuItem(
                                            value: st,
                                            child: Text(
                                              st,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _state = val);
                                    },
                                  ),
                                ),

                                // 5. Area of Residence (Rural / Urban)
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _residenceArea,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('area_label'),
                                      prefixIcon: const Icon(Icons.holiday_village_outlined),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'rural',
                                        child: Text(provider.tr('area_rural')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'urban',
                                        child: Text(provider.tr('area_urban')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _residenceArea = val);
                                    },
                                  ),
                                ),

                                // 6. Education
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _education,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('education_label'),
                                      prefixIcon: const Icon(Icons.school_outlined),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'below_10th',
                                        child: Text(provider.tr('edu_below_10')),
                                      ),
                                      DropdownMenuItem(
                                        value: '10th_pass',
                                        child: Text(provider.tr('edu_10th')),
                                      ),
                                      DropdownMenuItem(
                                        value: '12th_pass',
                                        child: Text(provider.tr('edu_12th')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'graduate',
                                        child: Text(provider.tr('edu_graduate')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'postgraduate',
                                        child: Text(provider.tr('edu_postgraduate')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'diploma_iti',
                                        child: Text(provider.tr('edu_diploma')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _education = val);
                                    },
                                  ),
                                ),

                                // 7. Annual family income range
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _incomeRange,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('income_label'),
                                      prefixIcon: const Icon(Icons.currency_rupee_rounded),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'below_1L',
                                        child: Text(provider.tr('inc_below_1')),
                                      ),
                                      DropdownMenuItem(
                                        value: '1-2.5L',
                                        child: Text(provider.tr('inc_1_2_5')),
                                      ),
                                      DropdownMenuItem(
                                        value: '2.5-5L',
                                        child: Text(provider.tr('inc_2_5_5')),
                                      ),
                                      DropdownMenuItem(
                                        value: '5-8L',
                                        child: Text(provider.tr('inc_5_8')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'above_8L',
                                        child: Text(provider.tr('inc_above_8')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _incomeRange = val);
                                    },
                                  ),
                                ),

                                // 8. Ration Card / BPL Status
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _bplStatus,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('bpl_label'),
                                      prefixIcon: const Icon(Icons.badge_outlined),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'bpl',
                                        child: Text(provider.tr('bpl_yes')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'apl',
                                        child: Text(provider.tr('bpl_apl')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'none',
                                        child: Text(provider.tr('bpl_none')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _bplStatus = val);
                                    },
                                  ),
                                ),

                                // 9. Social Category
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _category,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('category_label'),
                                      prefixIcon: const Icon(Icons.groups_outlined),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'General',
                                        child: Text(provider.tr('cat_general')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'OBC',
                                        child: Text(provider.tr('cat_obc')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'SC',
                                        child: Text(provider.tr('cat_sc')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'ST',
                                        child: Text(provider.tr('cat_st')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'EWS',
                                        child: Text(provider.tr('cat_ews')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _category = val);
                                    },
                                  ),
                                ),

                                // 10. Occupation
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _occupation,
                                    decoration: InputDecoration(
                                      labelText: provider.tr('occupation_label'),
                                      prefixIcon: const Icon(Icons.work_outline_rounded),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'student',
                                        child: Text(provider.tr('occ_student')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'farmer',
                                        child: Text(provider.tr('occ_farmer')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'unemployed',
                                        child: Text(provider.tr('occ_unemployed')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'self_employed',
                                        child: Text(provider.tr('occ_self_employed')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'salaried',
                                        child: Text(provider.tr('occ_salaried')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'homemaker',
                                        child: Text(provider.tr('occ_homemaker')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'senior_citizen',
                                        child: Text(provider.tr('occ_senior')),
                                      ),
                                      DropdownMenuItem(
                                        value: 'entrepreneur',
                                        child: Text(provider.tr('occ_entrepreneur')),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _occupation = val);
                                    },
                                  ),
                                ),

                                // 11. Disability Switch
                                SizedBox(
                                  width: fieldWidth,
                                  child: SwitchListTile(
                                    value: _disability,
                                    onChanged: (val) => setState(() => _disability = val),
                                    title: Text(
                                      provider.tr('disability_label'),
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Text(
                                      provider.tr('disability_subtitle'),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: BorderSide(color: Colors.grey.shade400),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 18),

                        // 12. Free-text Situation Description + Animated Speech-to-Text Mic Controls
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: provider.tr('description_label'),
                            hintText: provider.tr('description_hint'),
                            alignLabelWithHint: true,
                            suffixIcon: _isListening
                                ? IconButton(
                                    tooltip: provider.tr('mic_listening'),
                                    onPressed: () => _toggleListening(_activeLocale),
                                    icon: const Icon(
                                      Icons.graphic_eq_rounded,
                                      color: Colors.red,
                                    ),
                                  )
                                : null,
                          ),
                        ),

                        // Voice input buttons (hidden gracefully if speech is unavailable)
                        if (_speechAvailable) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _buildMicButton(
                                provider: provider,
                                localeId: 'hi_IN',
                                idleLabelKey: 'mic_listen_hi',
                                idleIcon: Icons.mic_rounded,
                              ),
                              _buildMicButton(
                                provider: provider,
                                localeId: 'en_IN',
                                idleLabelKey: 'mic_listen_en',
                                idleIcon: Icons.mic_none_rounded,
                              ),
                            ],
                          ),
                          _buildLiveSpeechPanel(provider),
                        ],
                        const SizedBox(height: 24),

                        // Submit Button
                        ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.search_rounded),
                          label: Text(provider.tr('find_schemes_btn')),
                        ),
                      ],
                    ),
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

/// Compact 4-bar animated waveform driven by the parent mic pulse controller.
class _VoiceWaveformBars extends StatelessWidget {
  final Animation<double> animation;

  const _VoiceWaveformBars({required this.animation});

  static const List<double> _phaseOffsets = [0.0, 0.35, 0.7, 0.2];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(_phaseOffsets.length, (index) {
            final wave = (math.sin(
                      (animation.value * math.pi * 2) + _phaseOffsets[index],
                    ) +
                    1) /
                2;
            final barHeight = 6.0 + (wave * 14.0);

            return Container(
              width: 4,
              height: barHeight,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        );
      },
    );
  }
}