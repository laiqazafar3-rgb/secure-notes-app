import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

// ---------------------------------------------------------------
// STORAGE: encrypted local database (Hive + AES)
// ---------------------------------------------------------------
class StorageService {
  static const _secure = FlutterSecureStorage();
  static late Box box;

  static Future<void> init() async {
    await Hive.initFlutter();

    // Make an encryption key once and keep it in Keystore/Keychain
    var keyString = await _secure.read(key: 'hive_key');
    if (keyString == null) {
      final key = Hive.generateSecureKey();
      keyString = base64UrlEncode(key);
      await _secure.write(key: 'hive_key', value: keyString);
    }

    box = await Hive.openBox(
      'notes',
      encryptionCipher: HiveAesCipher(base64Url.decode(keyString)),
    );
  }

  // CREATE
  static Future<void> addNote(String title, String body) async {
    await box.add({
      'title': title,
      'body': body,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // READ (newest first)
  static List<MapEntry<dynamic, dynamic>> getNotes() {
    final list = box.toMap().entries.toList();
    list.sort((a, b) =>
        (b.value['date'] as String).compareTo(a.value['date'] as String));
    return list;
  }

  // UPDATE
  static Future<void> updateNote(dynamic key, String title, String body) async {
    await box.put(key, {
      'title': title,
      'body': body,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // DELETE
  static Future<void> deleteNote(dynamic key) async {
    await box.delete(key);
  }
}

// ---------------------------------------------------------------
// APP ENTRY
// ---------------------------------------------------------------
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ---------------------------------------------------------------
// HOME SCREEN: list, search, delete
// ---------------------------------------------------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String query = '';

  Future<void> openForm({dynamic key, Map? note}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoteFormPage(noteKey: key, note: note),
      ),
    );
    if (mounted) setState(() {}); // refresh list after returning
  }

  Future<bool> confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase();
    final notes = StorageService.getNotes().where((e) {
      final title = (e.value['title'] as String).toLowerCase();
      final body = (e.value['body'] as String).toLowerCase();
      return title.contains(q) || body.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Secure Notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          // keeps layout nice on tablets / wide screens
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search notes',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? const Center(
                        child: Text('No notes yet. Tap + to add one.'),
                      )
                    : ListView.builder(
                        itemCount: notes.length,
                        itemBuilder: (context, i) {
                          final entry = notes[i];
                          final note = entry.value as Map;
                          return Dismissible(
                            key: ValueKey(entry.key),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (_) => confirmDelete(),
                            onDismissed: (_) async {
                              await StorageService.deleteNote(entry.key);
                              if (mounted) setState(() {});
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              child: ListTile(
                                title: Text(note['title']),
                                subtitle: Text(
                                  note['body'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () =>
                                    openForm(key: entry.key, note: note),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    if (await confirmDelete()) {
                                      await StorageService.deleteNote(
                                          entry.key);
                                      if (mounted) setState(() {});
                                    }
                                  },
                                ),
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
}

// ---------------------------------------------------------------
// ADD / EDIT SCREEN: form with validation
// ---------------------------------------------------------------
class NoteFormPage extends StatefulWidget {
  final dynamic noteKey; // null = new note, otherwise editing
  final Map? note;
  const NoteFormPage({super.key, this.noteKey, this.note});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;

  bool get isEditing => widget.noteKey != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?['title'] ?? '');
    _body = TextEditingController(text: widget.note?['body'] ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (isEditing) {
      await StorageService.updateNote(
          widget.noteKey, _title.text.trim(), _body.text.trim());
    } else {
      await StorageService.addNote(_title.text.trim(), _body.text.trim());
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Note' : 'New Note')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _title,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter a title'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _body,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Note',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please write something'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: Text(isEditing ? 'Update' : 'Save'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
