import 'package:flutter/material.dart';

class MarkdownToolbar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback? onPreviewToggle;
  final bool showPreview;
  final VoidCallback? onImagePick;

  const MarkdownToolbar({
    super.key,
    required this.controller,
    this.onPreviewToggle,
    this.showPreview = false,
    this.onImagePick,
  });

  void _insertText(String insertText, {bool withSelection = false}) {
    final value = controller.value;
    final text = controller.text;
    final selection = value.selection;

    String newText;
    TextSelection newSelection;

    if (withSelection && selection.isValid && !selection.isCollapsed) {
      // Wrap selection
      newText = text.replaceRange(
        selection.start,
        selection.end,
        text.substring(selection.start, selection.end),
      );
      newSelection = TextSelection(
        baseOffset: selection.start,
        extentOffset: selection.end,
      );
    } else {
      // Insert at cursor
      final before = text.substring(0, selection.baseOffset);
      final after = text.substring(selection.extentOffset);
      newText = '$before$insertText$after';
      newSelection = TextSelection.collapsed(
        offset: selection.baseOffset + insertText.length,
      );
    }

    controller.value = TextEditingValue(
      text: newText,
      selection: newSelection,
    );
  }

  void _wrapText(String prefix, String suffix) {
    final value = controller.value;
    final text = controller.text;
    final selection = value.selection;

    if (!selection.isValid) return;

    String newText;
    TextSelection newSelection;

    if (selection.isCollapsed) {
      // Insert at cursor
      final before = text.substring(0, selection.baseOffset);
      final after = text.substring(selection.extentOffset);
      newText = '$before$prefix$suffix$after';
      newSelection = TextSelection.collapsed(
        offset: selection.baseOffset + prefix.length,
      );
    } else {
      // Wrap selection
      final selected = text.substring(selection.start, selection.end);
      final before = text.substring(0, selection.start);
      final after = text.substring(selection.end);
      newText = '$before$prefix$selected$suffix$after';
      newSelection = TextSelection(
        baseOffset: selection.start,
        extentOffset: selection.end + prefix.length + suffix.length,
      );
    }

    controller.value = TextEditingValue(
      text: newText,
      selection: newSelection,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildButton(
              icon: Icons.format_bold,
              tooltip: 'Bold',
              onTap: () => _wrapText('**', '**'),
            ),
            _buildButton(
              icon: Icons.format_italic,
              tooltip: 'Italic',
              onTap: () => _wrapText('*', '*'),
            ),
            _buildButton(
              icon: Icons.format_strikethrough,
              tooltip: 'Strikethrough',
              onTap: () => _wrapText('~~', '~~'),
            ),
            _buildButton(
              icon: Icons.code,
              tooltip: 'Code',
              onTap: () => _wrapText('`', '`'),
            ),
            _buildButton(
              icon: Icons.title,
              tooltip: 'Heading',
              onTap: () => _insertText('## '),
            ),
            _buildButton(
              icon: Icons.format_list_bulleted,
              tooltip: 'Bullet List',
              onTap: () => _insertText('- '),
            ),
            _buildButton(
              icon: Icons.format_list_numbered,
              tooltip: 'Numbered List',
              onTap: () => _insertText('1. '),
            ),
            _buildButton(
              icon: Icons.link,
              tooltip: 'Link',
              onTap: () => _wrapText('[', '](url)'),
            ),
            _buildButton(
              icon: Icons.image,
              tooltip: 'Image',
              onTap: onImagePick ?? () {},
            ),
            _buildButton(
              icon: showPreview ? Icons.edit : Icons.preview,
              tooltip: showPreview ? 'Edit Mode' : 'Preview',
              onTap: onPreviewToggle ?? () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, size: 20),
          ),
        ),
      ),
    );
  }
}

