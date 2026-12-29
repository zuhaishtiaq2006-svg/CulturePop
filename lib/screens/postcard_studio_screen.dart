import 'package:flutter/material.dart';
import '../models/country.dart';
import '../models/postcard.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_network_image.dart';
import '../widgets/postcard_card.dart';

class PostcardStudioScreen extends StatefulWidget {
  final Country country;

  const PostcardStudioScreen({super.key, required this.country});

  @override
  State<PostcardStudioScreen> createState() => _PostcardStudioScreenState();
}

class _PostcardStudioScreenState extends State<PostcardStudioScreen> {
  late String _selectedImage;
  late String _selectedStamp;
  late String _senderName;
  String _selectedSticker = '🌸';
  String _message =
      'Wish you were here! A little memory from this beautiful place.';
  String _recipient = '';
  int _selectedFilter = 0;
  int _selectedFrame = 0;
  bool _showBack = false;
  bool _isSaving = false;

  late final List<String> _stampOptions;
  final List<String> _stickers = const [
    '🌸', '🍜', '⛩️', '🏮', '🍕', '☕', '🎈',
    '🍵', '✨', '✈️', '🥐', '🏖️', '🍇', '❤️', '📸',
  ];

  static const List<String> _messageTemplates = [
    'Wish you were here! ✨',
    'Saving the best street food for us! 🍜',
    'Our next dream trip together! ✈️',
    'Sending warm hugs from across the world 💌',
    'Falling in love with the culture here! 🌍',
  ];

  List<({String label, String imageUrl})> get _scenes {
    final list = <({String label, String imageUrl})>[
      (label: widget.country.name, imageUrl: widget.country.bannerImageUrl),
    ];
    for (final c in widget.country.cities) {
      if (c.imageUrl.isNotEmpty && c.imageUrl != widget.country.bannerImageUrl) {
        list.add((label: c.name, imageUrl: c.imageUrl));
      }
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _selectedImage = widget.country.bannerImageUrl;
    final year = DateTime.now().year;
    final upper = widget.country.name.toUpperCase();
    _stampOptions = [
      '$upper · $year',
      'AIRMAIL ✈',
      'EXPRESS ★',
      'VIP PASS',
    ];
    _selectedStamp = _stampOptions.first;
    final displayName = AuthService.instance.currentUser?.displayName?.trim();
    _senderName =
        (displayName != null && displayName.isNotEmpty) ? displayName : 'Explorer';
  }

  Postcard get _previewCard => Postcard(
        id: 'preview',
        countryName: widget.country.name,
        countryEmoji: widget.country.flagEmoji,
        imageUrl: _selectedImage,
        stampTitle: _selectedStamp,
        stickerIcon: _selectedSticker,
        message: _message,
        sender: _senderName,
        recipient: _recipient,
        filterIndex: _selectedFilter,
        frameStyle: _selectedFrame,
        date: DateTime.now(),
      );

  void _openMessageEditor() {
    final msgCtrl = TextEditingController(text: _message);
    final toCtrl = TextEditingController(text: _recipient);
    final fromCtrl = TextEditingController(text: _senderName);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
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
                  'Write Your Postcard',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.getText(sheetCtx),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _editorField(
                        sheetCtx,
                        controller: toCtrl,
                        label: 'To (Recipient)',
                        hint: 'Bestie / Mom / Future Me',
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _editorField(
                        sheetCtx,
                        controller: fromCtrl,
                        label: 'From (Your Name)',
                        hint: 'Your name',
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _editorField(
                  sheetCtx,
                  controller: msgCtrl,
                  label: 'Message',
                  hint: 'Wish you were here!…',
                  maxLines: 3,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                Text(
                  'Quick templates',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.getSubtext(sheetCtx),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _messageTemplates.map((tpl) {
                    return GestureDetector(
                      onTap: () => msgCtrl.text = tpl,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCoralLight
                              : AppColors.coralLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          tpl,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getCoral(sheetCtx),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        final cleanedMsg = msgCtrl.text.trim();
                        if (cleanedMsg.isNotEmpty) _message = cleanedMsg;
                        _recipient = toCtrl.text.trim();
                        final cleanedFrom = fromCtrl.text.trim();
                        if (cleanedFrom.isNotEmpty) _senderName = cleanedFrom;
                      });
                      Navigator.pop(sheetCtx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Apply to Postcard',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _editorField(
    BuildContext ctx, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool isDark,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppColors.getSubtext(ctx),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(fontSize: 13, color: AppColors.getText(ctx)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.getSubtext(ctx),
              fontSize: 12,
            ),
            filled: true,
            fillColor: isDark ? AppColors.darkBackground : AppColors.warmCream,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color:
                    isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color:
                    isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _savePostcard() async {
    if (_isSaving) return;
    final user = AuthService.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to save postcards to your Profile.'),
          backgroundColor: AppColors.rose,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final card = Postcard(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      countryName: widget.country.name,
      countryEmoji: widget.country.flagEmoji,
      imageUrl: _selectedImage,
      stampTitle: _selectedStamp,
      stickerIcon: _selectedSticker,
      message: _message.trim().isEmpty
          ? 'Wish you were here! Exploring ${widget.country.name}.'
          : _message.trim(),
      sender: _senderName.trim().isEmpty ? 'Explorer' : _senderName.trim(),
      recipient: _recipient.trim(),
      filterIndex: _selectedFilter,
      frameStyle: _selectedFrame,
      date: DateTime.now(),
    );

    try {
      await FirestoreService.instance.createPostcard(user.uid, card);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Text('💌', style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Postcard saved! Check Profile → Postcards.',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.mint,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
      Navigator.pop(context, card);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save postcard: $e'),
          backgroundColor: AppColors.rose,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scenes = _scenes;
    final accentText = isDark
        ? Color.lerp(widget.country.primaryColor, Colors.white, 0.45)
        : widget.country.primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        iconTheme: IconThemeData(color: AppColors.getText(context)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Postcard Studio',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.getText(context),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _showBack = !_showBack),
            icon: Icon(
              Icons.flip_rounded,
              size: 18,
              color: AppColors.getCoral(context),
            ),
            label: Text(
              _showBack ? 'Front' : 'Flip',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.getCoral(context),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.country.name.toUpperCase()} / POSTCARD STUDIO',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: accentText,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Send a Little Memory',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      color: AppColors.getText(context),
                    ),
                  ),
                ),
                Text(
                  'Tap card to flip',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.getSubtext(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Live 3D Flippable Postcard Preview
            FlippablePostcard(
              postcard: _previewCard,
              showBack: _showBack,
              onTapFlip: () => setState(() => _showBack = !_showBack),
            ),

            const SizedBox(height: 22),

            // 1. Frame Style
            _sectionLabel(context, 'Frame Style'),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: PostcardVisuals.frameNames.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final selected = _selectedFrame == idx;
                  return _chip(
                    label: PostcardVisuals.frameNames[idx],
                    selected: selected,
                    isDark: isDark,
                    onTap: () => setState(() => _selectedFrame = idx),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            // 2. Photo Mood & Filter
            _sectionLabel(context, 'Photo Filter'),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: PostcardVisuals.filterNames.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final selected = _selectedFilter == idx;
                  return _chip(
                    label: PostcardVisuals.filterNames[idx],
                    selected: selected,
                    isDark: isDark,
                    onTap: () => setState(() => _selectedFilter = idx),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            // 3. Scenic Background Picker
            _sectionLabel(context, 'Choose Scene'),
            const SizedBox(height: 10),
            SizedBox(
              height: 86,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: scenes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, idx) {
                  final scene = scenes[idx];
                  final selected = _selectedImage == scene.imageUrl;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedImage = scene.imageUrl),
                    child: SizedBox(
                      width: 84,
                      child: Column(
                        children: [
                          Container(
                            height: 62,
                            width: 84,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.coral
                                    : Colors.transparent,
                                width: 2.6,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: AppNetworkImage(
                                imageUrl: scene.imageUrl,
                                fit: BoxFit.cover,
                                placeholderLabel: scene.label,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            scene.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                                  selected ? FontWeight.w800 : FontWeight.w600,
                              color: selected
                                  ? AppColors.getCoral(context)
                                  : AppColors.getSubtext(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // 4. Postal Stamp Style
            _sectionLabel(context, 'Postal Stamp'),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _stampOptions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final st = _stampOptions[idx];
                  return _chip(
                    label: st,
                    selected: _selectedStamp == st,
                    isDark: isDark,
                    onTap: () => setState(() => _selectedStamp = st),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            // 5. Cultural Sticker
            _sectionLabel(context, 'Add Sticker'),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _stickers.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final s = _stickers[idx];
                  final selected = _selectedSticker == s;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSticker = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selected
                            ? (isDark
                                ? AppColors.darkCoralLight
                                : AppColors.coralLight)
                            : (isDark ? AppColors.darkCard : Colors.white),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.coral
                              : (isDark
                                  ? AppColors.darkCardBorder
                                  : AppColors.creamAccent),
                          width: selected ? 1.8 : 1.0,
                        ),
                      ),
                      child: Center(
                        child: Text(s, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 22),

            // Write Message / Recipient Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _openMessageEditor,
                icon: const Icon(Icons.edit_note_rounded, size: 20),
                label: const Text(
                  'Edit Message, To & From',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.getText(context),
                  side: BorderSide(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.navyInk,
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _savePostcard,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.mark_email_read_rounded, size: 20),
                label: Text(
                  _isSaving ? 'SAVING…' : 'SAVE TO POSTCARDS',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      AppColors.coral.withValues(alpha: 0.65),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                  elevation: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppColors.getText(context),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.coral : AppColors.navyInk)
              : (isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: selected
                ? (isDark ? AppColors.coral : AppColors.navyInk)
                : (isDark ? AppColors.darkCardBorder : AppColors.creamAccent),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected
                  ? Colors.white
                  : (isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.navyInk),
            ),
          ),
        ),
      ),
    );
  }
}
