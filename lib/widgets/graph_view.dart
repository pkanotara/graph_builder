import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/graph_controller.dart';
import '../models/node.dart';
import '../widgets/node_widget.dart';

class GraphView extends StatelessWidget {
  const GraphView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GraphController>(
      builder: (context, controller, child) {
        final rootNode = controller.rootNode;
        
        if (rootNode == null) {
          return const Center(
            child: Text(
              'No graph data',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverFillRemaining(
              child: InteractiveViewer(
                boundaryMargin: const EdgeInsets.all(100),
                minScale: 0.3,
                maxScale: 3.0,
                child: Center(
                  child: TreeLayoutWidget(rootNode: rootNode),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class TreeLayoutWidget extends StatelessWidget {
  final GraphNode rootNode;
  
  const TreeLayoutWidget({super.key, required this.rootNode});

  @override
  Widget build(BuildContext context) {
    final nodePositions = _calculateNodePositions(rootNode);
    
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 500),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Container(
          width: 2000,
          height: 2000,
          child: Stack(
            children: [
              // Draw connections first (behind nodes)
              ..._buildConnections(nodePositions, value),
              // Draw nodes on top
              ..._buildNodes(nodePositions, value),
            ],
          ),
        );
      },
    );
  }

  Map<String, Offset> _calculateNodePositions(GraphNode root) {
    final Map<String, Offset> positions = {};
    final Map<int, List<GraphNode>> levelNodes = {};
    
    // Group nodes by level
    _groupNodesByLevel(root, 0, levelNodes);
    
    // Calculate positions for each level
    const double verticalSpacing = 100.0;
    const double horizontalSpacing = 120.0;
    const double baseY = 120.0;
    const double centerX = 1000.0;
    
    for (final entry in levelNodes.entries) {
      final level = entry.key;
      final nodes = entry.value;
      final y = baseY + (level * verticalSpacing);
      
      if (nodes.length == 1) {
        // Single node - center it
        positions[nodes[0].id] = Offset(centerX, y);
      } else {
        // Multiple nodes - distribute horizontally
        final totalWidth = (nodes.length - 1) * horizontalSpacing;
        final startX = centerX - (totalWidth / 2);
        
        for (int i = 0; i < nodes.length; i++) {
          final x = startX + (i * horizontalSpacing);
          positions[nodes[i].id] = Offset(x, y);
        }
      }
    }
    
    return positions;
  }

  void _groupNodesByLevel(GraphNode node, int level, Map<int, List<GraphNode>> levelNodes) {
    levelNodes.putIfAbsent(level, () => []).add(node);
    
    for (final child in node.children) {
      _groupNodesByLevel(child, level + 1, levelNodes);
    }
  }

  List<Widget> _buildConnections(Map<String, Offset> positions, double animationValue) {
    final connections = <Widget>[];
    
    void addConnectionsForNode(GraphNode node) {
      final nodePos = positions[node.id];
      if (nodePos == null) return;
      
      for (final child in node.children) {
        final childPos = positions[child.id];
        if (childPos == null) continue;
        
        connections.add(
          AnimatedBuilder(
            animation: AlwaysStoppedAnimation(animationValue),
            builder: (context, _) {
              return CustomPaint(
                painter: AnimatedConnectionPainter(
                  from: nodePos,
                  to: childPos,
                  animationValue: animationValue,
                  isParentSelected: node.isSelected,
                  isChildSelected: child.isSelected,
                ),
                size: const Size(2000, 2000),
              );
            },
          ),
        );
        
        addConnectionsForNode(child);
      }
    }
    
    addConnectionsForNode(rootNode);
    return connections;
  }

  List<Widget> _buildNodes(Map<String, Offset> positions, double animationValue) {
    final nodes = <Widget>[];
    
    void addNodesForSubtree(GraphNode node, int delay) {
      final pos = positions[node.id];
      if (pos != null) {
        nodes.add(
          TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 300 + (delay * 100)),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Positioned(
                left: pos.dx - 35, // Center the 70px wide node
                top: pos.dy - 35,  // Center the 70px tall node
                child: Transform.scale(
                  scale: value * animationValue,
                  child: NodeWidget(node: node),
                ),
              );
            },
          ),
        );
      }
      
      for (int i = 0; i < node.children.length; i++) {
        addNodesForSubtree(node.children[i], delay + 1);
      }
    }
    
    addNodesForSubtree(rootNode, 0);
    return nodes;
  }
}

class AnimatedConnectionPainter extends CustomPainter {
  final Offset from;
  final Offset to;
  final double animationValue;
  final bool isParentSelected;
  final bool isChildSelected;
  
  const AnimatedConnectionPainter({
    required this.from,
    required this.to,
    required this.animationValue,
    required this.isParentSelected,
    required this.isChildSelected,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final isHighlighted = isParentSelected || isChildSelected;
    
    // Base line properties
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    // Animated appearance
    final currentTo = Offset.lerp(from, to, animationValue) ?? to;
    
    if (isHighlighted) {
      // Highlighted connection - glowing effect
      paint
        ..color = const Color(0xFF60A5FA).withOpacity(0.8)
        ..strokeWidth = 4.0;
      
      // Draw glow effect
      final glowPaint = Paint()
        ..color = const Color(0xFF60A5FA).withOpacity(0.3)
        ..strokeWidth = 8.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      
      canvas.drawLine(from, currentTo, glowPaint);
    } else {
      // Normal connection
      paint
        ..color = Colors.grey.withOpacity(0.6 * animationValue)
        ..strokeWidth = 3.0;
    }
    
    // Draw the main line
    canvas.drawLine(from, currentTo, paint);
    
    // Draw arrow head if connection is highlighted
    if (isHighlighted && animationValue > 0.5) {
      _drawArrowHead(canvas, from, currentTo, paint);
    }
  }
  
  void _drawArrowHead(Canvas canvas, Offset start, Offset end, Paint paint) {
    final direction = (end - start).direction;
    const arrowLength = 10.0;
    const arrowAngle = 0.5;
    
    final arrowPoint1 = Offset(
      end.dx - arrowLength * cos(direction - arrowAngle),
      end.dy - arrowLength * sin(direction - arrowAngle),
    );
    
    final arrowPoint2 = Offset(
      end.dx - arrowLength * cos(direction + arrowAngle),
      end.dy - arrowLength * sin(direction + arrowAngle),
    );
    
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(arrowPoint1.dx, arrowPoint1.dy)
      ..moveTo(end.dx, end.dy)
      ..lineTo(arrowPoint2.dx, arrowPoint2.dy);
    
    canvas.drawPath(path, paint);
  }
  
  @override
  bool shouldRepaint(AnimatedConnectionPainter oldDelegate) {
    return from != oldDelegate.from || 
           to != oldDelegate.to ||
           animationValue != oldDelegate.animationValue ||
           isParentSelected != oldDelegate.isParentSelected ||
           isChildSelected != oldDelegate.isChildSelected;
  }
}
