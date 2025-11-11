import 'package:flutter/cupertino.dart';
import 'dart:math' as math;

class TextItem {
  final String? id; // Add ID field
  final String text;
  final Offset position;
  final TextStyle style;
  final TextAlign textAlign;
  final double rotation; // Rotation in radians

  TextItem({
    this.id,
    required this.text,
    required this.position,
    required this.style,
    required this.textAlign,
    this.rotation = 0.0,
  });

  TextItem copyWith({
    String? id,
    String? text,
    Offset? position,
    TextStyle? style,
    TextAlign? textAlign,
    double? rotation,
  }) {
    return TextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      style: style ?? this.style,
      textAlign: textAlign ?? this.textAlign,
      rotation: rotation ?? this.rotation,
    );
  }
}

class DraggableTextWidget extends StatefulWidget {
  final TextItem textItem;
  final Function(TextItem) onUpdate;
  final Function(TextItem) onDelete;
  final Function(TextItem) onEdit;
  final bool isSelected;
  final Function() onSelect;

  const DraggableTextWidget({
    required this.textItem,
    required this.onUpdate,
    required this.onDelete,
    required this.onEdit,
    required this.isSelected,
    required this.onSelect,
    Key? key,
  }) : super(key: key);

  @override
  State<DraggableTextWidget> createState() => _DraggableTextWidgetState();
}

class _DraggableTextWidgetState extends State<DraggableTextWidget> {
  // Flags to check if a drag or rotation is in progress.
  // This is used to prevent the widget from snapping to its old position
  // if the parent widget rebuilds.
  bool _isDragging = false;
  bool _isRotating = false;

  // The local state for position and rotation.
  // These are updated during gestures and then propagated via onUpdate.
  late Offset _currentPosition;
  late double _currentRotation;
  // Track last global pointer position during drag to move in screen coords
  Offset? _lastGlobalPanPosition;

  // A key to access the RenderBox of the text container.
  // This is used to find the center for the rotation calculation.
  final GlobalKey _textContainerKey = GlobalKey();

  // Variables to store the state at the beginning of a rotation gesture.
  double _startAngle = 0.0;
  double _startRotation = 0.0;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.textItem.position;
    _currentRotation = widget.textItem.rotation;
  }

  // This is crucial to keep the local state in sync with the widget's properties,
  // except when a gesture is actively in progress.
  @override
  void didUpdateWidget(DraggableTextWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging &&
        oldWidget.textItem.position != widget.textItem.position) {
      _currentPosition = widget.textItem.position;
    }
    if (!_isRotating &&
        oldWidget.textItem.rotation != widget.textItem.rotation) {
      _currentRotation = widget.textItem.rotation;
    }
  }

  // --- Dragging Handlers ---
  void _onTextPanStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
    });
    _lastGlobalPanPosition = details.globalPosition;
  }

  void _onTextPanUpdate(DragUpdateDetails details) {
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

  void _onTextPanEnd(DragEndDetails details) {
    if (_isDragging) {
      setState(() {
        _isDragging = false;
      });
      _lastGlobalPanPosition = null;
      widget.onUpdate(widget.textItem.copyWith(position: _currentPosition));
    }
  }

  // --- Rotation Handlers ---
  void _onRotationStart(DragStartDetails details) {
    setState(() {
      _isRotating = true;
    });
    final RenderBox? renderBox =
        _textContainerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      // Get the global position of the text widget's center.
      final size = renderBox.size;
      final center =
          renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

      // Calculate the angle of the initial touch point relative to the center.
      _startAngle = math.atan2(
        details.globalPosition.dy - center.dy,
        details.globalPosition.dx - center.dx,
      );
      // Store the widget's rotation at the start of the gesture.
      _startRotation = _currentRotation;
    }
  }

  void _onRotationUpdate(DragUpdateDetails details) {
    if (_isRotating) {
      final RenderBox? renderBox =
          _textContainerKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final size = renderBox.size;
        final center =
            renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

        // Calculate the angle of the current touch point.
        final currentAngle = math.atan2(
          details.globalPosition.dy - center.dy,
          details.globalPosition.dx - center.dx,
        );

        // The change in angle is the new rotation to apply.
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
      widget.onUpdate(widget.textItem.copyWith(rotation: _currentRotation));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _currentPosition.dx,
      top: _currentPosition.dy,
      child: Transform.rotate(
        angle: _currentRotation,
        alignment: Alignment.center, // Rotate around the center of the child
        child: Stack(
          clipBehavior: Clip.none, // Allow handles to be drawn outside bounds
          children: [
            // This Padding widget is the key to making the handles hittable.
            // It expands the size of the Stack, so the Positioned handles
            // are within the Stack's bounds.
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GestureDetector(
                onTap: widget.onSelect,
                onPanStart: _onTextPanStart,
                onPanUpdate: _onTextPanUpdate,
                onPanEnd: _onTextPanEnd,
                child: Container(
                  key: _textContainerKey,
                  padding: const EdgeInsets.all(8),
                  decoration: widget.isSelected
                      ? BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.systemRed,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        )
                      : BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.activeBlue.withOpacity(0),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                  child: Text(
                    widget.textItem.text,
                    style: widget.textItem.style,
                    textAlign: widget.textItem.textAlign,
                  ),
                ),
              ),
            ),

            // --- HANDLES ---
            // The handles are now positioned at the corners of the padded area.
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

            if (widget.isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => widget.onDelete(widget.textItem),
                  child: _buildHandle(
                    color: Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.xmark,
                  ),
                ),
              ),

            if (widget.isSelected)
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => widget.onEdit(widget.textItem),
                  child: _buildHandle(
                    color: Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.pencil,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// A simple helper widget to build the circular UI for the handles.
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
      child: Icon(icon, size: 16, color: const Color.fromARGB(255, 0, 0, 0)),
    );
  }
}
