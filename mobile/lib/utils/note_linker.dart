import '../models/note_model.dart';

class NoteLinker {
  // Extract all [[links]] from text
  static List<String> extractLinks(String text) {
    final regex = RegExp(r'\[\[([^\]]+)\]\]');
    final matches = regex.allMatches(text);
    return matches.map((m) => m.group(1)!).toList();
  }

  // Convert note title to link format
  static String createLink(String title) {
    return '[[$title]]';
  }

  // Find matching notes for autocomplete
  static List<NoteModel> findMatchingNotes(
    String query,
    List<NoteModel> allNotes,
  ) {
    if (query.isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    return allNotes.where((note) {
      return note.title.toLowerCase().contains(lowerQuery);
    }).take(5).toList();
  }

  // Replace [[link]] with actual link or keep as text
  static String processLinks(String text, List<NoteModel> notes) {
    final regex = RegExp(r'\[\[([^\]]+)\]\]');
    
    return text.replaceAllMapped(regex, (match) {
      final linkText = match.group(1)!;
      final matchingNote = notes.firstWhere(
        (note) => note.title.toLowerCase() == linkText.toLowerCase(),
        orElse: () => NoteModel(
          id: '',
          title: '',
          content: '',
          contentPreview: '',
          tags: [],
          isPinned: false,
          isDeleted: false,
          wordCount: 0,
          lastEdited: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      
      if (matchingNote.id.isNotEmpty) {
        return '[[$linkText]](${matchingNote.id})';
      }
      return '[[$linkText]]';
    });
  }
}

