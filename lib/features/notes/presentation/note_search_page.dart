import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memosyne/core/database/app_database.dart';
import 'package:memosyne/features/notes/presentation/widgets/note_card.dart';
import 'package:memosyne/features/notes/providers.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Search all notes by title or text. Results are grouped by folder
/// (folders in the order they were created, notes without a folder last).
class NoteSearchPage extends ConsumerStatefulWidget {
  const NoteSearchPage({super.key});

  @override
  ConsumerState<NoteSearchPage> createState() => _NoteSearchPageState();
}

class _NoteSearchPageState extends ConsumerState<NoteSearchPage> {
  /// Key of the group of notes that have no folder.
  static const int _othersKey = -1;

  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  /// Folder ids (or [_othersKey]) of the groups the user collapsed.
  final Set<int> _collapsed = <int>{};

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    setState(() {}); // shows / hides the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
  }

  void _toggleGroup(int key) {
    setState(() {
      if (!_collapsed.remove(key)) _collapsed.add(key);
    });
  }

  Widget _results(
    BuildContext context,
    List<Note> notes,
    List<Folder> folders,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final needle = _query.toLowerCase();

    final matches = notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(needle) ||
              n.contentText.toLowerCase().contains(needle),
        )
        .toList();
    if (matches.isEmpty) return Center(child: Text(l10n.noResults));

    // Group by folder. A note whose folder no longer exists counts as "Others".
    final folderIds = folders.map((f) => f.id).toSet();
    final byFolder = <int, List<Note>>{};
    for (final note in matches) {
      final id = note.folderId;
      final key = (id != null && folderIds.contains(id)) ? id : _othersKey;
      byFolder.putIfAbsent(key, () => <Note>[]).add(note);
    }

    final groups = <MapEntry<int, String>>[
      for (final folder in folders)
        if (byFolder.containsKey(folder.id)) MapEntry(folder.id, folder.name),
      if (byFolder.containsKey(_othersKey))
        MapEntry(_othersKey, l10n.notesOthers),
    ];

    final children = <Widget>[];
    for (final group in groups) {
      final items = byFolder[group.key]!;
      final collapsed = _collapsed.contains(group.key);
      children.add(
        InkWell(
          onTap: () => _toggleGroup(group.key),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(collapsed ? Icons.arrow_right : Icons.arrow_drop_down),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${group.value} (${items.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (!collapsed) {
        children.add(
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.82,
            children: [
              for (final note in items)
                NoteCard(
                  note: note,
                  selecting: false,
                  selected: false,
                  onTap: () => context.push('/note/${note.id}'),
                  onLongPress: () {},
                ),
            ],
          ),
        );
        children.add(const SizedBox(height: 12));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final folders = ref.watch(foldersProvider).value ?? const <Folder>[];
    final notesAsync = ref.watch(notesProvider(null)); // all notes, live

    Widget body;
    if (_query.isEmpty) {
      body = Center(child: Text(l10n.searchNotesTypeHint));
    } else {
      body = notesAsync.when(
        data: (notes) => _results(context, notes, folders),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: l10n.searchHint,
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _clear,
                  ),
          ),
        ),
      ),
      body: body,
    );
  }
}
