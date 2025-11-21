import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:uuid/uuid.dart';
import '../models/drawing_stroke.dart';
import '../services/firebase_service.dart';
import '../services/widget_service.dart';
import '../widgets/drawing_canvas.dart';

class CanvasScreen extends StatefulWidget {
  final String canvasId;
  final String userId;

  const CanvasScreen({
    Key? key,
    required this.canvasId,
    required this.userId,
  }) : super(key: key);

  @override
  State<CanvasScreen> createState() => _CanvasScreenState();
}

class _CanvasScreenState extends State<CanvasScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final WidgetService _widgetService = WidgetService();
  final Uuid _uuid = const Uuid();

  List<DrawingStroke> _strokes = [];
  DrawingStroke? _currentStroke;
  Color _selectedColor = Colors.black;
  bool _isEmojiMode = false;
  bool _isLoading = true;

  final List<Color> _colorPalette = [
    Colors.black,
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.orange,
  ];

  final List<String> _emojiPalette = [
    '❤️', '💕', '💖', '💗', '💓', '💝', '💞', '💘',
    '😊', '😍', '🥰', '😘', '😻', '💋', '🌹', '🌸',
    '✨', '⭐', '🌟', '💫', '🎉', '🎈', '🎁', '🍰',
  ];

  @override
  void initState() {
    super.initState();
    _initializeCanvas();
  }

  Future<void> _initializeCanvas() async {
    await _widgetService.initializeWidget();

    // Listen to canvas changes
    _firebaseService.watchCanvas(widget.canvasId).listen((strokes) {
      setState(() {
        _strokes = strokes;
        _isLoading = false;
      });

      // Update widget
      _widgetService.updateWidget(strokes);
    });
  }

  void _onPanStart(Offset point) {
    if (_isEmojiMode) return;

    setState(() {
      _currentStroke = DrawingStroke(
        id: _uuid.v4(),
        userId: widget.userId,
        color: _selectedColor,
        points: [DrawingPoint(x: point.dx, y: point.dy)],
        timestamp: DateTime.now(),
        type: StrokeType.draw,
        strokeWidth: 3.0,
      );
    });
  }

  void _onPanUpdate(Offset point) {
    if (_currentStroke == null || _isEmojiMode) return;

    setState(() {
      _currentStroke = DrawingStroke(
        id: _currentStroke!.id,
        userId: _currentStroke!.userId,
        color: _currentStroke!.color,
        points: [
          ..._currentStroke!.points,
          DrawingPoint(x: point.dx, y: point.dy),
        ],
        timestamp: _currentStroke!.timestamp,
        type: _currentStroke!.type,
        strokeWidth: _currentStroke!.strokeWidth,
      );
    });
  }

  void _onPanEnd() {
    if (_currentStroke != null && _currentStroke!.points.length > 1) {
      _firebaseService.addStroke(widget.canvasId, _currentStroke!);
    }
    setState(() {
      _currentStroke = null;
    });
  }

  void _addEmoji(String emoji, Offset position) {
    final emojiStroke = DrawingStroke(
      id: _uuid.v4(),
      userId: widget.userId,
      color: Colors.black,
      points: [DrawingPoint(x: position.dx, y: position.dy)],
      timestamp: DateTime.now(),
      type: StrokeType.emoji,
      emoji: emoji,
    );

    _firebaseService.addStroke(widget.canvasId, emojiStroke);
  }

  void _clearCanvas() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Canvas'),
        content: const Text('Are you sure you want to clear the entire canvas? This will affect both you and your partner.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _firebaseService.clearCanvas(widget.canvasId);
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pick a color'),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: _selectedColor,
            onColorChanged: (color) {
              setState(() {
                _selectedColor = color;
              });
              Navigator.pop(context);
            },
            availableColors: _colorPalette,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Our Canvas 💕'),
        backgroundColor: Colors.pink[100],
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearCanvas,
            tooltip: 'Clear canvas',
          ),
        ],
      ),
      body: Column(
        children: [
          // Canvas
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _isEmojiMode
                    ? GestureDetector(
                        onTapDown: (details) {
                          if (_isEmojiMode) {
                            _showEmojiPicker(details.localPosition);
                          }
                        },
                        child: CustomPaint(
                          painter: CanvasPainter(
                            strokes: _strokes,
                            currentStroke: null,
                          ),
                          size: Size.infinite,
                        ),
                      )
                    : DrawingCanvas(
                        strokes: _strokes,
                        currentStroke: _currentStroke,
                        onPanStart: _onPanStart,
                        onPanUpdate: _onPanUpdate,
                        onPanEnd: _onPanEnd,
                      ),
              ),
            ),
          ),

          // Toolbar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(
              children: [
                // Color palette
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ..._colorPalette.map((color) => GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedColor = color;
                                _isEmojiMode = false;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedColor == color && !_isEmojiMode
                                      ? Colors.blue
                                      : Colors.grey[300]!,
                                  width: 3,
                                ),
                              ),
                            ),
                          )),
                      const SizedBox(width: 8),
                      // Emoji mode button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isEmojiMode = !_isEmojiMode;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _isEmojiMode ? Colors.blue : Colors.grey[300]!,
                              width: 3,
                            ),
                          ),
                          child: const Center(
                            child: Text('😊', style: TextStyle(fontSize: 20)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Info text
                Text(
                  _isEmojiMode
                      ? 'Tap anywhere to add an emoji'
                      : 'Draw with your finger',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEmojiPicker(Offset position) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose an emoji'),
        content: SizedBox(
          width: 300,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: _emojiPalette.length,
            itemBuilder: (context, index) {
              final emoji = _emojiPalette[index];
              return GestureDetector(
                onTap: () {
                  _addEmoji(emoji, position);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
