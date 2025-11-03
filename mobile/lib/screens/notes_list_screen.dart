import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/note_provider.dart';
import '../providers/tag_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/tag_chip.dart';
import '../utils/socket_service.dart';
import '../utils/animations.dart';
import 'note_editor_screen.dart';
import 'search_screen.dart';
import 'tags_management_screen.dart';
import 'settings_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final SocketService _socketService = SocketService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final noteProvider = context.read<NoteProvider>();
      final tagProvider = context.read<TagProvider>();

      noteProvider.initialize(authProvider.token);
      tagProvider.initialize(authProvider.token);

      noteProvider.fetchNotes();
      tagProvider.fetchTags();

      // Setup Socket.io
      if (authProvider.user != null) {
        _socketService.onNoteCreated = (data) {
          noteProvider.fetchNotes();
        };
        _socketService.onNoteUpdated = (data) {
          noteProvider.fetchNotes();
        };
        _socketService.onNoteDeleted = (data) {
          noteProvider.fetchNotes();
        };
        _socketService.connect(authProvider.user!.id);
      }
    });
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<NoteProvider>(
          builder: (context, provider, child) {
            return Text(provider.showTrash ? 'Thùng rác' : 'Notes');
          },
        ),
        actions: [
          Consumer<NoteProvider>(
            builder: (context, provider, child) {
              if (provider.showTrash) {
                return IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: 'Quay lại',
                  onPressed: () {
                    provider.setShowTrash(false);
                    provider.fetchNotes();
                  },
                );
              }
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.label),
                    tooltip: 'Quản lý Tags',
                    onPressed: () {
                      Navigator.push(
                        context,
                        createSlideRoute(const TagsManagementScreen()),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      Navigator.push(
                        context,
                        createSlideRoute(const SearchScreen()),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          PopupMenuButton<String>(
            itemBuilder: (context) {
              final provider = context.read<NoteProvider>();
              return [
                PopupMenuItem<String>(
                  value: provider.showTrash ? 'notes' : 'trash',
                  child: Text(provider.showTrash ? 'Notes' : 'Trash'),
                ),
                const PopupMenuItem<String>(
                  value: 'tags',
                  child: Row(
                    children: [
                      Icon(Icons.label),
                      SizedBox(width: 8),
                      Text('Quản lý Tags'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'theme',
                  child: Row(
                    children: [
                      Icon(Icons.palette),
                      SizedBox(width: 8),
                      Text('Theme'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings),
                      SizedBox(width: 8),
                      Text('Cài đặt'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Text('Logout'),
                ),
              ];
            },
            onSelected: (value) {
              final noteProvider = context.read<NoteProvider>();
              final authProvider = context.read<AuthProvider>();

              if (value == 'trash') {
                noteProvider.setShowTrash(true);
                noteProvider.fetchNotes();
              } else if (value == 'notes') {
                noteProvider.setShowTrash(false);
                noteProvider.fetchNotes();
              } else if (value == 'tags') {
                Navigator.push(
                  context,
                  createSlideRoute(const TagsManagementScreen()),
                );
              } else if (value == 'theme') {
                _showThemeDialog(context);
              } else if (value == 'settings') {
                Navigator.push(
                  context,
                  createSlideRoute(const SettingsScreen()),
                );
              } else if (value == 'logout') {
                authProvider.logout().then((_) {
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                });
              }
            },
          ),
        ],
      ),
      body: Consumer<NoteProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(provider.error!),
                  ElevatedButton(
                    onPressed: () {
                      provider.clearError();
                      provider.fetchNotes();
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          if (provider.notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    provider.showTrash ? Icons.delete_outline : Icons.note_add,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(provider.showTrash
                      ? 'Thùng rác trống'
                      : 'Chưa có ghi chú nào'),
                  if (!provider.showTrash) ...[
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NoteEditorScreen(),
                          ),
                        ).then((_) {
                          provider.fetchNotes();
                        });
                      },
                      child: const Text('Tạo ghi chú mới'),
                    ),
                  ],
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchNotes(),
            child: ListView.builder(
              itemCount: provider.notes.length,
              itemBuilder: (context, index) {
                final note = provider.notes[index];
                return Dismissible(
                  key: Key(note.id),
                  direction: provider.showTrash
                      ? DismissDirection.endToStart
                      : DismissDirection.horizontal,
                  background: Container(
                    color: provider.showTrash ? Colors.red : Colors.orange,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: Icon(
                      provider.showTrash ? Icons.delete_forever : Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  secondaryBackground: Container(
                    color: Colors.green,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    child: const Icon(
                      Icons.restore,
                      color: Colors.white,
                    ),
                  ),
                  confirmDismiss: (direction) async {
                    if (provider.showTrash) {
                      // Ở Trash: Swipe trái -> Restore, Swipe phải -> Xóa vĩnh viễn
                      if (direction == DismissDirection.startToEnd) {
                        // Swipe trái sang phải - Restore
                        final success = await provider.restoreNote(note.id);
                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Đã khôi phục')),
                          );
                        }
                        return success;
                      } else {
                        // Swipe phải sang trái - Xóa vĩnh viễn
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Xóa vĩnh viễn?'),
                            content: const Text(
                                'Bạn có chắc chắn muốn xóa vĩnh viễn ghi chú này?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Hủy'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(
                                    foregroundColor: Colors.red),
                                child: const Text('Xóa'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          final success =
                              await provider.deletePermanent(note.id);
                          if (success && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Đã xóa vĩnh viễn')),
                            );
                          }
                          return success;
                        }
                        return false;
                      }
                    } else {
                      // Ở Notes: Swipe phải -> Xóa vào trash
                      if (direction == DismissDirection.startToEnd) {
                        // Swipe trái không làm gì ở Notes
                        return false;
                      }
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Xóa ghi chú?'),
                          content: const Text(
                              'Ghi chú sẽ được chuyển vào thùng rác.'),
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
                      if (confirm == true) {
                        final success = await provider.deleteNote(note.id);
                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Đã chuyển vào thùng rác')),
                          );
                        }
                        return success;
                      }
                      return false;
                    }
                  },
                  child: Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Hero(
                      tag: 'note_${note.id}',
                      child: Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: note.isPinned
                              ? const Icon(Icons.push_pin, color: Colors.blue)
                              : null,
                          title: Text(
                            note.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.contentPreview,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (note.tags.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: note.tags.map((tag) {
                                    return TagChip(
                                      tag: tag,
                                      onTap: () {
                                        provider.setSelectedTag(tag.name);
                                        provider.fetchNotes();
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                child: Row(
                                  children: [
                                    Icon(note.isPinned
                                        ? Icons.push_pin
                                        : Icons.push_pin_outlined),
                                    const SizedBox(width: 8),
                                    Text(note.isPinned ? 'Bỏ ghim' : 'Ghim'),
                                  ],
                                ),
                                onTap: () {
                                  Future.delayed(Duration.zero, () {
                                    provider.togglePin(note.id);
                                  });
                                },
                              ),
                              if (provider.showTrash)
                                PopupMenuItem(
                                  child: const Row(
                                    children: [
                                      Icon(Icons.restore, color: Colors.green),
                                      SizedBox(width: 8),
                                      Text('Khôi phục'),
                                    ],
                                  ),
                                  onTap: () {
                                    Future.delayed(Duration.zero, () {
                                      provider
                                          .restoreNote(note.id)
                                          .then((success) {
                                        if (success && mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                                content: Text('Đã khôi phục')),
                                          );
                                        }
                                      });
                                    });
                                  },
                                ),
                              PopupMenuItem(
                                child: Row(
                                  children: [
                                    Icon(
                                      provider.showTrash
                                          ? Icons.delete_forever
                                          : Icons.delete,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      provider.showTrash
                                          ? 'Xóa vĩnh viễn'
                                          : 'Xóa',
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Future.delayed(Duration.zero, () {
                                    if (provider.showTrash) {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Xóa vĩnh viễn?'),
                                          content: const Text(
                                              'Bạn có chắc chắn muốn xóa vĩnh viễn?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: const Text('Hủy'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                provider
                                                    .deletePermanent(note.id)
                                                    .then((success) {
                                                  if (success && mounted) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      const SnackBar(
                                                          content: Text(
                                                              'Đã xóa vĩnh viễn')),
                                                    );
                                                  }
                                                });
                                              },
                                              style: TextButton.styleFrom(
                                                  foregroundColor: Colors.red),
                                              child: const Text('Xóa'),
                                            ),
                                          ],
                                        ),
                                      );
                                    } else {
                                      provider
                                          .deleteNote(note.id)
                                          .then((success) {
                                        if (success && mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                                content: Text(
                                                    'Đã chuyển vào thùng rác')),
                                          );
                                        }
                                      });
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              createSlideRoute(
                                  NoteEditorScreen(noteId: note.id)),
                            ).then((_) {
                              // Refresh sau khi edit
                              provider.fetchNotes();
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: Consumer<NoteProvider>(
        builder: (context, provider, child) {
          // Ẩn nút tạo mới khi đang xem Trash
          if (provider.showTrash) {
            return const SizedBox.shrink();
          }
          return FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                createSlideRoute(const NoteEditorScreen()),
              ).then((_) {
                // Refresh sau khi tạo note
                provider.fetchNotes();
              });
            },
            icon: const Icon(Icons.add),
            label: const Text('Ghi chú mới'),
          );
        },
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Light'),
              value: 'light',
              groupValue: themeProvider.themeName,
              onChanged: (value) {
                themeProvider.setTheme(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Dark'),
              value: 'dark',
              groupValue: themeProvider.themeName,
              onChanged: (value) {
                themeProvider.setTheme(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Sepia'),
              value: 'sepia',
              groupValue: themeProvider.themeName,
              onChanged: (value) {
                themeProvider.setTheme(value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
