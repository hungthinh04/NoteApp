import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../services/note_service.dart';

class NoteProvider with ChangeNotifier {
  NoteService? _noteService;
  List<NoteModel> _notes = [];
  bool _isLoading = false;
  String? _error;
  String? _searchQuery;
  String? _selectedTag;
  bool _showTrash = false;

  List<NoteModel> get notes => _notes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get searchQuery => _searchQuery;
  String? get selectedTag => _selectedTag;
  bool get showTrash => _showTrash;

  void initialize(String? token) {
    _noteService = NoteService(token);
  }

  NoteService? get noteService => _noteService;

  Future<void> fetchNotes() async {
    if (_noteService == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notes = await _noteService!.getNotes(
        search: _searchQuery,
        tag: _selectedTag,
        trash: _showTrash,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      _notes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createNote(Map<String, dynamic> data) async {
    if (_noteService == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _noteService!.createNote(data);
      // Tự động tắt trash filter khi tạo note mới
      if (_showTrash) {
        _showTrash = false;
      }
      await fetchNotes();
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateNote(String id, Map<String, dynamic> data) async {
    if (_noteService == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _noteService!.updateNote(id, data);
      await fetchNotes();
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteNote(String id) async {
    if (_noteService == null) return false;

    try {
      await _noteService!.deleteNote(id);
      await fetchNotes();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> restoreNote(String id) async {
    if (_noteService == null) return false;

    try {
      await _noteService!.restoreNote(id);
      await fetchNotes();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePermanent(String id) async {
    if (_noteService == null) return false;

    try {
      await _noteService!.deletePermanent(id);
      await fetchNotes();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> togglePin(String id) async {
    if (_noteService == null) return false;

    try {
      await _noteService!.togglePin(id);
      await fetchNotes();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedTag(String? tag) {
    _selectedTag = tag;
    notifyListeners();
  }

  void setShowTrash(bool show) {
    _showTrash = show;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = null;
    _selectedTag = null;
    _showTrash = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
