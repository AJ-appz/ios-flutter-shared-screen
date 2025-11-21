import 'package:flutter/material.dart';

class DrawingPoint {
  final double x;
  final double y;

  DrawingPoint({required this.x, required this.y});

  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  factory DrawingPoint.fromJson(Map<String, dynamic> json) {
    return DrawingPoint(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }

  Offset toOffset() => Offset(x, y);
}

enum StrokeType { draw, emoji, text }

class DrawingStroke {
  final String id;
  final String userId;
  final Color color;
  final List<DrawingPoint> points;
  final DateTime timestamp;
  final StrokeType type;
  final String? emoji;
  final double strokeWidth;

  DrawingStroke({
    required this.id,
    required this.userId,
    required this.color,
    required this.points,
    required this.timestamp,
    this.type = StrokeType.draw,
    this.emoji,
    this.strokeWidth = 3.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'color': color.value,
      'points': points.map((p) => p.toJson()).toList(),
      'timestamp': timestamp.millisecondsSinceEpoch,
      'type': type.toString(),
      'emoji': emoji,
      'strokeWidth': strokeWidth,
    };
  }

  factory DrawingStroke.fromJson(Map<String, dynamic> json) {
    return DrawingStroke(
      id: json['id'] as String,
      userId: json['userId'] as String,
      color: Color(json['color'] as int),
      points: (json['points'] as List)
          .map((p) => DrawingPoint.fromJson(p as Map<String, dynamic>))
          .toList(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      type: StrokeType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => StrokeType.draw,
      ),
      emoji: json['emoji'] as String?,
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 3.0,
    );
  }
}

class CanvasData {
  final String canvasId;
  final List<DrawingStroke> strokes;
  final DateTime lastUpdated;

  CanvasData({
    required this.canvasId,
    required this.strokes,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() {
    return {
      'canvasId': canvasId,
      'strokes': strokes.map((s) => s.toJson()).toList(),
      'lastUpdated': lastUpdated.millisecondsSinceEpoch,
    };
  }

  factory CanvasData.fromJson(Map<String, dynamic> json) {
    return CanvasData(
      canvasId: json['canvasId'] as String,
      strokes: (json['strokes'] as List)
          .map((s) => DrawingStroke.fromJson(s as Map<String, dynamic>))
          .toList(),
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(json['lastUpdated'] as int),
    );
  }
}
