import 'package:flutter/foundation.dart';
import 'package:videolooper/data/database_helper.dart';
import 'package:videolooper/models/project.dart';

class ProjectProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  List<Project> _projects = [];
  bool _isLoading = false;
  String _searchTerm = '';

  // Getters
  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  String get searchTerm => _searchTerm;
  int get projectCount => _projects.length;

  // Get filtered projects based on search term
  List<Project> get filteredProjects {
    if (_searchTerm.isEmpty) {
      return _projects;
    }
    return _projects
        .where((project) =>
            project.name.toLowerCase().contains(_searchTerm.toLowerCase()))
        .toList();
  }

  // Initialize provider and load projects
  Future<void> initialize() async {
    await loadProjects();
  }

  // Load all projects from database
  Future<void> loadProjects() async {
    _setLoading(true);

    try {
      _projects = _databaseHelper.getAllProjectsSorted();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading projects: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Create a new project
  Future<void> createProject(Project project) async {
    try {
      await _databaseHelper.createProject(project);
      await loadProjects(); // Refresh the list
    } catch (e) {
      debugPrint('Error creating project: $e');
      rethrow;
    }
  }

  // Update an existing project
  Future<void> updateProject(Project project) async {
    try {
      await _databaseHelper.updateProject(project);
      await loadProjects(); // Refresh the list
    } catch (e) {
      debugPrint('Error updating project: $e');
      rethrow;
    }
  }

  // Delete a project
  Future<void> deleteProject(String projectId) async {
    try {
      await _databaseHelper.deleteProject(projectId);
      await loadProjects(); // Refresh the list
    } catch (e) {
      debugPrint('Error deleting project: $e');
      rethrow;
    }
  }

  // Get a specific project by ID
  Project? getProject(String projectId) {
    return _databaseHelper.getProject(projectId);
  }

  // Search projects
  void searchProjects(String searchTerm) {
    _searchTerm = searchTerm;
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _searchTerm = '';
    notifyListeners();
  }

  // Update project overlay
  Future<void> updateProjectOverlay(
      String projectId, OverlayType overlayType) async {
    try {
      await _databaseHelper.updateProjectOverlay(projectId, overlayType);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating project overlay: $e');
      rethrow;
    }
  }

  // Update project loop settings
  Future<void> updateProjectLoopSettings(
    String projectId, {
    LoopType? loopType,
    int? loopTimes,
    double? loopSpeed,
  }) async {
    try {
      await _databaseHelper.updateProjectLoopSettings(
        projectId,
        loopType: loopType,
        loopTimes: loopTimes,
        loopSpeed: loopSpeed,
      );
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating project loop settings: $e');
      rethrow;
    }
  }

  // Update project music
  Future<void> updateProjectMusic(String projectId, ProjectMusic? music) async {
    try {
      await _databaseHelper.updateProjectMusic(projectId, music);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating project music: $e');
      rethrow;
    }
  }

  // Add text item to project
  Future<void> addTextToProject(
      String projectId, ProjectTextItem textItem) async {
    try {
      await _databaseHelper.addTextToProject(projectId, textItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error adding text to project: $e');
      rethrow;
    }
  }

  // Update text item in project
  Future<void> updateTextInProject(
      String projectId, ProjectTextItem textItem) async {
    try {
      await _databaseHelper.updateTextInProject(projectId, textItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating text in project: $e');
      rethrow;
    }
  }

  // Remove text item from project
  Future<void> removeTextFromProject(String projectId, String textId) async {
    try {
      await _databaseHelper.removeTextFromProject(projectId, textId);
      await loadProjects();
    } catch (e) {
      debugPrint('Error removing text from project: $e');
      rethrow;
    }
  }

  // Add sticker item to project
  Future<void> addStickerToProject(
      String projectId, ProjectStickerItem stickerItem) async {
    try {
      await _databaseHelper.addStickerToProject(projectId, stickerItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error adding sticker to project: $e');
      rethrow;
    }
  }

  // Update sticker item in project
  Future<void> updateStickerInProject(
      String projectId, ProjectStickerItem stickerItem) async {
    try {
      await _databaseHelper.updateStickerInProject(projectId, stickerItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating sticker in project: $e');
      rethrow;
    }
  }

  // Remove sticker item from project
  Future<void> removeStickerFromProject(
      String projectId, String stickerId) async {
    try {
      await _databaseHelper.removeStickerFromProject(projectId, stickerId);
      await loadProjects();
    } catch (e) {
      debugPrint('Error removing sticker from project: $e');
      rethrow;
    }
  }

  // Get recent projects
  List<Project> getRecentProjects(int count) {
    return _databaseHelper.getRecentProjects(count);
  }

  // Export projects to JSON
  List<Map<String, dynamic>> exportProjects() {
    return _databaseHelper.exportProjectsToJson();
  }

  // Import projects from JSON
  Future<void> importProjects(List<Map<String, dynamic>> jsonProjects) async {
    try {
      await _databaseHelper.importProjectsFromJson(jsonProjects);
      await loadProjects();
    } catch (e) {
      debugPrint('Error importing projects: $e');
      rethrow;
    }
  }

  // Delete all projects
  Future<void> deleteAllProjects() async {
    try {
      await _databaseHelper.deleteAllProjects();
      await loadProjects();
    } catch (e) {
      debugPrint('Error deleting all projects: $e');
      rethrow;
    }
  }

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  @override
  void dispose() {
    _databaseHelper.close();
    super.dispose();
  }
}
