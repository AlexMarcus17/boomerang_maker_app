import 'package:hive_flutter/hive_flutter.dart';
import 'package:videolooper/models/project.dart';

class DatabaseHelper {
  static const String _projectBoxName = 'projects';

  // Private instance
  static DatabaseHelper? _instance;

  // Factory constructor to return singleton
  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  DatabaseHelper._internal();

  // Initialize database
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(FontTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(LoopTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(OverlayTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(PositionAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(SizeAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(ProjectTextItemAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(ProjectStickerItemAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(ProjectMusicAdapter());
    }
    if (!Hive.isAdapterRegistered(8)) {
      Hive.registerAdapter(ProjectAdapter());
    }

    // Open boxes
    await Hive.openBox<Project>(_projectBoxName);
  }

  // Get projects box
  Box<Project> get _projectBox => Hive.box<Project>(_projectBoxName);

  // CRUD Operations

  // Create a new project
  Future<void> createProject(Project project) async {
    await _projectBox.put(project.id, project);
  }

  // Get a project by ID
  Project? getProject(String id) {
    return _projectBox.get(id);
  }

  // Get all projects
  List<Project> getAllProjects() {
    return _projectBox.values.toList();
  }

  // Get all projects sorted by creation date (newest first)
  List<Project> getAllProjectsSorted() {
    final projects = _projectBox.values.toList();
    projects.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return projects;
  }

  // Update a project
  Future<void> updateProject(Project project) async {
    final updatedProject = project.copyWith(updatedAt: DateTime.now());
    await _projectBox.put(project.id, updatedProject);
  }

  // Delete a project
  Future<void> deleteProject(String id) async {
    await _projectBox.delete(id);
  }

  // Delete all projects
  Future<void> deleteAllProjects() async {
    await _projectBox.clear();
  }

  // Check if a project exists
  bool projectExists(String id) {
    return _projectBox.containsKey(id);
  }

  // Get project count
  int getProjectCount() {
    return _projectBox.length;
  }

  // Get projects by name (search functionality)
  List<Project> searchProjectsByName(String searchTerm) {
    if (searchTerm.isEmpty) return getAllProjectsSorted();

    final projects = _projectBox.values
        .where((project) =>
            project.name.toLowerCase().contains(searchTerm.toLowerCase()))
        .toList();

    projects.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return projects;
  }

  // Get recent projects (last n projects)
  List<Project> getRecentProjects(int count) {
    final projects = getAllProjectsSorted();
    return projects.take(count).toList();
  }

  // Backup projects to JSON
  List<Map<String, dynamic>> exportProjectsToJson() {
    return _projectBox.values.map((project) => project.toJson()).toList();
  }

  // Import projects from JSON
  Future<void> importProjectsFromJson(
      List<Map<String, dynamic>> jsonProjects) async {
    for (final jsonProject in jsonProjects) {
      final project = Project.fromJson(jsonProject);
      await createProject(project);
    }
  }

  // Update project overlay
  Future<void> updateProjectOverlay(
      String projectId, OverlayType overlayType) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.copyWith(
        overlay: overlayType,
        updatedAt: DateTime.now(),
      );
      await updateProject(updatedProject);
    }
  }

  // Update project loop settings
  Future<void> updateProjectLoopSettings(
    String projectId, {
    LoopType? loopType,
    int? loopTimes,
    double? loopSpeed,
  }) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.copyWith(
        loopType: loopType,
        loopTimes: loopTimes,
        loopSpeed: loopSpeed,
        updatedAt: DateTime.now(),
      );
      await updateProject(updatedProject);
    }
  }

  // Update project music
  Future<void> updateProjectMusic(String projectId, ProjectMusic? music) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.copyWith(
        music: music,
        updatedAt: DateTime.now(),
      );
      await updateProject(updatedProject);
    }
  }

  // Add text item to project
  Future<void> addTextToProject(
      String projectId, ProjectTextItem textItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.addText(textItem);
      await updateProject(updatedProject);
    }
  }

  // Update text item in project
  Future<void> updateTextInProject(
      String projectId, ProjectTextItem textItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.updateText(textItem);
      await updateProject(updatedProject);
    }
  }

  // Remove text item from project
  Future<void> removeTextFromProject(String projectId, String textId) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.removeText(textId);
      await updateProject(updatedProject);
    }
  }

  // Add sticker item to project
  Future<void> addStickerToProject(
      String projectId, ProjectStickerItem stickerItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.addSticker(stickerItem);
      await updateProject(updatedProject);
    }
  }

  // Update sticker item in project
  Future<void> updateStickerInProject(
      String projectId, ProjectStickerItem stickerItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.updateSticker(stickerItem);
      await updateProject(updatedProject);
    }
  }

  // Remove sticker item from project
  Future<void> removeStickerFromProject(
      String projectId, String stickerId) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.removeSticker(stickerId);
      await updateProject(updatedProject);
    }
  }

  // Close database (call this when app is closing)
  Future<void> close() async {
    await _projectBox.close();
  }

  // Listen to box changes (for reactive UI)
  Stream<BoxEvent> get projectChanges => _projectBox.watch();
}
