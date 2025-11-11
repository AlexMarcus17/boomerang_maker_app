import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'dart:math' as math;

class StickerItem {
  final String? id; // Add ID field
  final bool isCustom;
  final String imagePath;
  final Offset position;
  final double rotation; // Rotation in radians
  final double scale; // Scale factor (1.0 = original size)

  StickerItem({
    this.id,
    required this.isCustom,
    required this.imagePath,
    required this.position,
    this.rotation = 0.0,
    this.scale = 1.0,
  });

  StickerItem copyWith({
    String? id,
    bool? isCustom,
    String? imagePath,
    Offset? position,
    double? rotation,
    double? scale,
  }) {
    return StickerItem(
      id: id ?? this.id,
      isCustom: isCustom ?? this.isCustom,
      imagePath: imagePath ?? this.imagePath,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
    );
  }
}

class DraggableStickerWidget extends StatefulWidget {
  final StickerItem stickerItem;
  final Function(StickerItem) onUpdate;
  final Function(StickerItem) onDelete;
  final bool isSelected;
  final Function() onSelect;
  final double stickerSize; // Base size for the sticker

  const DraggableStickerWidget({
    required this.stickerItem,
    required this.onUpdate,
    required this.onDelete,
    required this.isSelected,
    required this.onSelect,
    this.stickerSize = 80.0,
    Key? key,
  }) : super(key: key);

  @override
  State<DraggableStickerWidget> createState() => _DraggableStickerWidgetState();
}

class _DraggableStickerWidgetState extends State<DraggableStickerWidget> {
  // Flags to check if a drag, rotation, or scaling is in progress.
  bool _isDragging = false;
  bool _isRotating = false;
  bool _isScaling = false;

  // The local state for position, rotation, and scale.
  late Offset _currentPosition;
  late double _currentRotation;
  late double _currentScale;

  // Track last global pointer position during drag
  Offset? _lastGlobalPanPosition;

  // A key to access the RenderBox of the sticker container.
  final GlobalKey _stickerContainerKey = GlobalKey();

  // Variables to store the state at the beginning of gestures.
  double _startAngle = 0.0;
  double _startRotation = 0.0;
  double _startDistance = 0.0;
  double _startScale = 1.0;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.stickerItem.position;
    _currentRotation = widget.stickerItem.rotation;
    _currentScale = widget.stickerItem.scale;
  }

  @override
  void didUpdateWidget(DraggableStickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging &&
        oldWidget.stickerItem.position != widget.stickerItem.position) {
      _currentPosition = widget.stickerItem.position;
    }
    if (!_isRotating &&
        oldWidget.stickerItem.rotation != widget.stickerItem.rotation) {
      _currentRotation = widget.stickerItem.rotation;
    }
    if (!_isScaling &&
        oldWidget.stickerItem.scale != widget.stickerItem.scale) {
      _currentScale = widget.stickerItem.scale;
    }
  }

  // --- Dragging Handlers ---
  void _onStickerPanStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
    });
    _lastGlobalPanPosition = details.globalPosition;
  }

  void _onStickerPanUpdate(DragUpdateDetails details) {
    if (_isDragging) {
      if (_lastGlobalPanPosition != null) {
        final Offset globalDelta =
            details.globalPosition - _lastGlobalPanPosition!;
        _lastGlobalPanPosition = details.globalPosition;
        setState(() {
          _currentPosition += globalDelta;
        });
      }
    }
  }

  void _onStickerPanEnd(DragEndDetails details) {
    if (_isDragging) {
      setState(() {
        _isDragging = false;
      });
      _lastGlobalPanPosition = null;
      widget.onUpdate(widget.stickerItem.copyWith(position: _currentPosition));
    }
  }

  // --- Rotation Handlers ---
  void _onRotationStart(DragStartDetails details) {
    setState(() {
      _isRotating = true;
    });
    final RenderBox? renderBox =
        _stickerContainerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final size = renderBox.size;
      final center =
          renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

      _startAngle = math.atan2(
        details.globalPosition.dy - center.dy,
        details.globalPosition.dx - center.dx,
      );
      _startRotation = _currentRotation;
    }
  }

  void _onRotationUpdate(DragUpdateDetails details) {
    if (_isRotating) {
      final RenderBox? renderBox =
          _stickerContainerKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final size = renderBox.size;
        final center =
            renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

        final currentAngle = math.atan2(
          details.globalPosition.dy - center.dy,
          details.globalPosition.dx - center.dx,
        );

        final angleDelta = currentAngle - _startAngle;

        setState(() {
          _currentRotation = _startRotation + angleDelta;
        });
      }
    }
  }

  void _onRotationEnd(DragEndDetails details) {
    if (_isRotating) {
      setState(() {
        _isRotating = false;
      });
      widget.onUpdate(widget.stickerItem.copyWith(rotation: _currentRotation));
    }
  }

  // --- Scaling Handlers ---
  void _onScaleStart(DragStartDetails details) {
    setState(() {
      _isScaling = true;
    });
    final RenderBox? renderBox =
        _stickerContainerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final size = renderBox.size;
      final center =
          renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

      // Calculate initial distance from center to touch point
      _startDistance = math.sqrt(
        math.pow(details.globalPosition.dx - center.dx, 2) +
            math.pow(details.globalPosition.dy - center.dy, 2),
      );
      _startScale = _currentScale;
    }
  }

  void _onScaleUpdate(DragUpdateDetails details) {
    if (_isScaling) {
      final RenderBox? renderBox =
          _stickerContainerKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final size = renderBox.size;
        final center =
            renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

        // Calculate current distance from center to touch point
        final currentDistance = math.sqrt(
          math.pow(details.globalPosition.dx - center.dx, 2) +
              math.pow(details.globalPosition.dy - center.dy, 2),
        );

        if (_startDistance > 0) {
          // Calculate scale factor based on distance change
          final scaleFactor = currentDistance / _startDistance;
          final newScale = _startScale * scaleFactor;

          // Clamp scale between reasonable limits
          final clampedScale = math.max(0.3, math.min(3.0, newScale));

          setState(() {
            _currentScale = clampedScale;
          });
        }
      }
    }
  }

  void _onScaleEnd(DragEndDetails details) {
    if (_isScaling) {
      setState(() {
        _isScaling = false;
      });
      widget.onUpdate(widget.stickerItem.copyWith(scale: _currentScale));
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = widget.stickerSize * _currentScale;

    return Positioned(
      left: _currentPosition.dx,
      top: _currentPosition.dy,
      child: Transform.rotate(
        angle: _currentRotation,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Padding to make handles hittable
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GestureDetector(
                onTap: widget.onSelect,
                onPanStart: _onStickerPanStart,
                onPanUpdate: _onStickerPanUpdate,
                onPanEnd: _onStickerPanEnd,
                child: Container(
                  key: _stickerContainerKey,
                  width: effectiveSize,
                  height: effectiveSize,
                  decoration: widget.isSelected
                      ? BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.systemRed,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        )
                      : BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.systemRed.withOpacity(0),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: widget.stickerItem.isCustom
                        ? Image.file(
                            File(widget.stickerItem.imagePath),
                            width: effectiveSize,
                            height: effectiveSize,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: effectiveSize,
                                height: effectiveSize,
                                color: CupertinoColors.systemGrey5,
                                child: const Icon(
                                  CupertinoIcons.photo,
                                  color: CupertinoColors.systemGrey2,
                                ),
                              );
                            },
                          )
                        : Image.asset(
                            widget.stickerItem.imagePath,
                            width: effectiveSize,
                            height: effectiveSize,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: effectiveSize,
                                height: effectiveSize,
                                color: CupertinoColors.systemGrey5,
                                child: const Icon(
                                  CupertinoIcons.photo,
                                  color: CupertinoColors.systemGrey2,
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
            ),

            // --- HANDLES ---
            // Rotation handle (top-left)
            if (widget.isSelected)
              Positioned(
                top: 0,
                left: 0,
                child: GestureDetector(
                  onPanStart: _onRotationStart,
                  onPanUpdate: _onRotationUpdate,
                  onPanEnd: _onRotationEnd,
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.rotate_right,
                  ),
                ),
              ),

            // Delete handle (top-right)
            if (widget.isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => widget.onDelete(widget.stickerItem),
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.xmark,
                  ),
                ),
              ),

            // Scale handle (bottom-right)
            if (widget.isSelected)
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onPanStart: _onScaleStart,
                  onPanUpdate: _onScaleUpdate,
                  onPanEnd: _onScaleEnd,
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.resize,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Helper widget to build the circular UI for the handles.
  Widget _buildHandle({
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: 27,
      height: 27,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: icon == CupertinoIcons.resize
          ? Transform.rotate(
              angle: math.pi / 2,
              child: Icon(icon,
                  size: 16, color: const Color.fromARGB(255, 0, 0, 0)),
            )
          : Icon(icon, size: 16, color: const Color.fromARGB(255, 0, 0, 0)),
    );
  }
}
