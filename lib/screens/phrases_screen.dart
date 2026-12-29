import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/country.dart';
import '../services/translation_service.dart';
import '../theme/app_theme.dart';

class PhrasesScreen extends StatefulWidget {
  final Country country;

  const PhrasesScreen({super.key, required this.country});

  @override
  State<PhrasesScreen> createState() => _PhrasesScreenState();
}

class _PhrasesScreenState extends State<PhrasesScreen> {
  static const Map<String, String> _ttsLocales = {
    'japan': 'ja-JP',
    'italy': 'it-IT',
    'turkiye': 'tr-TR',
    'korea': 'ko-KR',
    'china': 'zh-CN',
    'france': 'fr-FR',
    'morocco': 'ar-MA',
    'spain': 'es-ES',
    'brazil': 'pt-BR',
    'pakistan': 'ur-PK',
    'thailand': 'th-TH',
    'india': 'hi-IN',
    'indonesia': 'id-ID',
    'vietnam': 'vi-VN',
    'egypt': 'ar-EG',
    'south_africa': 'en-ZA',
    'uae': 'ar-AE',
    'greece': 'el-GR',
    'uk': 'en-GB',
    'germany': 'de-DE',
    'switzerland': 'de-CH',
    'portugal': 'pt-PT',
    'mexico': 'es-MX',
    'peru': 'es-PE',
    'australia': 'en-AU',
  };

  final FlutterTts _tts = FlutterTts();
  final TextEditingController _translateCtrl = TextEditingController();
  PhraseCategory? _selectedCategory;
  int _speakingIndex = -1;
  bool _isSpeakingTranslation = false;
  bool _isTranslating = false;
  String _sourceLang = 'auto';
  late String _targetLang;
  late String _targetLangName;
  String _detectedLang = '';
  String _translatedText = '';
  String _translateError = '';

  static const List<String> _quickSamples = [
    'Where is the hotel?',
    'How much is this?',
    'Thank you so much!',
    'I love this food!',
  ];

  @override
  void initState() {
    super.initState();
    final target = TranslationService.targetForCountry(widget.country.id);
    _targetLang = target.code;
    _targetLangName = target.name;
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      _tts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            _speakingIndex = -1;
            _isSpeakingTranslation = false;
          });
        }
      });
      _tts.setCancelHandler(() {
        if (mounted) {
          setState(() {
            _speakingIndex = -1;
            _isSpeakingTranslation = false;
          });
        }
      });
      _tts.setErrorHandler((_) {
        if (mounted) {
          setState(() {
            _speakingIndex = -1;
            _isSpeakingTranslation = false;
          });
        }
      });
    } catch (_) {
      // Device may lack TTS engine; handled gracefully when speaking.
    }
  }

  @override
  void dispose() {
    _tts.stop();
    _translateCtrl.dispose();
    super.dispose();
  }

  Future<void> _runTranslate() async {
    final text = _translateCtrl.text.trim();
    if (text.isEmpty || _isTranslating) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isTranslating = true;
      _translateError = '';
    });

    try {
      final result = await TranslationService.translate(
        text: text,
        sourceCode: _sourceLang,
        targetCode: _targetLang,
      );
      if (!mounted) return;
      setState(() {
        _translatedText = result.text;
        _detectedLang = result.detectedSourceCode;
        _isTranslating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _translateError = e.toString().replaceFirst('Exception: ', '');
        _isTranslating = false;
      });
    }
  }

  void _pickTargetLanguage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final options = TranslationService.allLanguages
        .where((l) => l.code != 'auto')
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : AppColors.creamAccent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Translate Into Any Language',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.getText(ctx),
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, idx) {
                    final lang = options[idx];
                    final selected = _targetLang == lang.code;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.pop(ctx);
                        setState(() {
                          _targetLang = lang.code;
                          _targetLangName = lang.label;
                        });
                        if (_translateCtrl.text.trim().isNotEmpty) {
                          _runTranslate();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.coral.withValues(alpha: 0.16)
                              : (isDark
                                  ? AppColors.darkBackground
                                  : AppColors.warmCream),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.coral
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                lang.label,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: selected
                                      ? FontWeight.w900
                                      : FontWeight.w700,
                                  color: selected
                                      ? AppColors.coral
                                      : AppColors.getText(ctx),
                                ),
                              ),
                            ),
                            if (selected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.coral,
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _speakTranslation() async {
    if (_translatedText.trim().isEmpty) return;

    if (_isSpeakingTranslation) {
      await _tts.stop();
      if (mounted) setState(() => _isSpeakingTranslation = false);
      return;
    }

    await _tts.stop();
    if (mounted) {
      setState(() {
        _speakingIndex = -1;
        _isSpeakingTranslation = true;
      });
    }

    final countryDefault = _ttsLocales[widget.country.id] ?? 'en-US';
    final targetCountry = TranslationService.targetForCountry(widget.country.id);
    final locale = _targetLang == targetCountry.code
        ? countryDefault
        : TranslationService.ttsLocaleForCode(_targetLang, fallback: 'en-US');
    try {
      final available = await _tts.isLanguageAvailable(locale);
      if (available == true) {
        await _tts.setLanguage(locale);
        await _tts.speak(_translatedText);
      } else {
        await _tts.setLanguage('en-US');
        await _tts.speak(_translatedText);
        if (mounted) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Local voice ($locale) not installed on phone — using fallback voice.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: isDark ? AppColors.darkCard : AppColors.navyInk,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isSpeakingTranslation = false);
    }
  }

  List<Phrase> get _filteredPhrases {
    if (_selectedCategory == null) return widget.country.phrases;
    return widget.country.phrases.where((p) => p.category == _selectedCategory).toList();
  }

  String _categoryLabel(PhraseCategory? cat) {
    if (cat == null) return 'All';
    switch (cat) {
      case PhraseCategory.greetings: return '👋 Greetings';
      case PhraseCategory.dining: return '🍽️ Dining';
      case PhraseCategory.directions: return '🧭 Directions';
      case PhraseCategory.shopping: return '🛍️ Shopping';
      case PhraseCategory.emergency: return '🚨 Emergency';
    }
  }

  Future<void> _speakPhrase(Phrase phrase, int index) async {
    if (_speakingIndex == index) {
      await _tts.stop();
      if (mounted) setState(() => _speakingIndex = -1);
      return;
    }

    await _tts.stop();
    if (mounted) {
      setState(() {
        _isSpeakingTranslation = false;
        _speakingIndex = index;
      });
    }

    final locale = _ttsLocales[widget.country.id] ?? 'en-US';
    try {
      final available = await _tts.isLanguageAvailable(locale);
      if (available == true) {
        await _tts.setLanguage(locale);
        await _tts.speak(phrase.nativeScript);
      } else {
        // Fallback to English pronunciation of phonetic guide when local voice pack isn't installed.
        await _tts.setLanguage('en-US');
        await _tts.speak(phrase.phonetic);
        if (mounted) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Local voice ($locale) unavailable — playing phonetic guide.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: isDark ? AppColors.darkCard : AppColors.navyInk,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _speakingIndex = -1);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Audio pronunciation unavailable on this device.'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _copyPhrase(Phrase phrase) {
    Clipboard.setData(ClipboardData(text: '${phrase.nativeScript} (${phrase.phonetic})'));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: ${phrase.nativeScript}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.navyInk,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredPhrases;
    final categories = [null, ...PhraseCategory.values];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : AppColors.navyInk,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Speak ${widget.country.name}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.getText(context),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Eyebrow
            Text(
              '${widget.country.name.toUpperCase()} / PHRASEBOOK',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: isDark
                    ? Color.lerp(widget.country.primaryColor, Colors.white, 0.45)
                    : widget.country.primaryColor,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Little Connections',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.getText(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Small words make warm connections. Learn key phrases or translate anything live.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.getSubtext(context),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),

            // Live Translator Card with Voice Output
            _buildTranslatorCard(isDark),

            const SizedBox(height: 20),

            // Category filter
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? AppColors.coral : AppColors.navyInk)
                            : (isDark ? AppColors.darkCard : Colors.white),
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(
                          color: isSelected
                              ? (isDark ? AppColors.coral : AppColors.navyInk)
                              : (isDark ? AppColors.darkCardBorder : AppColors.creamAccent),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _categoryLabel(cat),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isDark ? AppColors.darkTextSecondary : AppColors.navyLight),
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),
            Text(
              '${list.length} phrases',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.coral),
            ),
            const SizedBox(height: 14),

            // Phrases list
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final phrase = list[index];
                final isSpeaking = _speakingIndex == index;
                return _buildPhraseCard(phrase, index, isSpeaking, isDark);
              },
            ),

            const SizedBox(height: 24),

            // Tip card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2A200F)
                    : AppColors.goldLight.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark ? const Color(0xFF5B3F11) : AppColors.gold.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Text('💡', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TRAVEL TIP',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Locals always appreciate when tourists try to speak their language, even imperfectly. A smile with a simple greeting goes a long way!',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.getText(context),
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTranslatorCard(bool isDark) {
    final accent = isDark
        ? Color.lerp(widget.country.primaryColor, Colors.white, 0.45)!
        : widget.country.primaryColor;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.coral.withValues(alpha: isDark ? 0.35 : 0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.28)
                : AppColors.coral.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with tappable Target Language picker
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.coral, AppColors.peach],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.translate_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Free Translator',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.getText(context),
                      ),
                    ),
                    Text(
                      'Write anything in any language — no limit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.getSubtext(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _pickTargetLanguage,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCoralLight
                        : AppColors.coralLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.coral.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _targetLangName.split(' ').first,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.getCoral(context),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 15,
                        color: AppColors.getCoral(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Source language selector chips (Auto Detect first!)
          SizedBox(
            height: 30,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: TranslationService.allLanguages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, idx) {
                final src = TranslationService.allLanguages[idx];
                final active = _sourceLang == src.code;
                return GestureDetector(
                  onTap: () => setState(() => _sourceLang = src.code),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    decoration: BoxDecoration(
                      color: active
                          ? (isDark ? AppColors.coral : AppColors.navyInk)
                          : (isDark
                              ? AppColors.darkBackground
                              : AppColors.warmCream),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        src.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: active
                              ? Colors.white
                              : AppColors.getSubtext(context),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Unrestricted multi-line text input
          TextField(
            controller: _translateCtrl,
            minLines: 2,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.getText(context),
            ),
            decoration: InputDecoration(
              hintText: 'Type or paste ANY text in any language…',
              hintStyle: TextStyle(
                color: AppColors.getSubtext(context),
                fontSize: 12.5,
              ),
              filled: true,
              fillColor:
                  isDark ? AppColors.darkBackground : AppColors.warmCream,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              suffixIcon: IconButton(
                tooltip: 'Clear',
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.getSubtext(context),
                ),
                onPressed: () {
                  _translateCtrl.clear();
                  setState(() {
                    _translatedText = '';
                    _detectedLang = '';
                    _translateError = '';
                  });
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Quick sample pills
          SizedBox(
            height: 28,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _quickSamples.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, idx) {
                final sample = _quickSamples[idx];
                return GestureDetector(
                  onTap: () {
                    _translateCtrl.text = sample;
                    setState(() => _sourceLang = 'auto');
                    _runTranslate();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCoralLight
                          : AppColors.coralLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        sample,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getCoral(context),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Translate action button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _isTranslating ? null : _runTranslate,
              icon: _isTranslating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome_rounded, size: 17),
              label: Text(
                _isTranslating
                    ? 'Translating…'
                    : 'Translate to $_targetLangName',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
          ),

          if (_translateError.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              _translateError,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.rose,
              ),
            ),
          ],

          // Translation Output + Speak & Copy
          if (_translatedText.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.country.primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
                    widget.country.accentColor.withValues(alpha: isDark ? 0.12 : 0.06),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: accent.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _detectedLang.isNotEmpty && _detectedLang != 'auto'
                              ? '${TranslationService.labelForCode(_detectedLang)} → $_targetLangName'
                              : _targetLangName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: _speakTranslation,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _isSpeakingTranslation
                                    ? AppColors.coral
                                    : AppColors.mint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isSpeakingTranslation
                                        ? Icons.stop_rounded
                                        : Icons.volume_up_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _isSpeakingTranslation ? 'Stop' : 'Speak',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: _translatedText),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Translation copied!'),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: isDark
                                      ? AppColors.darkCard
                                      : AppColors.navyInk,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkCardBorder
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.copy_rounded,
                                size: 15,
                                color: AppColors.getText(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _translatedText,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.getText(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhraseCard(Phrase phrase, int index, bool isSpeaking, bool isDark) {
    Color categoryColor;
    switch (phrase.category) {
      case PhraseCategory.greetings: categoryColor = AppColors.mint; break;
      case PhraseCategory.dining: categoryColor = AppColors.peach; break;
      case PhraseCategory.directions: categoryColor = AppColors.sky; break;
      case PhraseCategory.shopping: categoryColor = AppColors.lavender; break;
      case PhraseCategory.emergency: categoryColor = AppColors.coral; break;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isSpeaking
              ? widget.country.primaryColor.withValues(alpha: 0.5)
              : (isDark ? AppColors.darkCardBorder : AppColors.creamAccent),
          width: isSpeaking ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.25)
                : AppColors.navyInk.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: category badge + actions
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  phrase.category.name.toUpperCase(),
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: categoryColor, letterSpacing: 0.5),
                ),
              ),
              const Spacer(),
              // Speaker button
              GestureDetector(
                onTap: () => _speakPhrase(phrase, index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSpeaking
                        ? widget.country.primaryColor
                        : (isDark
                            ? AppColors.darkCardBorder
                            : widget.country.primaryColor.withValues(alpha: 0.1)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isSpeaking ? Icons.stop_rounded : Icons.volume_up_outlined,
                    size: 18,
                    color: isSpeaking
                        ? Colors.white
                        : (isDark
                            ? Color.lerp(widget.country.primaryColor, Colors.white, 0.45)
                            : widget.country.primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Copy button
              GestureDetector(
                onTap: () => _copyPhrase(phrase),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.navyLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // English phrase
          Text(
            phrase.english,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.getText(context),
            ),
          ),
          const SizedBox(height: 8),

          // Native script (large, prominent)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.country.primaryColor.withValues(alpha: 0.08),
                  widget.country.accentColor.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              phrase.nativeScript,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: isDark
                    ? Color.lerp(widget.country.primaryColor, Colors.white, 0.45)
                    : widget.country.primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Phonetic pronunciation bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF133B34) : AppColors.mintLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🗣️', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 6),
                Text(
                  phrase.phonetic,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF5EEAD4) : AppColors.mint,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),

          if (phrase.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              phrase.description,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.darkTextSecondary : AppColors.navyLight,
                height: 1.4,
              ),
            ),
          ],

          if (phrase.politenessTip.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💎', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    phrase.politenessTip,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.navySoft,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
