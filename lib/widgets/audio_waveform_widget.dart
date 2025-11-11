import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:audio_waveforms/audio_waveforms.dart';

class AudioWaveformWidget extends StatefulWidget {
  final String audioPath;
  final Function()? onDelete;
  final int selectedStartPoint; // Start point from parent (in milliseconds)
  final Function(int)? onStartPointChanged; // Callback when start point changes

  const AudioWaveformWidget({
    super.key,
    required this.audioPath,
    this.onDelete,
    this.selectedStartPoint = 0,
    this.onStartPointChanged,
  });

  @override
  State<AudioWaveformWidget> createState() => _AudioWaveformWidgetState();
}

class _AudioWaveformWidgetState extends State<AudioWaveformWidget> {
  late PlayerController playerController;
  bool _isLoading = true;
  bool _isPlaying = false;
  bool _userIsSeeking = false;

  @override
  void initState() {
    super.initState();
    playerController = PlayerController();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      await playerController.preparePlayer(
        path: widget.audioPath,
        shouldExtractWaveform: true,
      );

      // Listen to player state changes
      playerController.onPlayerStateChanged.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.isPlaying;
          });
        }
      });

      // Ensure UI resets when audio completes
      playerController.onCompletion.listen((_) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
          });
        }
      });

      // Listen to position changes - use to capture user scrubbing when paused
      playerController.onCurrentDurationChanged.listen((position) {
        if (!mounted) return;

        // Only treat as selecting a start point when we're not programmatically seeking
        // and playback is paused. This avoids spamming updates during normal playback.
        if (!_userIsSeeking && !_isPlaying) {
          widget.onStartPointChanged?.call(position);
        }
      });

      // Set initial position if we have a start point
      if (widget.selectedStartPoint > 0) {
        await playerController.seekTo(widget.selectedStartPoint);
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print('Error initializing player: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void didUpdateWidget(AudioWaveformWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update player position when parent's selectedStartPoint changes
    if (oldWidget.selectedStartPoint != widget.selectedStartPoint &&
        !_isPlaying) {
      _seekToStartPoint();
    }
  }

  Future<void> _seekToStartPoint() async {
    try {
      _userIsSeeking = true;
      await playerController.seekTo(widget.selectedStartPoint);
      await Future.delayed(const Duration(milliseconds: 100));
      _userIsSeeking = false;
    } catch (e) {
      print('Error seeking to start point: $e');
      _userIsSeeking = false;
    }
  }

  Future<void> _togglePlayPause() async {
    try {
      if (_isPlaying) {
        await playerController.pausePlayer();
      } else {
        // Ensure we're at the chosen start point before playing
        if (widget.selectedStartPoint > 0) {
          await playerController.seekTo(widget.selectedStartPoint);
          await Future.delayed(const Duration(milliseconds: 50));
        }
        await playerController.startPlayer();
      }
    } catch (e) {
      print('Error toggling play/pause: $e');
    }
  }

  String _formatTime(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString()}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _showDeleteDialog() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Music'),
        content: const Text('Are you sure you want to delete this music?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    playerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromARGB(255, 255, 47, 116),
              Color.fromARGB(255, 253, 116, 0),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: CupertinoActivityIndicator(
            color: CupertinoColors.white,
            radius: 12,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Text(
          'Pause music to adjust the start point',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.7),
            shadows: const [
              Shadow(
                color: Colors.black12,
                offset: Offset(0, 1),
                blurRadius: 1,
              ),
            ],
          ),
        ),
        Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 255, 47, 116),
                Color.fromARGB(255, 253, 116, 0),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              // Audio waveform - handles taps/drag seeks internally
              Positioned.fill(
                child: AudioFileWaveforms(
                  size: Size(MediaQuery.of(context).size.width - 40, 80),
                  playerController: playerController,
                  waveformType: WaveformType.long,
                  enableSeekGesture: true,
                  playerWaveStyle: const PlayerWaveStyle(
                    fixedWaveColor: Colors.white30,
                    liveWaveColor: Colors.white,
                    spacing: 6,
                    showSeekLine: true,
                    seekLineColor: Color(0xFFFFD700),
                    seekLineThickness: 2,
                    waveThickness: 3,
                    scaleFactor: 50,
                  ),
                ),
              ),

              // Delete button
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: CupertinoColors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: GestureDetector(
                    onTap: _showDeleteDialog,
                    child: const Icon(
                      CupertinoIcons.delete,
                      color: CupertinoColors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),

              // Play/Pause button
              Positioned(
                right: 12,
                top: 12,
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: CupertinoColors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _isPlaying
                          ? CupertinoIcons.pause_fill
                          : CupertinoIcons.play_fill,
                      color: CupertinoColors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          'Current start point: ${_formatTime(widget.selectedStartPoint)}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.85),
            shadows: [
              Shadow(
                color: Colors.black26,
                offset: Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
