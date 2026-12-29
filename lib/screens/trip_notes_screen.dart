import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/country.dart';
import '../models/trip_note.dart';
import '../theme/app_theme.dart';
import '../viewmodels/trip_notes_view_model.dart';

/// Full CRUD screen for user travel notes & bucket list stored in Cloud Firestore.
class TripNotesScreen extends StatefulWidget {
  final List<Country> countries;

  const TripNotesScreen({super.key, required this.countries});

  @override
  State<TripNotesScreen> createState() => _TripNotesScreenState();
}

class _TripNotesScreenState extends State<TripNotesScreen> {
  void _showNoteEditor({TripNote? existing}) {
    final vm = context.read<TripNotesViewModel>();
    if (vm.currentUid == null) return;

    final titleController = TextEditingController(text: existing?.title ?? '');
    final noteController = TextEditingController(text: existing?.note ?? '');
    Country selectedCountry = widget.countries.firstWhere(
      (c) => c.id == existing?.countryId,
      orElse: () => widget.countries.first,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getCardBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  16,
                  22,
                  MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.getSubtext(ctx)
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        existing == null
                            ? 'Add Travel Note'
                            : 'Edit Travel Note',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.getText(ctx),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Country Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: selectedCountry.id,
                        dropdownColor:
                            isDark ? AppColors.darkCard : Colors.white,
                        style: TextStyle(
                          color: AppColors.getText(ctx),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Destination',
                          labelStyle:
                              TextStyle(color: AppColors.getSubtext(ctx)),
                          filled: true,
                          fillColor: isDark
                              ? AppColors.darkBackground
                              : AppColors.warmCream,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: widget.countries.map((c) {
                          return DropdownMenuItem(
                            value: c.id,
                            child: Text('${c.flagEmoji} ${c.name}'),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          setSheetState(() {
                            selectedCountry = widget.countries.firstWhere(
                              (c) => c.id == val,
                              orElse: () => widget.countries.first,
                            );
                          });
                        },
                      ),

                      const SizedBox(height: 14),

                      TextField(
                        controller: titleController,
                        style: TextStyle(color: AppColors.getText(ctx)),
                        decoration: InputDecoration(
                          labelText: 'Title',
                          hintText: 'e.g. Must try street food in Kyoto',
                          hintStyle:
                              TextStyle(color: AppColors.getSubtext(ctx)),
                          labelStyle:
                              TextStyle(color: AppColors.getSubtext(ctx)),
                          filled: true,
                          fillColor: isDark
                              ? AppColors.darkBackground
                              : AppColors.warmCream,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextField(
                        controller: noteController,
                        maxLines: 4,
                        style: TextStyle(color: AppColors.getText(ctx)),
                        decoration: InputDecoration(
                          labelText: 'Notes / Bucket List',
                          hintText: 'Places to visit, dishes to try, tips...',
                          hintStyle:
                              TextStyle(color: AppColors.getSubtext(ctx)),
                          labelStyle:
                              TextStyle(color: AppColors.getSubtext(ctx)),
                          filled: true,
                          fillColor: isDark
                              ? AppColors.darkBackground
                              : AppColors.warmCream,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final title = titleController.text.trim();
                            final body = noteController.text.trim();
                            if (title.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please add a title for your note.'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            Navigator.pop(sheetContext);
                            await vm.saveNote(
                              existing: existing,
                              countryId: selectedCountry.id,
                              countryName: selectedCountry.name,
                              countryEmoji: selectedCountry.flagEmoji,
                              title: title,
                              noteBody: body,
                            );
                          },
                          icon: const Icon(Icons.save_rounded, size: 18),
                          label: Text(
                            existing == null ? 'SAVE TO CLOUD' : 'UPDATE NOTE',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.coral,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(TripNote note) async {
    final vm = context.read<TripNotesViewModel>();
    if (vm.currentUid == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.getCardBg(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Delete Note?',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: AppColors.getText(ctx),
          ),
        ),
        content: Text(
          'Remove "${note.title}" from your travel notes?',
          style: TextStyle(color: AppColors.getSubtext(ctx)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: TextStyle(color: AppColors.getSubtext(ctx))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rose,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await vm.deleteNote(note.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripNotesViewModel>();
    final uid = vm.currentUid;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.getBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.getBg(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 20, color: AppColors.getText(context)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Travel Notes',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: AppColors.getText(context),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.countries.isEmpty ? null : () => _showNoteEditor(),
        backgroundColor: AppColors.coral,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Note',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: uid == null
          ? Center(
              child: Text(
                'Please sign in to save travel notes.',
                style: TextStyle(color: AppColors.getSubtext(context)),
              ),
            )
          : StreamBuilder<List<TripNote>>(
              stream: vm.watchNotes(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.coral),
                  );
                }

                final notes = snapshot.data ?? const [];
                if (notes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkCoralLight
                                  : AppColors.coralLight,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Icon(
                              Icons.edit_note_rounded,
                              size: 42,
                              color: AppColors.getCoral(context),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No travel notes yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.getText(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap "New Note" to plan dishes, landmarks, or memories saved live in Firestore.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.getSubtext(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  physics: const BouncingScrollPhysics(),
                  itemCount: notes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.getCardBg(context),
                        borderRadius: BorderRadius.circular(22),
                        border:
                            Border.all(color: AppColors.getBorder(context)),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkCoralLight
                                        : AppColors.coralLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${note.countryEmoji} ${note.countryName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.getCoral(context),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: AppColors.getSubtext(context),
                                ),
                                tooltip: 'Edit',
                                onPressed: () =>
                                    _showNoteEditor(existing: note),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: AppColors.rose,
                                ),
                                tooltip: 'Delete',
                                onPressed: () => _confirmDelete(note),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            note.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.getText(context),
                            ),
                          ),
                          if (note.note.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              note.note,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.getSubtext(context),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
