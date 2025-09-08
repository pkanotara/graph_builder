import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/graph_controller.dart';
import '../models/node.dart';
import '../widgets/responsive_node_widget.dart';

class ResponsiveGraphView extends StatelessWidget {
  const ResponsiveGraphView({super.key});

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

        return LayoutBuilder(
          builder: (context, constraints) {
            return ResponsiveTreeLayout(
              rootNode: rootNode,
              constraints: constraints,
            );
          },
        );
      },
    );
  }
}

class ResponsiveTreeLayout extends StatefulWidget {
  final GraphNode rootNode;
  final BoxConstraints constraints;
  
  const ResponsiveTreeLayout({
    super.key, 
    required this.rootNode,
    required this.constraints,
  });

  @override
  State<ResponsiveTreeLayout> createState() => _ResponsiveTreeLayoutState();
}

class _ResponsiveTreeLayoutState extends State<ResponsiveTreeLayout> {
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _verticalController = ScrollController();
  bool _hasInitialized = false;
  double _zoomLevel = 1.0;
  double _baseZoomLevel = 1.0;
  
  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }
  
  @override
  void didUpdateWidget(ResponsiveTreeLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-fit when the graph structure changes significantly
    if (oldWidget.rootNode.getAllNodes().length != widget.rootNode.getAllNodes().length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _autoFitGraph();
        }
      });
    }
  }
  
  void _autoFitGraph() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final screenWidth = widget.constraints.maxWidth;
        final screenHeight = widget.constraints.maxHeight;
        final isMobile = screenWidth < 600;
        
        final nodePositions = _calculateResponsiveNodePositions(
          widget.rootNode, 
          screenWidth, 
          screenHeight,
          isMobile,
        );
        
        final bounds = _calculateNodeBounds(nodePositions);
        final padding = isMobile ? 150.0 : 200.0;
        final canvasWidth = max(screenWidth, bounds.width + (padding * 2));
        final canvasHeight = max(screenHeight, bounds.height + (padding * 2));
        
        _centerGraph(canvasWidth, canvasHeight);
      }
    });
  }
  
  void _centerGraph(double canvasWidth, double canvasHeight) {
    final screenWidth = widget.constraints.maxWidth;
    final screenHeight = widget.constraints.maxHeight;
    
    // Calculate center positions
    final centerX = (canvasWidth * _zoomLevel - screenWidth) / 2;
    final centerY = (canvasHeight * _zoomLevel - screenHeight) / 2;
    
    // Animate to center
    if (_horizontalController.hasClients) {
      _horizontalController.animateTo(
        centerX.clamp(0.0, _horizontalController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
    
    if (_verticalController.hasClients) {
      _verticalController.animateTo(
        centerY.clamp(0.0, _verticalController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }
  
  void _zoomIn() {
    setState(() {
      _zoomLevel = (_zoomLevel * 1.2).clamp(0.5, 3.0);
    });
  }
  
  void _zoomOut() {
    setState(() {
      _zoomLevel = (_zoomLevel / 1.2).clamp(0.5, 3.0);
    });
  }
  
  void _resetZoom() {
    setState(() {
      _zoomLevel = 1.0;
    });
  }
  
  Widget _buildZoomControls() {
    return Card(
      color: const Color(0xFF334155),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: _zoomIn,
            icon: const Icon(Icons.zoom_in, color: Colors.white),
            tooltip: 'Zoom In',
          ),
          IconButton(
            onPressed: _resetZoom,
            icon: const Icon(Icons.center_focus_strong, color: Colors.white),
            tooltip: 'Reset Zoom',
          ),
          IconButton(
            onPressed: _zoomOut,
            icon: const Icon(Icons.zoom_out, color: Colors.white),
            tooltip: 'Zoom Out',
          ),
        ],
      ),
    );
  }
  
  Widget _buildCenterButton() {
    return FloatingActionButton.small(
      onPressed: () {
        final screenWidth = widget.constraints.maxWidth;
        final screenHeight = widget.constraints.maxHeight;
        final isMobile = screenWidth < 600;
        
        final nodePositions = _calculateResponsiveNodePositions(
          widget.rootNode, 
          screenWidth, 
          screenHeight,
          isMobile,
        );
        
        final bounds = _calculateNodeBounds(nodePositions);
        final padding = isMobile ? 150.0 : 200.0;
        final canvasWidth = max(screenWidth, bounds.width + (padding * 2));
        final canvasHeight = max(screenHeight, bounds.height + (padding * 2));
        
        _centerGraph(canvasWidth, canvasHeight);
      },
      backgroundColor: const Color(0xFF334155),
      foregroundColor: Colors.white,
      child: const Icon(Icons.center_focus_strong, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = widget.constraints.maxWidth;
    final screenHeight = widget.constraints.maxHeight;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;
    
    // Calculate responsive dimensions
    final nodePositions = _calculateResponsiveNodePositions(
      widget.rootNode, 
      screenWidth, 
      screenHeight,
      isMobile,
    );
    
    // Calculate the bounds of all nodes to ensure they're visible
    final bounds = _calculateNodeBounds(nodePositions);
    final padding = isMobile ? 150.0 : 200.0;
    final canvasWidth = max(screenWidth, bounds.width + (padding * 2));
    final canvasHeight = max(screenHeight, bounds.height + (padding * 2));
    
    return Stack(
      children: [
        // Scrollable graph view
        GestureDetector(
          onScaleStart: isMobile ? (details) {
            _baseZoomLevel = _zoomLevel;
          } : null,
          onScaleUpdate: isMobile ? (details) {
            setState(() {
              _zoomLevel = (_baseZoomLevel * details.scale).clamp(0.3, 3.0);
            });
          } : null,
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              controller: _verticalController,
              scrollDirection: Axis.vertical,
              child: GestureDetector(
                onDoubleTap: isMobile ? () => _centerGraph(canvasWidth, canvasHeight) : () => _centerGraph(canvasWidth, canvasHeight),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 500),
                tween: Tween(begin: 0.0, end: 1.0),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  // Auto-center on first build for mobile
                  if (!_hasInitialized && value >= 1.0) {
                    _hasInitialized = true;
                    if (isMobile) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          _centerGraph(canvasWidth, canvasHeight);
                        }
                      });
                    }
                  }
                  
                  return Transform.scale(
                    scale: _zoomLevel,
                    child: Container(
                      width: canvasWidth,
                      height: canvasHeight,
                      color: Colors.transparent,
                      child: Stack(
                        children: [
                          // Draw connections first (behind nodes)
                          ..._buildConnections(nodePositions, value, isMobile),
                          // Draw nodes on top
                          ..._buildNodes(nodePositions, value, isMobile),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        ),
        
        // Zoom controls for desktop
        if (!isMobile)
          Positioned(
            bottom: 20,
            right: 20,
            child: _buildZoomControls(),
          ),
        
        // Center button for mobile
        if (isMobile)
          Positioned(
            top: 20,
            right: 20,
            child: _buildCenterButton(),
          ),
      ],
    );
  }

  Map<String, Offset> _calculateResponsiveNodePositions(
    GraphNode root, 
    double screenWidth, 
    double screenHeight,
    bool isMobile,
  ) {
    final Map<String, Offset> positions = {};
    final Map<int, List<GraphNode>> levelNodes = {};
    
    // Group nodes by level
    _groupNodesByLevel(root, 0, levelNodes);
    
    // Calculate responsive spacing with no overlaps
    final verticalSpacing = isMobile ? 120.0 : 140.0;
    final nodeSize = isMobile ? 60.0 : 70.0;
    final minHorizontalSpacing = nodeSize + (isMobile ? 40.0 : 60.0); // Minimum spacing to avoid overlap
    final baseY = isMobile ? 100.0 : 120.0;
    
    // Calculate total width needed and center offset
    double maxLevelWidth = 0;
    final levelWidths = <int, double>{};
    
    // First pass: calculate width needed for each level
    for (final entry in levelNodes.entries) {
      final level = entry.key;
      final nodes = entry.value;
      
      if (nodes.length <= 1) {
        levelWidths[level] = nodeSize;
      } else {
        // Calculate width needed for this level with proper spacing
        final totalWidth = (nodes.length * nodeSize) + ((nodes.length - 1) * minHorizontalSpacing);
        levelWidths[level] = totalWidth;
        maxLevelWidth = max(maxLevelWidth, totalWidth);
      }
    }
    
    // Ensure minimum canvas width
    final canvasWidth = max(screenWidth, maxLevelWidth + 200);
    final centerX = canvasWidth / 2;
    
    // Second pass: position nodes
    for (final entry in levelNodes.entries) {
      final level = entry.key;
      final nodes = entry.value;
      final y = baseY + (level * verticalSpacing);
      
      if (nodes.length == 1) {
        // Single node - center it
        positions[nodes[0].id] = Offset(centerX, y);
      } else {
        // Multiple nodes - ensure proper spacing
        final levelWidth = levelWidths[level]!;
        final startX = centerX - (levelWidth / 2);
        
        for (int i = 0; i < nodes.length; i++) {
          final x = startX + (nodeSize / 2) + (i * (nodeSize + minHorizontalSpacing));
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

  Rect _calculateNodeBounds(Map<String, Offset> positions) {
    if (positions.isEmpty) return Rect.zero;
    
    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;
    
    final nodeSize = widget.constraints.maxWidth < 600 ? 60.0 : 70.0;
    
    for (final pos in positions.values) {
      final nodeLeft = pos.dx - (nodeSize / 2);
      final nodeRight = pos.dx + (nodeSize / 2);
      final nodeTop = pos.dy - (nodeSize / 2);
      final nodeBottom = pos.dy + (nodeSize / 2);
      
      minX = min(minX, nodeLeft);
      maxX = max(maxX, nodeRight);
      minY = min(minY, nodeTop);
      maxY = max(maxY, nodeBottom);
    }
    
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }


  List<Widget> _buildConnections(
    Map<String, Offset> positions, 
    double animationValue,
    bool isMobile,
  ) {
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
                painter: ResponsiveConnectionPainter(
                  from: nodePos,
                  to: childPos,
                  animationValue: animationValue,
                  isParentSelected: node.isSelected,
                  isChildSelected: child.isSelected,
                  isMobile: isMobile,
                ),
                size: Size.infinite,
              );
            },
          ),
        );
        
        addConnectionsForNode(child);
      }
    }
    
    addConnectionsForNode(widget.rootNode);
    return connections;
  }

  List<Widget> _buildNodes(
    Map<String, Offset> positions, 
    double animationValue,
    bool isMobile,
  ) {
    final nodes = <Widget>[];
    final nodeSize = isMobile ? 60.0 : 70.0;
    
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
                left: pos.dx - (nodeSize / 2),
                top: pos.dy - (nodeSize / 2),
                child: Transform.scale(
                  scale: value * animationValue,
                  child: ResponsiveNodeWidget(
                    node: node, 
                    isMobile: isMobile,
                  ),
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
    
    addNodesForSubtree(widget.rootNode, 0);
    return nodes;
  }
}

class ResponsiveConnectionPainter extends CustomPainter {
  final Offset from;
  final Offset to;
  final double animationValue;
  final bool isParentSelected;
  final bool isChildSelected;
  final bool isMobile;
  
  const ResponsiveConnectionPainter({
    required this.from,
    required this.to,
    required this.animationValue,
    required this.isParentSelected,
    required this.isChildSelected,
    required this.isMobile,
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
        ..strokeWidth = isMobile ? 3.0 : 4.0;
      
      // Draw glow effect
      final glowPaint = Paint()
        ..color = const Color(0xFF60A5FA).withOpacity(0.3)
        ..strokeWidth = isMobile ? 6.0 : 8.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      
      canvas.drawLine(from, currentTo, glowPaint);
    } else {
      // Normal connection
      paint
        ..color = Colors.grey.withOpacity(0.6 * animationValue)
        ..strokeWidth = isMobile ? 2.5 : 3.0;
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
    final arrowLength = isMobile ? 8.0 : 10.0;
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
  bool shouldRepaint(ResponsiveConnectionPainter oldDelegate) {
    return from != oldDelegate.from || 
           to != oldDelegate.to ||
           animationValue != oldDelegate.animationValue ||
           isParentSelected != oldDelegate.isParentSelected ||
           isChildSelected != oldDelegate.isChildSelected ||
           isMobile != oldDelegate.isMobile;
  }
}
