import 'package:flutter/foundation.dart';
import '../models/tag_model.dart';
import '../services/tag_service.dart';

class TagProvider with ChangeNotifier {
  TagService? _tagService;
  List<TagModel> _tags = [];
  bool _isLoading = false;
  String? _error;

  List<TagModel> get tags => _tags;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void initialize(String? token) {
    _tagService = TagService(token);
  }

  Future<void> fetchTags() async {
    if (_tagService == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tags = await _tagService!.getTags();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _tags = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTag(String name, String color) async {
    if (_tagService == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _tagService!.createTag(name, color);
      await fetchTags();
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

  Future<bool> updateTag(String id, {String? name, String? color}) async {
    if (_tagService == null) return false;

    try {
      await _tagService!.updateTag(id, name: name, color: color);
      await fetchTags();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTag(String id) async {
    if (_tagService == null) return false;

    try {
      await _tagService!.deleteTag(id);
      await fetchTags();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

