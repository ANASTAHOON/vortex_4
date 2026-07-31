import 'package:flutter/material.dart';

import '../../models/note_model.dart';
import '../../services/storage_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/note_card.dart';
import '../add_note/add_note_screen.dart';
import '../detail/note_detail_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.isDarkMode,
    required this.onThemeChanged,
    super.key,
  });
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  final _searchController = TextEditingController();
  List<NoteModel> _notes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final notes = await _storage.loadNotes();
      if (mounted) setState(() => _notes = notes);
    } on StorageException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<NoteModel> get _visibleNotes {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _notes;
    return _notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(query) ||
              note.description.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<void> _openEditor([NoteModel? note]) async {
    final result = await Navigator.push<NoteModel>(
      context,
      MaterialPageRoute(builder: (_) => AddNoteScreen(note: note)),
    );
    if (result == null || !mounted) return;
    try {
      final notes = note == null
          ? await _storage.addNote(result)
          : await _storage.updateNote(result);
      if (mounted) setState(() => _notes = notes);
    } on StorageException catch (e) {
      if (mounted) _message(e.message);
    }
  }

  Future<void> _openDetail(NoteModel note) async {
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
    );
    if (!mounted || result == null) return;
    try {
      final notes = result is String
          ? await _storage.deleteNote(result)
          : await _storage.updateNote(result as NoteModel);
      if (mounted) setState(() => _notes = notes);
    } on StorageException catch (e) {
      if (mounted) _message(e.message);
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> _clearAll() async {
    try {
      await _storage.clearAll();
      if (mounted) {
        setState(() => _notes = []);
        _message('All notes cleared.');
      }
    } on StorageException catch (e) {
      if (mounted) _message(e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'Vortex Notes',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    isDarkMode: widget.isDarkMode,
                    noteCount: _notes.length,
                    onThemeChanged: widget.onThemeChanged,
                    onClearAll: _clearAll,
                  ),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openEditor,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New note'),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadNotes,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Search your notes',
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: _searchController.clear,
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
                Expanded(child: _content()),
              ],
            ),
          ),
        ),
      );

  Widget _content() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: FilledButton.icon(
            onPressed: _loadNotes,
            icon: const Icon(Icons.refresh),
            label: Text(_error!),
          ),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: _visibleNotes.isEmpty
          ? EmptyState(
              onCreate: _openEditor,
              isSearching: _searchController.text.isNotEmpty,
            )
          : ListView.separated(
              key: const ValueKey('notes'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              itemCount: _visibleNotes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (_, index) => NoteCard(
                note: _visibleNotes[index],
                onTap: () => _openDetail(_visibleNotes[index]),
              ),
            ),
    );
  }
}
