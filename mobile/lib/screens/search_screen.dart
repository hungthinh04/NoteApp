import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/note_provider.dart';
import '../providers/tag_provider.dart';
import '../utils/animations.dart';
import 'note_editor_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = context.watch<NoteProvider>();
    final tagProvider = context.watch<TagProvider>();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Tìm kiếm...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (value) {
            noteProvider.setSearchQuery(value.isEmpty ? null : value);
            noteProvider.fetchNotes();
          },
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                noteProvider.setSearchQuery(null);
                noteProvider.fetchNotes();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter by Tags
          if (tagProvider.tags.isNotEmpty)
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: tagProvider.tags.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('Tất cả'),
                        selected: noteProvider.selectedTag == null,
                        onSelected: (selected) {
                          noteProvider.setSelectedTag(null);
                          noteProvider.fetchNotes();
                        },
                      ),
                    );
                  }
                  final tag = tagProvider.tags[index - 1];
                  Color tagColor;
                  try {
                    tagColor = Color(int.parse(
                            tag.color.replaceFirst('#', ''),
                            radix: 16) +
                        0xFF000000);
                  } catch (e) {
                    tagColor = Colors.blue;
                  }
                  final isSelected = noteProvider.selectedTag == tag.name;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(tag.name),
                      selected: isSelected,
                      avatar: CircleAvatar(
                        backgroundColor: tagColor,
                        radius: 10,
                      ),
                      onSelected: (selected) {
                        noteProvider.setSelectedTag(selected ? tag.name : null);
                        noteProvider.fetchNotes();
                      },
                    ),
                  );
                },
              ),
            ),
          const Divider(height: 1),
          // Notes List
          Expanded(
            child: noteProvider.notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off,
                            size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          noteProvider.searchQuery != null ||
                                  noteProvider.selectedTag != null
                              ? 'Không tìm thấy kết quả'
                              : 'Nhập từ khóa để tìm kiếm',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: noteProvider.notes.length,
                    itemBuilder: (context, index) {
                      final note = noteProvider.notes[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: _buildHighlightedText(
                            note.title,
                            noteProvider.searchQuery ?? '',
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHighlightedText(
                                note.contentPreview,
                                noteProvider.searchQuery ?? '',
                              ),
                              if (note.tags.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 4,
                                  children: note.tags.map((tag) {
                                    Color tagColor;
                                    try {
                                      tagColor = Color(int.parse(
                                              tag.color.replaceFirst('#', ''),
                                              radix: 16) +
                                          0xFF000000);
                                    } catch (e) {
                                      tagColor = Colors.blue;
                                    }
                                    return Chip(
                                      label: Text(
                                        tag.name,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      backgroundColor:
                                          tagColor.withOpacity(0.2),
                                      padding: EdgeInsets.zero,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              createSlideRoute(NoteEditorScreen(noteId: note.id)),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightedText(String text, String query) {
    if (query.isEmpty) {
      return Text(text, maxLines: 2, overflow: TextOverflow.ellipsis);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);

    if (index == -1) {
      return Text(text, maxLines: 2, overflow: TextOverflow.ellipsis);
    }

    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(color: Colors.black87),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: const TextStyle(
              backgroundColor: Colors.yellow,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }
}

