import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:video_trimmer/video_trimmer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:get_thumbnail_video/index.dart' as GetThumbnail;
import 'package:videolooper/models/project.dart';
import 'package:videolooper/providers/project_provider.dart';
import 'package:videolooper/screens/editor_screen.dart';
import 'package:videolooper/utils.dart';

class TrimScreen extends StatefulWidget {
  final File file;

  const TrimScreen({
    super.key,
    required this.file,
  });

  @override
  State<TrimScreen> createState() => _TrimScreenState();
}

class _TrimScreenState extends State<TrimScreen> {
  final Trimmer _trimmer = Trimmer();
  double _startValue = 0.0;
  double _endValue = 0.0;
  bool _isPlaying = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadVideo();
  }

  Future<void> _loadVideo() async {
    await _trimmer.loadVideo(videoFile: widget.file);
    final videoDuration = _trimmer.videoPlayerController?.value.duration;
    setState(() {
      _endValue = videoDuration?.inMilliseconds.toDouble() ?? 0.0;
    });

    // Auto-play the video after loading to make it visible immediately
    if (_trimmer.videoPlayerController != null) {
      // Mute the video
      await _trimmer.videoPlayerController!.setVolume(0.0);
      await _trimmer.videoPlayerController!.play();

      // Double-check volume is muted after playing starts
      // await Future.delayed(const Duration(milliseconds: 100));
      // await _trimmer.videoPlayerController!.setVolume(0.0);

      // Also try to mute through the trimmer itself
      try {
        await _trimmer.videoPlayerController!.setVolume(0.0);
      } catch (e) {
        print('Could not set volume: $e');
      }

      setState(() {
        _isPlaying = true;
      });
    }
  }

  Future<String?> _generateThumbnail(String videoPath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final thumbnailPath = '${directory.path}/thumbnails';

      // Create thumbnails directory if it doesn't exist
      final thumbnailDir = Directory(thumbnailPath);
      if (!await thumbnailDir.exists()) {
        await thumbnailDir.create(recursive: true);
      }

      final fileName = 'thumb_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final fullThumbnailPath = '$thumbnailPath/$fileName';

      final xFile = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        imageFormat: GetThumbnail.ImageFormat.JPEG,
        maxHeight: 400, // Increased from 200 to 400
        maxWidth: 400, // Added maxWidth for better quality
        quality: 90, // Increased from 75 to 90
        timeMs: 1000, // Take thumbnail at 1 second
      );

      // Copy the thumbnail file to our permanent location
      final finalFile = await File(xFile.path).copy(fullThumbnailPath);
      return finalFile.path;
    } catch (e) {
      print('Error generating thumbnail: $e');
      return null;
    }
  }

  Future<void> _processVideo() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      String outputPath =
          '${directory.path}/trimmed_${DateTime.now().millisecondsSinceEpoch}.mp4';

      // Trim the video
      await _trimmer.saveTrimmedVideo(
        startValue: _startValue,
        endValue: _endValue,
        onSave: (outputPathInitial) {
          setState(() {
            outputPath = outputPathInitial ?? '';
          });
        },
      );
      final noAudioVideoPath = await Utils.removeAudioFromVideo(outputPath);
      final reversedVideoPath =
          await Utils.generateReversedVideo(noAudioVideoPath);
      final [boomerangVideoPath, pingpongVideoPath, thumbnailPath] =
          await Future.wait([
        Utils.generateBoomerangVideo(noAudioVideoPath, reversedVideoPath),
        Utils.generatePingpongVideo(noAudioVideoPath, reversedVideoPath),
        _generateThumbnail(noAudioVideoPath),
      ]);
      // Create project with the trimmed video
      final project = ProjectFactory.createNewProject(
        videoPath: noAudioVideoPath,
        reversedVideoPath: reversedVideoPath,
        boomerangVideoPath: boomerangVideoPath!,
        pingpongVideoPath: pingpongVideoPath!,
        thumbnailPath: thumbnailPath!,
      );

      // Save project to database
      if (mounted) {
        await context.read<ProjectProvider>().createProject(project);
      }

      // Navigate to editor screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          CupertinoPageRoute(
            builder: (context) => EditorScreen(project: project),
          ),
        );
      }
    } catch (e) {
      print('Error processing video: $e');
      // Show error dialog
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Error'),
            content: Text('Error processing video: $e'),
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
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: CupertinoPageScaffold(
        backgroundColor: Color.fromARGB(255, 8, 13, 39),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // Navigation bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 70,
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Icon(
                              CupertinoIcons.xmark,
                              color: CupertinoColors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        const Text(
                          'Trim',
                          style: TextStyle(
                            color: CupertinoColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: _isProcessing
                              ? null
                              : () {
                                  if (_endValue - _startValue < 500) {
                                    toast('Video needs to be at least 500ms');
                                  } else {
                                    _processVideo();
                                  }
                                },
                          child: Container(
                            width: 70,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 7),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF9500), Color(0xFFFF3B30)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(
                              child: FittedBox(
                                child: Text(
                                  'Next',
                                  style: TextStyle(
                                    color: CupertinoColors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Video player with original aspect ratio
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 12),
                        child: VideoViewer(trimmer: _trimmer),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Trim viewer
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: TrimViewer(
                      editorProperties: TrimEditorProperties(
                          circlePaintColor: Color(0xFFFFA500),
                          borderPaintColor: Color(0xFFFFA500),
                          scrubberPaintColor: Color(0xFFFFA500)),
                      trimmer: _trimmer,
                      viewerHeight: 60.0,
                      maxVideoLength: const Duration(seconds: 30),
                      viewerWidth: MediaQuery.of(context).size.width - 32,
                      onChangeStart: (value) =>
                          setState(() => _startValue = value),
                      onChangeEnd: (value) => setState(() => _endValue = value),
                      onChangePlaybackState: (value) =>
                          setState(() => _isPlaying = value),
                      areaProperties: TrimAreaProperties.edgeBlur(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Play/Pause button
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () async {
                      bool playbackState = await _trimmer.videoPlaybackControl(
                        startValue: _startValue,
                        endValue: _endValue,
                      );
                      setState(() => _isPlaying = playbackState);
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF9500), Color(0xFFFF3B30)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isPlaying
                            ? CupertinoIcons.pause_fill
                            : CupertinoIcons.play_fill,
                        color: CupertinoColors.white,
                        size: 28,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (_isProcessing)
              Positioned.fill(
                child: Container(
                  color: CupertinoColors.systemGrey.withOpacity(0.5),
                  child: const Center(
                    child: CupertinoActivityIndicator(radius: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _trimmer.dispose();
    super.dispose();
  }
}
