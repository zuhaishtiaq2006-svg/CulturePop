import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../main.dart';
import '../models/country.dart';
import '../models/passport_stamp.dart';
import '../models/postcard.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_network_image.dart';
import '../widgets/postcard_card.dart';
import 'country_journal_screen.dart';
import 'postcard_studio_screen.dart';
import 'saved_dishes_screen.dart';
import 'trip_notes_screen.dart';

class ProfileScreen extends StatefulWidget {
  final List<Country> countries;
  final List<ExplorerBadge> badges;
  final List<Postcard> postcards;
  final VoidCallback onNavigateToExplore;
  final Future<void> Function(
    Postcard card, {
    required String newMessage,
    String? newSticker,
    String? newRecipient,
  })? onUpdatePostcard;
  final Future<void> Function(String postcardId)? onDeletePostcard;
  final Future<void> Function()? onSyncDatabase;
  final void Function(String avatarEmoji, Uint8List? avatarBytes)? onProfileUpdated;
  final bool isSyncing;

  const ProfileScreen({
    super.key,
    required this.countries,
    required this.badges,
    required this.postcards,
    required this.onNavigateToExplore,
    this.onUpdatePostcard,
    this.onDeletePostcard,
    this.onSyncDatabase,
    this.onProfileUpdated,
    this.isSyncing = false,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _avatarEmoji = '🧭';
  Uint8List? _avatarBytes;
  String _bio = 'Collecting stories, not miles ✦';

  static const List<String> _avatarChoices = [
    '🧭', '✈️', '🌍', '📸', '🍜', '🎒',
    '🌸', '🚀', '🦋', '🎨', '🏝️', '👑',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _loadProfileCustomization();
  }

  Future<void> _loadProfileCustomization() async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final profile = await FirestoreService.instance.getUserProfile(uid);
      if (!mounted || profile == null) return;
      final savedEmoji = profile['avatarEmoji']?.toString();
      final savedBio = profile['bio']?.toString();
      final savedBase64 = profile['avatarBase64']?.toString();
      Uint8List? decoded;
      if (savedBase64 != null && savedBase64.isNotEmpty) {
        try {
          decoded = base64Decode(savedBase64);
        } catch (_) {}
      }
      setState(() {
        if (savedEmoji != null && savedEmoji.isNotEmpty) {
          _avatarEmoji = savedEmoji;
        }
        if (savedBio != null && savedBio.isNotEmpty) {
          _bio = savedBio;
        }
        _avatarBytes = decoded;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  int get _collected => widget.countries.where((c) => c.isStampCollected).length;
  int get _savedDishesCount => widget.countries.fold<int>(
        0,
        (sum, c) => sum + c.foods.where((f) => f.isFavorite).length,
      );
  int get _wishlistCount => widget.countries.where((c) => c.isBookmarked).length;
  String get _explorerTitle {
    if (_collected >= 12) return 'Global Legend';
    if (_collected >= 7) return 'World Voyager';
    if (_collected >= 4) return 'Cultural Nomad';
    if (_collected >= 1) return 'Curious Traveler';
    return 'Fresh Explorer';
  }
  int get _level {
    if (_collected >= 12) return 5;
    if (_collected >= 7) return 4;
    if (_collected >= 4) return 3;
    if (_collected >= 1) return 2;
    return 1;
  }
  int get _nextLevelTarget {
    if (_collected < 1) return 1;
    if (_collected < 4) return 4;
    if (_collected < 7) return 7;
    if (_collected < 12) return 12;
    return widget.countries.length;
  }
  double get _levelProgress {
    final prev = _collected < 1
        ? 0
        : _collected < 4
            ? 1
            : _collected < 7
                ? 4
                : _collected < 12
                    ? 7
                    : 12;
    final span = (_nextLevelTarget - prev).clamp(1, 100);
    return ((_collected - prev) / span).clamp(0.0, 1.0);
  }

  void _showCreatePostcardPicker() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => SafeArea(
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
                'Pick a Country for Your Postcard',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.getText(sheetCtx),
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.countries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final c = widget.countries[idx];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PostcardStudioScreen(country: c),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkBackground
                              : AppColors.warmCream,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkCardBorder
                                : AppColors.creamAccent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(c.flagEmoji,
                                style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                c.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.getText(sheetCtx),
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: AppColors.getCoral(sheetCtx),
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

  void _showPostcardModal(BuildContext context, Postcard card) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool showBack = false;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlippablePostcard(
                    postcard: card,
                    showBack: showBack,
                    onTapFlip: () =>
                        setModalState(() => showBack = !showBack),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: isDark
                          ? Border.all(color: AppColors.darkCardBorder)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  setModalState(() => showBack = !showBack),
                              icon: const Icon(Icons.flip_rounded, size: 15),
                              label: Text(
                                showBack ? 'Front' : 'Flip',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                foregroundColor: AppColors.getText(ctx),
                                side: BorderSide(
                                  color: isDark
                                      ? AppColors.darkCardBorder
                                      : AppColors.creamAccent,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(dialogCtx);
                                _showEditPostcardDialog(card);
                              },
                              icon: const Icon(Icons.edit_outlined, size: 15),
                              label: const Text(
                                'Edit',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                foregroundColor: AppColors.getCoral(ctx),
                                side: BorderSide(
                                  color: AppColors.coral.withValues(alpha: 0.5),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: ctx,
                                  builder: (cCtx) => AlertDialog(
                                    backgroundColor: isDark
                                        ? AppColors.darkCard
                                        : Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    title: Text(
                                      'Delete Postcard?',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.getText(cCtx),
                                      ),
                                    ),
                                    content: Text(
                                      'This will permanently remove your ${card.countryName} postcard from Firestore.',
                                      style: TextStyle(
                                        color: AppColors.getSubtext(cCtx),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(cCtx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(cCtx, true),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.rose,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm != true) return;
                                if (dialogCtx.mounted) {
                                  Navigator.pop(dialogCtx);
                                }
                                if (widget.onDeletePostcard != null) {
                                  await widget.onDeletePostcard!(card.id);
                                }
                                if (!mounted) return;
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Postcard deleted.'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.delete_outline_rounded,
                                  size: 15),
                              label: const Text(
                                'Delete',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                backgroundColor: AppColors.rose,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditPostcardDialog(Postcard card) {
    final msgCtrl = TextEditingController(text: card.message);
    final toCtrl = TextEditingController(text: card.recipient);
    String selectedSticker = card.stickerIcon;
    const stickers = ['🌸', '🍜', '⛩️', '🍕', '☕', '🎈', '✨', '✈️', '🏖️', '🌍', '❤️', '📸'];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? AppColors.darkCard : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Edit Postcard',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.getText(ctx),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: toCtrl,
                  style: TextStyle(color: AppColors.getText(ctx), fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'To (Recipient)',
                    hintText: 'Bestie / Mom / Future Me',
                    hintStyle: TextStyle(color: AppColors.getSubtext(ctx)),
                    filled: true,
                    fillColor: isDark ? AppColors.darkBackground : AppColors.warmCream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  style: TextStyle(color: AppColors.getText(ctx), fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Message',
                    hintText: 'Update your memory message...',
                    hintStyle: TextStyle(color: AppColors.getSubtext(ctx)),
                    filled: true,
                    fillColor: isDark ? AppColors.darkBackground : AppColors.warmCream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: stickers.map((s) {
                    final active = selectedSticker == s;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedSticker = s),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: active ? AppColors.coralLight : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: active
                                ? AppColors.coral
                                : (isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.creamAccent),
                          ),
                        ),
                        child: Text(s, style: const TextStyle(fontSize: 18)),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text('Cancel', style: TextStyle(color: AppColors.getSubtext(ctx))),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedText = msgCtrl.text.trim();
                final updatedTo = toCtrl.text.trim();
                Navigator.pop(dialogCtx);
                if (updatedText.isEmpty) return;
                if (widget.onUpdatePostcard != null) {
                  await widget.onUpdatePostcard!(
                    card,
                    newMessage: updatedText,
                    newSticker: selectedSticker,
                    newRecipient: updatedTo,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileSheet() {
    final user = AuthService.instance.currentUser;
    final nameCtrl = TextEditingController(text: user?.displayName ?? 'Explorer');
    final bioCtrl = TextEditingController(text: _bio);
    String pickedEmoji = _avatarEmoji;
    Uint8List? pickedBytes = _avatarBytes;
    bool photoChanged = false;
    bool photoCleared = false;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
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
                  'Customize Your Profile',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.getText(ctx),
                  ),
                ),
                const SizedBox(height: 16),

                // Live Circle PFP Preview + Gallery Picker Buttons
                Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.coral, AppColors.peach, AppColors.gold],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: AppColors.coral, width: 2),
                      ),
                      child: pickedBytes != null
                          ? ClipOval(
                              child: Image.memory(
                                pickedBytes!,
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Center(
                              child: Text(
                                pickedEmoji,
                                style: const TextStyle(fontSize: 34),
                              ),
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 40,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  final file = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    maxWidth: 320,
                                    maxHeight: 320,
                                    imageQuality: 65,
                                  );
                                  if (file == null) return;
                                  final bytes = await file.readAsBytes();
                                  setSheetState(() {
                                    pickedBytes = bytes;
                                    photoChanged = true;
                                    photoCleared = false;
                                  });
                                } catch (e) {
                                  if (!ctx.mounted) return;
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text('Could not open gallery: $e'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.photo_library_rounded, size: 17),
                              label: const Text(
                                'Choose from Gallery',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.coral,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                          if (pickedBytes != null) ...[
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () => setSheetState(() {
                                pickedBytes = null;
                                photoChanged = false;
                                photoCleared = true;
                              }),
                              child: const Text(
                                'Remove photo (use emoji)',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.rose,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Text(
                  'Or Pick Explorer Emoji Avatar',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.getSubtext(ctx),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _avatarChoices.map((emoji) {
                    final active = pickedBytes == null && pickedEmoji == emoji;
                    return GestureDetector(
                      onTap: () => setSheetState(() {
                        pickedEmoji = emoji;
                        if (pickedBytes != null) {
                          pickedBytes = null;
                          photoChanged = false;
                          photoCleared = true;
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? (isDark
                                  ? AppColors.darkCoralLight
                                  : AppColors.coralLight)
                              : (isDark
                                  ? AppColors.darkBackground
                                  : AppColors.warmCream),
                          border: Border.all(
                            color: active
                                ? AppColors.coral
                                : (isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.creamAccent),
                            width: active ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(emoji, style: const TextStyle(fontSize: 21)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'Display Name',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.getSubtext(ctx),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  style: TextStyle(color: AppColors.getText(ctx)),
                  decoration: InputDecoration(
                    hintText: 'Your display name',
                    filled: true,
                    fillColor:
                        isDark ? AppColors.darkBackground : AppColors.warmCream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Travel Motto / Bio',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.getSubtext(ctx),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: bioCtrl,
                  maxLength: 60,
                  style: TextStyle(color: AppColors.getText(ctx)),
                  decoration: InputDecoration(
                    hintText: 'Collecting stories, not miles ✦',
                    filled: true,
                    fillColor:
                        isDark ? AppColors.darkBackground : AppColors.warmCream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final cleanName = nameCtrl.text.trim();
                      final cleanBio = bioCtrl.text.trim();
                      final bytesToSave = pickedBytes;
                      final wasChanged = photoChanged;
                      final wasCleared = photoCleared;
                      Navigator.pop(sheetCtx);

                      setState(() {
                        _avatarEmoji = pickedEmoji;
                        _avatarBytes = bytesToSave;
                        if (cleanBio.isNotEmpty) _bio = cleanBio;
                      });
                      widget.onProfileUpdated?.call(pickedEmoji, bytesToSave);
                      if (cleanName.isNotEmpty) {
                        await AuthService.instance.updateDisplayName(cleanName);
                      }
                      final uid = AuthService.instance.currentUser?.uid;
                      if (uid != null) {
                        await FirestoreService.instance.saveProfileCustomization(
                          uid,
                          avatarEmoji: pickedEmoji,
                          bio: cleanBio.isNotEmpty ? cleanBio : _bio,
                          avatarBase64: (wasChanged && bytesToSave != null)
                              ? base64Encode(bytesToSave)
                              : null,
                          clearAvatarPhoto: wasCleared,
                        );
                      }
                      if (mounted) setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Save Profile',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBadgeDetails(ExplorerBadge badge) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: badge.isUnlocked
                      ? badge.color.withValues(alpha: 0.18)
                      : (isDark
                          ? AppColors.darkBackground
                          : AppColors.creamAccent),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: badge.isUnlocked
                        ? badge.color
                        : AppColors.getSubtext(ctx).withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Icon(
                  badge.icon,
                  size: 34,
                  color: badge.isUnlocked
                      ? badge.color
                      : AppColors.getSubtext(ctx).withValues(alpha: 0.55),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.getText(ctx),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                badge.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.getSubtext(ctx),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: badge.isUnlocked
                      ? badge.color.withValues(alpha: 0.16)
                      : (isDark
                          ? AppColors.darkBackground
                          : AppColors.creamAccent),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  badge.isUnlocked ? 'UNLOCKED ✦' : 'KEEP EXPLORING 🔒',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: badge.isUnlocked
                        ? badge.color
                        : AppColors.getSubtext(ctx),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text('Got it!'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Log Out?',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: AppColors.getText(ctx),
          ),
        ),
        content: Text(
          'All your stamps, postcards, saved dishes, and notes stay safely synced in Firestore.',
          style: TextStyle(color: AppColors.getSubtext(ctx)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Stay',
              style: TextStyle(color: AppColors.getSubtext(ctx)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rose,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await AuthService.instance.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookmarkedCountries = widget.countries.where((c) => c.isBookmarked).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ====== GRADIENT HERO HEADER ======
            _buildHeroHeader(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ====== FLOATING STATS ROW ======
                  Transform.translate(
                    offset: const Offset(0, -18),
                    child: _buildStatsRow(),
                  ),

                  const SizedBox(height: 6),

                  // ====== ACHIEVEMENT BADGES ======
                  _buildAchievementSection(),

                  const SizedBox(height: 22),

                  // ====== QUICK ACTIONS 2x2 GRID ======
                  _buildQuickActionsGrid(isDark),

                  const SizedBox(height: 22),

                  // ====== TAB BAR ======
                  Container(
                    height: 48,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.25)
                              : AppColors.navyInk.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: isDark ? AppColors.darkCoral : AppColors.navyInk,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.navyLight,
                      labelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(text: '💌 Postcards'),
                        Tab(text: '📌 Wishlist'),
                        Tab(text: '🗺️ Tour'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ====== TAB CONTENT ======
                  SizedBox(
                    height: 260,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPostcardsTab(),
                        _buildWishlistTab(bookmarkedCountries),
                        _buildWorldTourTab(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    'Preferences & Account',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.getText(context),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ====== DARK THEME PREFERENCE TILE ======
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.25)
                              : AppColors.navyInk.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [const Color(0xFF38BDF8), const Color(0xFF6366F1)]
                                : [AppColors.gold, AppColors.peach],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        'Appearance: ${isDark ? "Dark Theme" : "Light Theme"}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.navyInk,
                        ),
                      ),
                      subtitle: Text(
                        isDark ? 'Tap to switch to Light Ivory Mode' : 'Tap to switch to Midnight Obsidian Mode',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.navyLight,
                        ),
                      ),
                      trailing: Switch.adaptive(
                        value: isDark,
                        activeThumbColor: AppColors.darkCoral,
                        onChanged: (_) {
                          toggleAppTheme();
                          setState(() {});
                        },
                      ),
                      onTap: () {
                        toggleAppTheme();
                        setState(() {});
                      },
                    ),
                  ),

                  // ====== EDIT PROFILE TILE ======
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.25)
                              : AppColors.navyInk.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.lavender, Color(0xFF8B5CF6)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.face_retouching_natural_rounded, color: Colors.white, size: 22),
                      ),
                      title: Text(
                        'Edit Profile & Avatar',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.getText(context),
                        ),
                      ),
                      subtitle: Text(
                        'Update your display name, travel motto & avatar',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.getSubtext(context),
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCardBorder
                              : AppColors.lavenderLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: Color(0xFF8B5CF6),
                        ),
                      ),
                      onTap: _showEditProfileSheet,
                    ),
                  ),

                  // ====== LOG OUT TILE ======
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.rose.withValues(alpha: 0.28),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.rose.withValues(alpha: 0.2) : AppColors.roseLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.logout_rounded, color: AppColors.rose, size: 22),
                      ),
                      title: const Text(
                        'Log Out',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.rose,
                        ),
                      ),
                      subtitle: Text(
                        AuthService.instance.currentUser?.email ?? 'Signed in',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.navyLight,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.rose),
                      onTap: _confirmSignOut,
                    ),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== QUICK ACTIONS 2x2 GRID ====================
  Widget _buildQuickActionsGrid(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Travel Toolkit',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.getText(context),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                title: 'Cookbook',
                subtitle: '$_savedDishesCount saved dishes',
                icon: Icons.restaurant_menu_rounded,
                gradient: const [AppColors.coral, Color(0xFFEA580C)],
                isDark: isDark,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SavedDishesScreen(
                        countries: widget.countries,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                title: 'Travel Notes',
                subtitle: 'Cloud bucket list',
                icon: Icons.edit_note_rounded,
                gradient: const [AppColors.mint, Color(0xFF0E7490)],
                isDark: isDark,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TripNotesScreen(countries: widget.countries),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                title: 'New Postcard',
                subtitle: 'Design & flip 3D',
                icon: Icons.mark_email_read_rounded,
                gradient: const [Color(0xFFEC4899), Color(0xFFDB2777)],
                isDark: isDark,
                onTap: _showCreatePostcardPicker,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                title: widget.isSyncing ? 'Syncing…' : 'Cloud Sync',
                subtitle: '${widget.countries.length} countries live',
                icon: Icons.cloud_sync_rounded,
                gradient: const [Color(0xFF38BDF8), Color(0xFF2563EB)],
                isDark: isDark,
                isLoading: widget.isSyncing,
                onTap: widget.isSyncing
                    ? () {}
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          final uploaded = await FirestoreService.instance
                              .seedCountriesIfNeeded();
                          if (widget.onSyncDatabase != null) {
                            await widget.onSyncDatabase!();
                          }
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                uploaded > 0
                                    ? 'Uploaded $uploaded new countries to Firestore!'
                                    : 'All ${widget.countries.length} countries synced!',
                              ),
                              backgroundColor: AppColors.mint,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        } catch (e) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Sync error: $e'),
                              backgroundColor: AppColors.rose,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradient,
    required bool isDark,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return Material(
      color: isDark ? AppColors.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.25)
                    : gradient.first.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(icon, color: Colors.white, size: 21),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.getText(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.getSubtext(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== HERO HEADER ====================
  Widget _buildHeroHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1F2A48), Color(0xFF11182E), Color(0xFF0A0F1E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Stack(
        children: [
          // Subtle ambient glow orbs
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.coral.withValues(alpha: 0.16),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 54, 22, 42),
            child: Column(
              children: [
                // Top bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Text(
                        'THE EXPLORER ✦',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            toggleAppTheme();
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isDark
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                              color: isDark
                                  ? const Color(0xFF38BDF8)
                                  : AppColors.gold,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'LEVEL $_level',
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tappable Avatar + Progress Ring
                GestureDetector(
                  onTap: _showEditProfileSheet,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 106,
                        height: 106,
                        child: CustomPaint(
                          painter: _ProgressRingPainter(
                            progress: widget.countries.isEmpty
                                ? 0.0
                                : _collected / widget.countries.length,
                            color: AppColors.coral,
                            bgColor: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.coral, AppColors.peach, AppColors.gold],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.coral.withValues(alpha: 0.42),
                              blurRadius: 22,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: _avatarBytes != null
                            ? ClipOval(
                                child: Image.memory(
                                  _avatarBytes!,
                                  width: 88,
                                  height: 88,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Center(
                                child: Text(
                                  _avatarEmoji,
                                  style: const TextStyle(fontSize: 40),
                                ),
                              ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF11182E),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.gold,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Name
                Text(
                  (AuthService.instance.currentUser?.displayName?.trim().isNotEmpty == true)
                      ? AuthService.instance.currentUser!.displayName!.trim()
                      : 'Explorer',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),

                // Title badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.coral.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    _explorerTitle,
                    style: const TextStyle(
                      color: Color(0xFFFFA58F),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Bio
                Text(
                  _bio,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),

                // Sleek Level Progress Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$_collected / ${widget.countries.length} countries stamped',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Next: $_nextLevelTarget',
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: max(0.05, _levelProgress),
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== STATS ROW ====================
  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard('$_collected', 'Stamped\nCountries', AppColors.coral, Icons.flag_rounded),
        const SizedBox(width: 8),
        _buildStatCard('$_wishlistCount', 'Saved\nWishlist', AppColors.lavender, Icons.bookmark_rounded),
        const SizedBox(width: 8),
        _buildStatCard('$_savedDishesCount', 'Cookbook\nDishes', AppColors.mint, Icons.restaurant_menu_rounded),
        const SizedBox(width: 8),
        _buildStatCard('${widget.postcards.length}', 'Created\nPostcards', AppColors.peach, Icons.mail_rounded),
      ],
    );
  }

  Widget _buildStatCard(String count, String label, Color color, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? color.withValues(alpha: 0.32) : color.withValues(alpha: 0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.28)
                  : color.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 6),
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.getSubtext(context),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== ACHIEVEMENTS ====================
  Widget _buildAchievementSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Achievement Badges',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.getText(context),
              ),
            ),
            Text(
              '${widget.badges.where((b) => b.isUnlocked).length} / ${widget.badges.length} earned',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.getCoral(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: widget.badges.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final badge = widget.badges[index];
              return GestureDetector(
                onTap: () => _showBadgeDetails(badge),
                child: Container(
                  width: 104,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: badge.isUnlocked
                          ? badge.color.withValues(alpha: 0.5)
                          : (isDark ? AppColors.darkCardBorder : AppColors.creamAccent),
                      width: badge.isUnlocked ? 1.5 : 1.0,
                    ),
                    boxShadow: badge.isUnlocked
                        ? [BoxShadow(color: badge.color.withValues(alpha: 0.14), blurRadius: 10, offset: const Offset(0, 3))]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        badge.icon,
                        color: badge.isUnlocked
                            ? badge.color
                            : AppColors.getSubtext(context).withValues(alpha: 0.55),
                        size: 24,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        badge.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: badge.isUnlocked
                              ? AppColors.getText(context)
                              : AppColors.getSubtext(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        badge.isUnlocked ? 'EARNED ✦' : 'LOCKED',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          color: badge.isUnlocked
                              ? badge.color
                              : AppColors.getSubtext(context).withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==================== TAB: POSTCARDS ====================
  Widget _buildPostcardsTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (widget.postcards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCoralLight : AppColors.coralLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.mail_outline_rounded, size: 36, color: AppColors.getCoral(context)),
            ),
            const SizedBox(height: 12),
            Text('No postcards yet', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.getText(context))),
            const SizedBox(height: 4),
            Text('Create memories from your journeys', style: TextStyle(color: AppColors.getSubtext(context), fontSize: 12)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _showCreatePostcardPicker,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create Postcard'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: widget.postcards.length + 1,
      separatorBuilder: (context, index) => const SizedBox(width: 14),
      itemBuilder: (context, index) {
        if (index == 0) {
          return GestureDetector(
            onTap: _showCreatePostcardPicker,
            child: Container(
              width: 126,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCoral.withValues(alpha: 0.14)
                    : AppColors.coralLight,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.coral.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppColors.coral,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Create\nPostcard',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.getCoral(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final card = widget.postcards[index - 1];
        final darkCard = PostcardVisuals.isDarkFrame(card.frameStyle, isDark);
        final textColor =
            darkCard ? AppColors.darkTextPrimary : AppColors.navyInk;
        final subColor =
            darkCard ? AppColors.darkTextSecondary : AppColors.navyLight;
        final angle = (index % 2 == 0 ? 1.0 : -1.0) * 0.018;
        return Transform.rotate(
          angle: angle,
          child: GestureDetector(
            onTap: () => _showPostcardModal(context, card),
            child: Container(
              width: 204,
              decoration: PostcardVisuals.frameDecoration(card.frameStyle, isDark),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo area with saved filter
                  Container(
                    margin: const EdgeInsets.all(8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 120,
                            width: double.infinity,
                            child: PostcardVisuals.applyFilter(
                              card.filterIndex,
                              AppNetworkImage(
                                imageUrl: card.imageUrl,
                                fit: BoxFit.cover,
                                placeholderLabel: card.countryName,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                shape: BoxShape.circle,
                              ),
                              child: Text(card.stickerIcon,
                                  style: const TextStyle(fontSize: 13)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${card.countryEmoji} ${card.countryName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          card.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: subColor,
                            fontStyle: FontStyle.italic,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                card.recipient.trim().isNotEmpty
                                    ? 'To: ${card.recipient.trim()}'
                                    : '— ${card.sender}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.coral,
                                ),
                              ),
                            ),
                            Text(
                              PostcardVisuals.formatDate(card.date),
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w600,
                                color: subColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==================== TAB: WISHLIST ====================
  Widget _buildWishlistTab(List<Country> bookmarked) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (bookmarked.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.lavender.withValues(alpha: 0.18) : AppColors.lavenderLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.bookmark_border_rounded, size: 36, color: AppColors.lavender),
            ),
            const SizedBox(height: 12),
            Text('No saved countries', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.getText(context))),
            const SizedBox(height: 4),
            Text('Bookmark countries while exploring', style: TextStyle(color: AppColors.getSubtext(context), fontSize: 12)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: widget.onNavigateToExplore,
              child: Text('Explore countries ➔', style: TextStyle(color: AppColors.getCoral(context), fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: bookmarked.length,
      separatorBuilder: (context, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final c = bookmarked[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CountryJournalScreen(
                  country: c,
                  onToggleBookmark: (_) => setState(() {}),
                ),
              ),
            );
          },
          child: Container(
            width: 160,
            decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : c.primaryColor.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.28)
                    : c.primaryColor.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Country banner mini
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                child: AppNetworkImage(
                  imageUrl: c.bannerImageUrl,
                  height: 90,
                  width: 160,
                  fit: BoxFit.cover,
                  placeholderLabel: c.name,
                ),
              ),
              const SizedBox(height: 10),
              Text(c.flagEmoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.getText(context)),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_rounded, color: AppColors.getCoral(context), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${c.cities.length} Cities',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.getSubtext(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
        );
      },
    );
  }

  // ==================== TAB: WORLD TOUR ====================
  Widget _buildWorldTourTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.separated(
      itemCount: widget.countries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final c = widget.countries[index];
        final explored = c.isStampCollected;
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CountryJournalScreen(
                  country: c,
                  onToggleBookmark: (_) => setState(() {}),
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: explored
                    ? AppColors.mint.withValues(alpha: 0.4)
                    : (isDark ? AppColors.darkCardBorder : AppColors.creamAccent),
              ),
            ),
            child: Row(
              children: [
                Text(c.flagEmoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.getText(context)),
                      ),
                      Text(
                        '${c.cities.length} cities • ${c.foods.length} dishes • ${c.phrases.length} phrases',
                        style: TextStyle(fontSize: 10, color: AppColors.getSubtext(context)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: explored
                        ? (isDark ? AppColors.mint.withValues(alpha: 0.2) : AppColors.mintLight)
                        : (isDark ? AppColors.darkCoralLight : AppColors.coralLight),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    explored ? 'EXPLORED ✓' : 'READY',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: explored ? AppColors.mint : AppColors.getCoral(context),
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
}

// Circular progress ring painter for the avatar
class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;

  _ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    const strokeWidth = 4.0;

    // Background ring
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
