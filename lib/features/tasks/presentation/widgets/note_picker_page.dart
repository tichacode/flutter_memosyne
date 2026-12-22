import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memosyne/core/database/app_database.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/features/notes/presentation/widgets/note_card.dart';
import 'package:memosyne/features/notes/providers.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Pick the notes to link to a task.
/// "Done" returns the selected note ids; the back arrow returns null (no change).
class NotePickerPage extends ConsumerStatefulWidget {
  const NotePickerPage({super.key, required this.initialSelected});

  final Set<int> initialSelected;

  @override
  ConsumerState<NotePickerPage> createState() => _NotePickerPageState();
}

class _NotePickerPageState extends ConsumerState<NotePickerPage> {
  late final Set<int> _selected = Set<int>.of(widget.initialSelected);
  int? _folderId; // null = all notes

  void _toggle(int id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final folders = ref.watch(foldersProvider).value ?? const <Folder>[];
    final notesAsync = ref.watch(notesProvider(_folderId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectedCount(_selected.length)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.yellow,
                foregroundColor: AppColors.maroon,
                side: const BorderSide(color: AppColors.maroon, width: 1.5),
              ),
              onPressed: () => Navigator.of(context).pop<Set<int>>(_selected),
              child: Text(l10n.done),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(22),
              ),
              child: DropdownButton<int?>(
                value: _folderId,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(l10n.allNotes),
                  ),
                  for (final folder in folders)
                    DropdownMenuItem<int?>(
                      value: folder.id,
                      child: Text(folder.name),
                    ),
                ],
                onChanged: (value) => setState(() => _folderId = value),
              ),
            ),
          ),
          Expanded(
            child: notesAsync.when(
              data: (notes) {
                if (notes.isEmpty) {
                  return Center(child: Text(l10n.emptyNotes));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return NoteCard(
                      note: note,
                      selecting: true,
                      selected: _selected.contains(note.id),
                      onTap: () => _toggle(note.id),
                      onLongPress: () => _toggle(note.id),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('$error')),
            ),
          ),
        ],
      ),
    );
  }
}
