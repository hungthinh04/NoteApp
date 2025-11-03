import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/note_provider.dart';
import '../providers/tag_provider.dart';
import '../providers/auth_provider.dart';
import '../services/export_service.dart';
import '../widgets/markdown_toolbar.dart';
import '../utils/note_linker.dart';
import '../models/note_model.dart';

class NoteEditorScreen extends StatefulWidget {
  final String? noteId;

  const NoteEditorScreen({super.key, this.noteId});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isLoading = true;
  List<String> _selectedTags = [];
  Timer? _autosaveTimer;
  bool _hasChanges = false;
  bool _showPreview = false;
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _selectedImages = [];
  List<NoteModel> _availableNotes = [];
  String? _currentLinkQuery;

  @override
  void initState() {
    super.initState();

    if (widget.noteId != null) {
      _loadNote();
    } else {
      _isLoading = false;
    }

    // Add listeners after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleController.addListener(_startAutosave);
      _contentController.addListener(_startAutosave);

      // Initialize tag provider if needed
      if (widget.noteId == null) {
        final tagProvider = context.read<TagProvider>();
        final authProvider = context.read<AuthProvider>();
        if (authProvider.token != null) {
          tagProvider.initialize(authProvider.token);
          tagProvider.fetchTags();
        }
      }

      // Load notes for linking
      _loadNotesForLinking();
    });
  }

  Future<void> _loadNotesForLinking() async {
    final provider = context.read<NoteProvider>();
    if (provider.noteService != null) {
      try {
        final notes = await provider.noteService!.getNotes();
        setState(() {
          _availableNotes = notes.where((n) => n.id != widget.noteId).toList();
        });
      } catch (e) {
        // Silent fail
      }
    }
  }

  Future<void> _loadNote() async {
    final provider = context.read<NoteProvider>();
    final tagProvider = context.read<TagProvider>();
    final authProvider = context.read<AuthProvider>();

    // Initialize tag provider if needed
    if (!tagProvider.tags.isNotEmpty) {
      tagProvider.initialize(authProvider.token);
      await tagProvider.fetchTags();
    }

    try {
      final note = await provider.noteService!.getNoteById(widget.noteId!);
      _titleController.text = note.title;
      _contentController.text = note.content;
      _selectedTags = note.tags.map((tag) => tag.name).toList();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi tải ghi chú: ${e.toString()}')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startAutosave() {
    _autosaveTimer?.cancel();
    _hasChanges = true;

    _autosaveTimer = Timer(const Duration(seconds: 2), () {
      if (_hasChanges && widget.noteId != null) {
        _autosave();
      }
    });
  }

  Future<void> _autosave() async {
    if (!_hasChanges || widget.noteId == null) return;

    final provider = context.read<NoteProvider>();
    await provider.updateNote(widget.noteId!, {
      'title': _titleController.text.trim(),
      'content': _contentController.text.trim(),
      'tags': _selectedTags,
    });

    _hasChanges = false;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã tự động lưu'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _save() async {
    final provider = context.read<NoteProvider>();

    final success = widget.noteId == null
        ? await provider.createNote({
            'title': _titleController.text.trim(),
            'content': _contentController.text.trim(),
            'tags': _selectedTags,
          })
        : await provider.updateNote(widget.noteId!, {
            'title': _titleController.text.trim(),
            'content': _contentController.text.trim(),
            'tags': _selectedTags,
          });

    if (success && mounted) {
      Navigator.pop(context, true); // Return true để biết đã save thành công
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Lỗi khi lưu'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ghi chú'),
        actions: [
          if (widget.noteId != null)
            PopupMenuButton(
              icon: const Icon(Icons.more_vert),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'export',
                  child: Row(
                    children: [
                      Icon(Icons.download),
                      SizedBox(width: 8),
                      Text('Xuất file'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Xóa', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) async {
                if (value == 'delete') {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Xóa ghi chú?'),
                      content:
                          const Text('Ghi chú sẽ được chuyển vào thùng rác.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Hủy'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.orange),
                          child: const Text('Xóa'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && mounted) {
                    final provider = context.read<NoteProvider>();
                    final success = await provider.deleteNote(widget.noteId!);
                    if (success) {
                      Navigator.pop(context);
                    }
                  }
                } else if (value == 'export') {
                  _showExportDialog(context);
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _save,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Hero(
              tag: widget.noteId != null ? 'note_${widget.noteId}' : 'new_note',
              child: Material(
                color: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          hintText: 'Tiêu đề',
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      // Tags Section
                      Consumer<TagProvider>(
                        builder: (context, tagProvider, child) {
                          if (tagProvider.tags.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Container(
                            height: 60,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                ...tagProvider.tags.map((tag) {
                                  final isSelected =
                                      _selectedTags.contains(tag.name);
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text(tag.name),
                                      selected: isSelected,
                                      avatar: CircleAvatar(
                                        backgroundColor: _parseColor(tag.color),
                                        radius: 10,
                                      ),
                                      onSelected: (selected) {
                                        setState(() {
                                          if (selected) {
                                            _selectedTags.add(tag.name);
                                          } else {
                                            _selectedTags.remove(tag.name);
                                          }
                                          _hasChanges = true;
                                          if (widget.noteId != null) {
                                            _startAutosave();
                                          }
                                        });
                                      },
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      Expanded(
                        child: _showPreview
                            ? Markdown(
                                data: _contentController.text.isEmpty
                                    ? '*Chưa có nội dung*'
                                    : _contentController.text,
                                styleSheet: MarkdownStyleSheet(
                                  p: const TextStyle(fontSize: 16),
                                  h1: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  h2: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  code: TextStyle(
                                    backgroundColor: Colors.grey[200],
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              )
                            : Column(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _contentController,
                                      decoration: const InputDecoration(
                                        hintText:
                                            'Nội dung (hỗ trợ Markdown, gõ [[ để link notes)',
                                        border: InputBorder.none,
                                      ),
                                      maxLines: null,
                                      expands: true,
                                      textAlignVertical: TextAlignVertical.top,
                                      onChanged: (text) {
                                        _checkForNoteLink(text);
                                      },
                                    ),
                                  ),
                                  // Note link suggestions
                                  if (_currentLinkQuery != null &&
                                      _currentLinkQuery!.isNotEmpty)
                                    Container(
                                      height: 150,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        border: Border(
                                          top: BorderSide(
                                            color: Colors.grey[300]!,
                                          ),
                                        ),
                                      ),
                                      child: ListView.builder(
                                        itemCount: NoteLinker.findMatchingNotes(
                                                _currentLinkQuery!,
                                                _availableNotes)
                                            .length,
                                        itemBuilder: (context, index) {
                                          final note =
                                              NoteLinker.findMatchingNotes(
                                                  _currentLinkQuery!,
                                                  _availableNotes)[index];
                                          return ListTile(
                                            title: Text(note.title),
                                            onTap: () {
                                              _insertNoteLink(note.title);
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  // Image previews
                                  if (_selectedImages.isNotEmpty)
                                    Container(
                                      height: 100,
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        border: Border(
                                          top: BorderSide(
                                            color: Colors.grey[300]!,
                                          ),
                                        ),
                                      ),
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: _selectedImages.length,
                                        itemBuilder: (context, index) {
                                          return Stack(
                                            children: [
                                              Container(
                                                margin: const EdgeInsets.only(
                                                    right: 8),
                                                width: 80,
                                                height: 80,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  image: DecorationImage(
                                                    image: FileImage(
                                                        _selectedImages[index]),
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                top: 0,
                                                right: 0,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      _selectedImages
                                                          .removeAt(index);
                                                    });
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(4),
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Colors.red,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons.close,
                                                      size: 16,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              ),
                      ),
                      MarkdownToolbar(
                        controller: _contentController,
                        showPreview: _showPreview,
                        onPreviewToggle: () {
                          setState(() {
                            _showPreview = !_showPreview;
                          });
                        },
                        onImagePick: _pickImage,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  void _showExportDialog(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final exportService = ExportService(authProvider.token);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xuất ghi chú'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Markdown (.md)'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  await exportService.exportMarkdown(widget.noteId!);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('HTML (.html)'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  await exportService.exportHTML(widget.noteId!);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('PDF (.pdf)'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  await exportService.exportPDF(widget.noteId!);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      return Color(
          int.parse(colorString.replaceFirst('#', ''), radix: 16) + 0xFF000000);
    } catch (e) {
      return Colors.blue;
    }
  }

  void _checkForNoteLink(String text) {
    final cursorPos = _contentController.selection.baseOffset;
    if (cursorPos > 0) {
      final beforeCursor = text.substring(0, cursorPos);
      final lastBracket = beforeCursor.lastIndexOf('[[');

      if (lastBracket != -1) {
        final afterBracket = beforeCursor.substring(lastBracket + 2);
        if (!afterBracket.contains(']]')) {
          setState(() {
            _currentLinkQuery = afterBracket;
          });
          return;
        }
      }
    }

    if (_currentLinkQuery != null) {
      setState(() {
        _currentLinkQuery = null;
      });
    }
  }

  void _insertNoteLink(String title) {
    final text = _contentController.text;
    final cursorPos = _contentController.selection.baseOffset;
    final beforeCursor = text.substring(0, cursorPos);
    final lastBracket = beforeCursor.lastIndexOf('[[');

    if (lastBracket != -1) {
      final afterCursor = text.substring(cursorPos);
      final newText = text.substring(0, lastBracket) +
          '[[$title]]' +
          afterCursor.replaceFirst(RegExp(r'.*?\]\]'), '');

      _contentController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: lastBracket + '[[$title]]'.length,
        ),
      );
    }

    setState(() {
      _currentLinkQuery = null;
    });
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImages.add(File(image.path));
        });

        // Insert image markdown
        final imagePath = image.path;
        final imageName = imagePath.split('/').last;
        final markdown = '![$imageName]($imagePath)\n';

        final text = _contentController.text;
        final cursorPos = _contentController.selection.baseOffset;
        final newText =
            text.substring(0, cursorPos) + markdown + text.substring(cursorPos);

        _contentController.value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(
            offset: cursorPos + markdown.length,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi chọn ảnh: ${e.toString()}')),
        );
      }
    }
  }
}
