import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tag_provider.dart';

class TagsManagementScreen extends StatefulWidget {
  const TagsManagementScreen({super.key});

  @override
  State<TagsManagementScreen> createState() => _TagsManagementScreenState();
}

class _TagsManagementScreenState extends State<TagsManagementScreen> {
  final _nameController = TextEditingController();
  String _selectedColor = '#3b82f6';

  final List<Color> _colorOptions = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.teal,
    Colors.indigo,
    Colors.amber,
    Colors.cyan,
  ];

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2)}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showCreateTagDialog() {
    _nameController.clear();
    _selectedColor = '#3b82f6';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tạo Tag mới'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Tên tag',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Chọn màu:'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorOptions.map((color) {
                final hex = _colorToHex(color);
                final isSelected = _selectedColor == hex;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedColor = hex);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.black, width: 3)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_nameController.text.trim().isNotEmpty) {
                final provider = context.read<TagProvider>();
                final success = await provider.createTag(
                  _nameController.text.trim(),
                  _selectedColor,
                );
                if (success && mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã tạo tag')),
                  );
                }
              }
            },
            child: const Text('Tạo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TagProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Tags'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateTagDialog,
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.tags.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.label_outline,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text('Chưa có tag nào'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _showCreateTagDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Tạo tag đầu tiên'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => provider.fetchTags(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.tags.length,
                    itemBuilder: (context, index) {
                      final tag = provider.tags[index];
                      Color tagColor;
                      try {
                        tagColor = Color(int.parse(
                                tag.color.replaceFirst('#', ''),
                                radix: 16) +
                            0xFF000000);
                      } catch (e) {
                        tagColor = Colors.blue;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: tagColor,
                            radius: 20,
                          ),
                          title: Text(tag.name),
                          subtitle: Text('${tag.noteCount} notes'),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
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
                            onSelected: (value) {
                              if (value == 'delete') {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Xóa tag?'),
                                    content: const Text(
                                        'Tag sẽ bị xóa khỏi tất cả notes.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Hủy'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          provider.deleteTag(tag.id).then((success) {
                                            if (success && mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                    content: Text('Đã xóa tag')),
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
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

