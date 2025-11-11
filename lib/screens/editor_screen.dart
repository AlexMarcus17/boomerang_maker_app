import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:text_editor/text_editor.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:videolooper/models/project.dart';
import 'package:videolooper/models/model_converters.dart';
import 'package:videolooper/providers/project_provider.dart';
import 'package:videolooper/screens/sticker_selection_screen.dart';
import 'package:videolooper/widgets/draggable_sticker.dart';
import 'package:videolooper/widgets/draggable_text.dart';
import 'package:videolooper/widgets/audio_waveform_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:videolooper/utils.dart';
import 'dart:ui' as ui;

enum EditMode { loop, overlays, text, stickers, music }

class EditorScreen extends StatefulWidget {
  final Project project;
  const EditorScreen({super.key, required this.project});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final GlobalKey _overlayRepaintKey = GlobalKey();
  int _musicStartPoint = 0;
  bool _isMusicImported = false;
  bool _isLoadingMusic = false;
  String? _musicPath;
  final List<TextItem> _textItems = [];
  final List<StickerItem> _stickerItems = [];
  final List<String> fontNames = [
    'Default',
    'Brush',
    'Bubble',
    'Cacao',
    'Caramel',
    'Carnival',
    'Cartoon',
    'Cereal',
    'Cheese',
    'Chips',
    'Corn',
    'Dessert',
    'Garden',
    'Giggle',
    'Glue',
    'Jelly',
    'Lobster',
    'Magical',
    'Milk',
    'Morning',
    'Pancake',
    'Peace',
    'Playball',
    'Shiny',
    'Stone',
    'Trivia',
    'Water',
  ];
  bool _isExporting = false;
  double _exportProgress = 0.0;
  late VideoPlayerController _controller;
  late PageController _pageController;
  late Project _currentProject;

  EditMode _currentMode = EditMode.loop;
  LoopType _loopType = LoopType.boomerang;
  int _loopCount = 3;
  double _loopSpeed = 1.0;

  static const List<double> availableLoopSpeeds = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.5,
    2.0,
    2.5,
    3.0
  ];

  @override
  void initState() {
    super.initState();
    _currentProject = widget.project;
    _pageController = PageController(initialPage: EditMode.loop.index);
    _loadProjectData();
    _initializeVideo();
  }

  void _loadProjectData() {
    // Load loop settings from project
    _loopType = widget.project.loopType;
    _loopCount = widget.project.loopTimes;
    _loopSpeed = widget.project.loopSpeed;

    // Load text items from project
    _textItems.clear();
    _textItems.addAll(widget.project.texts
        .map((projectText) =>
            ModelConverters.projectTextItemToTextItem(projectText))
        .toList());

    // Load sticker items from project
    _stickerItems.clear();
    _stickerItems.addAll(widget.project.stickers
        .map((projectSticker) =>
            ModelConverters.projectStickerItemToStickerItem(projectSticker))
        .toList());

    // Load music from project
    if (widget.project.music != null) {
      _musicPath = widget.project.music!.filePath;
      _musicStartPoint = widget.project.music!.startTimeMilliseconds;
      _isMusicImported = true;
    }
  }

  Future<void> _initializeVideo() async {
    // Choose the correct video path based on the loaded loop type
    String videoPath = switch (_loopType) {
      LoopType.forward => _currentProject.videoPath,
      LoopType.backward => _currentProject.reversedVideoPath,
      LoopType.pingpong => _currentProject.pingpongVideoPath,
      LoopType.boomerang => _currentProject.boomerangVideoPath,
    };

    _controller = VideoPlayerController.file(File(videoPath));
    await _controller.initialize();
    _controller.setLooping(true);
    _controller.setPlaybackSpeed(_loopSpeed);
    setState(() {});
    _controller.play();
  }

  Future<void> _changeLoopType(LoopType type) async {
    if (_loopType == type) return;
    _loopType = type;

    String path = switch (type) {
      LoopType.forward => _currentProject.videoPath,
      LoopType.backward => _currentProject.reversedVideoPath,
      LoopType.pingpong => _currentProject.pingpongVideoPath,
      LoopType.boomerang => _currentProject.boomerangVideoPath,
    };

    final newController = VideoPlayerController.file(File(path));
    await newController.initialize();
    await _controller.pause();
    _controller.dispose();

    newController.setLooping(true);
    newController.setPlaybackSpeed(_loopSpeed);

    setState(() {
      _controller = newController;
    });

    _controller.play();

    // Update in database
    context.read<ProjectProvider>().updateProjectLoopSettings(
          widget.project.id,
          loopType: type,
        );
  }

  void _changeSpeed(bool increase) {
    int index = availableLoopSpeeds.indexOf(_loopSpeed);
    int newIndex = index + (increase ? 1 : -1);
    if (newIndex >= 0 && newIndex < availableLoopSpeeds.length) {
      setState(() {
        _loopSpeed = availableLoopSpeeds[newIndex];
        _controller.setPlaybackSpeed(_loopSpeed);
      });

      // Update in database
      context.read<ProjectProvider>().updateProjectLoopSettings(
            widget.project.id,
            loopSpeed: _loopSpeed,
          );
    }
  }

  void _changeLoopCount(bool increase) {
    setState(() {
      _loopCount = (_loopCount + (increase ? 1 : -1)).clamp(1, 10);
    });

    // Update in database
    context.read<ProjectProvider>().updateProjectLoopSettings(
          widget.project.id,
          loopTimes: _loopCount,
        );
  }

  void _changeOverlay(OverlayType newOverlay) {
    setState(() {
      widget.project.changeOverlay(newOverlay);
      _currentProject.changeOverlay(newOverlay);
    });

    // Update in database
    context
        .read<ProjectProvider>()
        .updateProjectOverlay(widget.project.id, newOverlay);
  }

  TextItem? _selectedTextItem;
  StickerItem? _selectedStickerItem;

  void _addStickerItem() async {
    final selectedStickerPath = await Navigator.of(context).push<StickerPath>(
      CupertinoPageRoute(
        builder: (context) => const StickerSelectionScreen(),
      ),
    );

    if (selectedStickerPath != null) {
      setState(() {
        final newSticker = StickerItem(
          id: DateTime.now()
              .millisecondsSinceEpoch
              .toString(), // Generate ID immediately
          imagePath: selectedStickerPath.path,
          isCustom: selectedStickerPath.isCustom,
          position: const Offset(50, 50),
          rotation: 0.0,
          scale: 1.0,
        );
        _stickerItems.add(newSticker);
        _selectedStickerItem = newSticker;
        _selectedTextItem = null; // Deselect text when selecting sticker
      });

      // Add to database
      final projectStickerItem =
          ModelConverters.stickerItemToProjectStickerItem(_stickerItems.last);
      context
          .read<ProjectProvider>()
          .addStickerToProject(widget.project.id, projectStickerItem);
    }
  }

  void _updateStickerItem(StickerItem oldItem, StickerItem newItem) {
    setState(() {
      final index = _stickerItems.indexOf(oldItem);
      if (index != -1) {
        _stickerItems[index] = newItem;
        if (_selectedStickerItem == oldItem) {
          _selectedStickerItem = newItem;
        }
      }
    });

    // Update in database
    final projectStickerItem =
        ModelConverters.stickerItemToProjectStickerItem(newItem);
    context
        .read<ProjectProvider>()
        .updateStickerInProject(widget.project.id, projectStickerItem);
  }

  void _deleteStickerItem(StickerItem item) {
    setState(() {
      _stickerItems.remove(item);
      if (_selectedStickerItem == item) {
        _selectedStickerItem = null;
      }
    });

    // Remove from database
    final stickerId = item.id ?? item.hashCode.toString();
    context
        .read<ProjectProvider>()
        .removeStickerFromProject(widget.project.id, stickerId);
  }

  void _selectStickerItem(StickerItem item) {
    setState(() {
      _selectedStickerItem = _selectedStickerItem == item ? null : item;
      _selectedTextItem = null; // Deselect text when selecting sticker
    });
  }

  Future<void> _importMusic() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a', 'aac'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _isLoadingMusic = true;
        });

        final tempFilePath = result.files.single.path!;

        // Copy the music file to permanent storage
        final directory = await getApplicationDocumentsDirectory();
        final musicDir = Directory('${directory.path}/music');
        if (!await musicDir.exists()) {
          await musicDir.create(recursive: true);
        }

        final fileName =
            'music_${DateTime.now().millisecondsSinceEpoch}.${tempFilePath.split('.').last}';
        final permanentPath = '${musicDir.path}/$fileName';

        // Copy file to permanent location
        await File(tempFilePath).copy(permanentPath);

        setState(() {
          _musicPath = permanentPath;
          _isMusicImported = true;
          _isLoadingMusic = false;
        });

        // Update in database
        final projectMusic = ProjectMusic(
          filePath: permanentPath,
          startTimeMilliseconds: _musicStartPoint,
        );
        context
            .read<ProjectProvider>()
            .updateProjectMusic(widget.project.id, projectMusic);
      }
    } catch (e) {
      print('Error importing music: $e');
      setState(() {
        _isLoadingMusic = false;
      });

      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Error'),
            content:
                const Text('Failed to import music file. Please try again.'),
            actions: [
              CupertinoDialogAction(
                child: const Text('OK'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      }
    }
  }

  void _addTextItem() {
    setState(() {
      final newItem = TextItem(
        id: DateTime.now()
            .millisecondsSinceEpoch
            .toString(), // Generate ID immediately
        text: '',
        position: const Offset(50, 50),
        style: const TextStyle(
          color: CupertinoColors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(1, 1),
              blurRadius: 3,
              color: CupertinoColors.black,
            ),
          ],
        ),
        textAlign: TextAlign.center,
        rotation: 0.0,
      );
      _textItems.add(newItem);
    });
    _editTextItem(_textItems.last);
  }

  void _updateTextItem(TextItem oldItem, TextItem newItem) {
    setState(() {
      final index = _textItems.indexOf(oldItem);
      if (index != -1) {
        _textItems[index] = newItem;
        if (_selectedTextItem == oldItem) {
          _selectedTextItem = newItem;
        }
      }
    });

    // Update in database
    final projectTextItem = ModelConverters.textItemToProjectTextItem(newItem);
    context
        .read<ProjectProvider>()
        .updateTextInProject(widget.project.id, projectTextItem);
  }

  void _deleteTextItem(TextItem item) {
    setState(() {
      _textItems.remove(item);
      if (_selectedTextItem == item) {
        _selectedTextItem = null;
      }
    });

    // Remove from database
    final textId = item.id ?? item.hashCode.toString();
    context
        .read<ProjectProvider>()
        .removeTextFromProject(widget.project.id, textId);
  }

  void _selectTextItem(TextItem item) {
    setState(() {
      _selectedTextItem = _selectedTextItem == item ? null : item;
      _selectedStickerItem = null; // Deselect sticker when selecting text
    });
  }

  void _deselectAll() {
    if (_selectedTextItem != null || _selectedStickerItem != null) {
      setState(() {
        _selectedTextItem = null;
        _selectedStickerItem = null;
      });
    }
  }

  /// Capture the overlay widgets (texts and stickers) as a transparent PNG
  Future<String?> captureOverlayAsPng() async {
    try {
      final boundary = _overlayRepaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final pixelRatio =
          MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final bytes = byteData.buffer.asUint8List();
      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          '${dir.path}/overlay_capture_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);
      return filePath;
    } catch (e) {
      print('Error capturing overlay: $e');
      return null;
    }
  }

  void _editTextItem(TextItem item) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      transitionDuration: const Duration(
        milliseconds: 400,
      ),
      pageBuilder: (_, __, ___) {
        return Localizations(
          locale: const Locale('en'),
          delegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          child: Material(
            color: Colors.black.withValues(alpha: 0.4),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: TextEditor(
                  fonts: fontNames,
                  text: item.text,
                  textStyle: item.style,
                  textAlingment: item.textAlign,
                  minFontSize: 10,
                  paletteColors: const [
                    Colors.black,
                    Colors.white,
                    Colors.deepPurple,
                    Colors.orange,
                    Colors.blue,
                    Colors.red,
                    Colors.green,
                    Colors.yellow,
                    Colors.pink,
                    Colors.amber,
                    Colors.brown,
                    Colors.grey,
                    Colors.indigo,
                    Colors.lightBlue,
                    Colors.blueAccent,
                    Colors.deepPurpleAccent,
                    Colors.deepOrangeAccent,
                    Colors.yellowAccent,
                    Colors.tealAccent,
                    Colors.teal,
                    Colors.deepOrange,
                    Colors.blueGrey,
                    Colors.lightGreen,
                    Colors.lime,
                    Colors.cyanAccent,
                  ],
                  decoration: EditorDecoration(
                    doneButton:
                        Icon(Icons.close, color: Colors.white, size: 27),
                  ),
                  onEditCompleted: (style, align, text) {
                    setState(() {
                      if (text.trim().isEmpty) {
                        _deleteTextItem(item);
                      } else {
                        final updatedItem = item.copyWith(
                            style: style, textAlign: align, text: text);
                        _updateTextItem(item, updatedItem);

                        // If this is a new text item (empty text before), add it to database
                        if (item.text.isEmpty && text.trim().isNotEmpty) {
                          final projectTextItem =
                              ModelConverters.textItemToProjectTextItem(
                                  updatedItem);
                          context.read<ProjectProvider>().addTextToProject(
                              widget.project.id, projectTextItem);
                        }
                      }
                    });
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: CupertinoPageScaffold(
        backgroundColor: const Color.fromARGB(255, 8, 13, 39),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: _buildVideoPlayer()),
                        SizedBox(height: 150, child: _buildPageView()),
                      ],
                    ),
                  ),
                  _buildNavBar(),
                ],
              ),
            ),
            if (_isExporting)
              Positioned.fill(
                child: Container(
                  color: CupertinoColors.systemGrey.withOpacity(0.5),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Exporting Video...',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: 200,
                            child: LinearProgressIndicator(
                              value: _exportProgress,
                              backgroundColor: CupertinoColors.systemGrey4,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                CupertinoColors.activeBlue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(_exportProgress * 100).toInt()}%',
                            style: const TextStyle(
                              fontSize: 16,
                              color: CupertinoColors.systemGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.of(context).pop(),
            child: const Icon(CupertinoIcons.xmark,
                color: CupertinoColors.white, size: 24),
          ),
          const Text(
            'Editor',
            style: TextStyle(
              color: CupertinoColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _isExporting ? null : _exportVideo,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9500), Color(0xFFFF3B30)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: ImageIcon(
                  AssetImage('assets/export.png'),
                  color: CupertinoColors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (!_controller.value.isInitialized) {
      return const Center(child: CupertinoActivityIndicator());
    }

    final videoSize = _controller.value.size;
    final aspectRatio = videoSize.width / videoSize.height;

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculate the maximum dimensions that fit within the available space
            double maxWidth = constraints.maxWidth;
            double maxHeight = constraints.maxHeight;

            // Calculate video dimensions maintaining aspect ratio
            double videoWidth, videoHeight;
            if (aspectRatio > 1) {
              // Landscape video - fit to width
              videoWidth = maxWidth;
              videoHeight = maxWidth / aspectRatio;
            } else {
              // Portrait video - fit to height
              videoHeight = maxHeight;
              videoWidth = maxHeight * aspectRatio;
            }

            return SizedBox(
              width: videoWidth,
              height: videoHeight,
              child: Stack(
                children: [
                  // Base video player with correct aspect ratio
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: VideoPlayer(_controller),
                  ),

                  // Overlay image - fills the video area exactly
                  if (_currentProject.overlay != OverlayType.none)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          widget.project.overlayPath,
                          fit: BoxFit.fill,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),

                  // Draggable area for texts and stickers - perfectly aligned with video
                  Positioned.fill(
                    child: RepaintBoundary(
                      key: _overlayRepaintKey,
                      child: GestureDetector(
                        onTap: _deselectAll,
                        behavior: HitTestBehavior.translucent,
                        child: ClipRect(
                          child: Stack(
                            children: [
                              ..._textItems.map((textItem) {
                                return DraggableTextWidget(
                                  key: ValueKey(textItem.hashCode),
                                  textItem: textItem,
                                  isSelected: _selectedTextItem == textItem,
                                  onUpdate: (updatedItem) =>
                                      _updateTextItem(textItem, updatedItem),
                                  onDelete: _deleteTextItem,
                                  onEdit: _editTextItem,
                                  onSelect: () => _selectTextItem(textItem),
                                );
                              }).toList(),
                              ..._stickerItems.map((stickerItem) {
                                return DraggableStickerWidget(
                                  key: ValueKey(stickerItem.hashCode),
                                  stickerItem: stickerItem,
                                  isSelected:
                                      _selectedStickerItem == stickerItem,
                                  onUpdate: (updatedItem) => _updateStickerItem(
                                      stickerItem, updatedItem),
                                  onDelete: _deleteStickerItem,
                                  onSelect: () =>
                                      _selectStickerItem(stickerItem),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPageView() {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildLoopEditor(),
        _buildOverlayEditor(),
        _buildTextEditor(),
        _buildStickersEditor(),
        _buildMusicEditor(),
      ],
    );
  }

  Widget _buildTextEditor() {
    return Center(
      child: SizedBox(
        width: 200,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 255, 47, 116),
                Color.fromARGB(255, 253, 116, 0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
            onPressed: _addTextItem,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/addtext.png',
                  width: 24,
                  height: 24,
                  color: CupertinoColors.white,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Add new text',
                  style: TextStyle(
                    color: CupertinoColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

// Add this method to handle music deletion
  void _deleteMusic() {
    setState(() {
      _musicPath = null;
      _isMusicImported = false;
      _musicStartPoint = 0; // Reset start point
    });

    // Remove from database
    context.read<ProjectProvider>().updateProjectMusic(widget.project.id, null);
  }

// Add this method to handle start point changes
  void _onMusicStartPointChanged(int startPoint) {
    setState(() {
      _musicStartPoint = startPoint;
    });

    // Update in database when music start point changes
    if (_musicPath != null) {
      final projectMusic = ProjectMusic(
        filePath: _musicPath!,
        startTimeMilliseconds: startPoint,
      );
      context
          .read<ProjectProvider>()
          .updateProjectMusic(widget.project.id, projectMusic);
    }
  }

  Future<void> _exportVideo() async {
    setState(() {
      _isExporting = true;
      _exportProgress = 0.0;
    });

    try {
      // Get the latest project data from the provider
      final currentProject =
          context.read<ProjectProvider>().getProject(widget.project.id);
      if (currentProject == null) {
        throw Exception('Project not found');
      }

      // Capture the overlay widgets as a PNG image
      final overlayPngPath = await captureOverlayAsPng();

      final exportedVideoPath = await Utils.generateFinalVideo(
        currentProject,
        capturedOverlayPath: overlayPngPath,
        onProgress: (progress) {
          setState(() {
            _exportProgress = progress;
          });
        },
      );

      // Show success dialog
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Export Complete'),
            content:
                Text('Video exported successfully!\nPath: $exportedVideoPath'),
            actions: [
              CupertinoDialogAction(
                child: const Text('OK'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              CupertinoDialogAction(
                child: const Text('Share'),
                onPressed: () {
                  Navigator.of(context).pop();
                  Utils.shareVideo(exportedVideoPath);
                },
              ),
            ],
          ),
        );
      }
    } catch (e) {
      print('Export error: $e');
      // Show error dialog
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Export Failed'),
            content: Text('Failed to export video: $e'),
            actions: [
              CupertinoDialogAction(
                child: const Text('OK'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
          _exportProgress = 0.0;
        });
      }
    }
  }

// Updated _buildMusicEditor method
  Widget _buildMusicEditor() {
    if (_isLoadingMusic) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CupertinoActivityIndicator(
              color: CupertinoColors.white,
              radius: 20,
            ),
            const SizedBox(height: 16),
            const Text(
              'Extracting waveforms...',
              style: TextStyle(
                color: CupertinoColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (_isMusicImported && _musicPath != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Row(
            children: [
              Expanded(
                child: AudioWaveformWidget(
                  audioPath: _musicPath!,
                  onDelete: _deleteMusic,
                  selectedStartPoint: _musicStartPoint,
                  onStartPointChanged: _onMusicStartPointChanged,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Center(
        child: SizedBox(
          width: 200,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color.fromARGB(255, 255, 47, 116),
                  Color.fromARGB(255, 253, 116, 0),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
              onPressed: _importMusic,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/addmusic.png',
                    width: 24,
                    height: 24,
                    color: CupertinoColors.white,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        CupertinoIcons.music_note,
                        color: CupertinoColors.white,
                        size: 24,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Import Music',
                    style: TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildStickersEditor() {
    return Center(
      child: SizedBox(
        width: 200,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 255, 47, 116),
                Color.fromARGB(255, 253, 116, 0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
            onPressed: _addStickerItem,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/addsticker.png',
                  width: 24,
                  height: 24,
                  color: CupertinoColors.white,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Add new sticker',
                  style: TextStyle(
                    color: CupertinoColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoopEditor() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: LoopType.values.map((type) {
            final isSelected = _loopType == type;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => _changeLoopType(type),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Color(0xFFFF9500)
                          : Color(0xFFBF5AF2).withAlpha(0),
                      width: 2,
                    ),
                  ),
                  child: Image.asset(
                    'assets/${type.name}.png',
                    width: 32,
                    height: 32,
                    color:
                        isSelected ? Color(0xFFFF9500) : CupertinoColors.white,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        // Speed & Loops
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildCounterBox('Speed', '${_loopSpeed}x',
                () => _changeSpeed(false), () => _changeSpeed(true)),
            const SizedBox(width: 16),
            _buildCounterBox('Loops', '$_loopCount',
                () => _changeLoopCount(false), () => _changeLoopCount(true)),
          ],
        ),
      ],
    );
  }

  Widget _buildOverlayEditor() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: OverlayType.values.length,
            itemBuilder: (context, index) {
              final overlayType = OverlayType.values[index];
              final isSelected = _currentProject.overlay == overlayType;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () => _changeOverlay(overlayType),
                  child: Column(
                    children: [
                      Container(
                        width: 55.5,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFFF9500)
                                : const Color.fromARGB(0, 255, 255, 255),
                            width: 2.4,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Image.asset(
                            Project.overlayAvatarPath(overlayType),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: const Color.fromARGB(50, 255, 255, 255),
                                child: const Icon(
                                  CupertinoIcons.photo,
                                  color: CupertinoColors.white,
                                  size: 30,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Project.overlayName(overlayType),
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFFFF9500)
                              : CupertinoColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCounterBox(
      String title, String value, VoidCallback onMinus, VoidCallback onPlus) {
    return Container(
      width: 160,
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      decoration: BoxDecoration(
        color: const Color.fromARGB(18, 255, 255, 255),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(title,
              style: const TextStyle(
                  color: Color.fromARGB(255, 255, 255, 255),
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: onMinus,
                child: const Icon(CupertinoIcons.minus_circle,
                    color: CupertinoColors.systemPink, size: 26),
              ),
              Text(value,
                  style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: onPlus,
                child: const Icon(CupertinoIcons.plus_circle,
                    color: CupertinoColors.systemPink, size: 26),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 2, left: 20, right: 20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 45, 45, 49),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: EditMode.values.map((mode) {
          return _buildNavBarItem(
              'assets/bar${mode.index + 1}.png', 24, mode.name, mode);
        }).toList(),
      ),
    );
  }

  Widget _buildNavBarItem(
      String iconPath, double size, String label, EditMode mode) {
    bool isSelected = _currentMode == mode;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _currentMode = mode;
          _pageController.animateToPage(
            mode.index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: size,
            height: size,
            color: isSelected ? Color(0xFFFF2D55) : CupertinoColors.white,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Color(0xFFFF2D55) : CupertinoColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
