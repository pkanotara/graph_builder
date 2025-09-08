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
    
    return Container(
      width: 2000,
      height: 2000,
      child: Stack(
        children: [
          // Draw connections first (behind nodes)
          ..._buildConnections(nodePositions),
          // Draw nodes on top
          ..._buildNodes(nodePositions),
        ],
      ),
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

  List<Widget> _buildConnections(Map<String, Offset> positions) {
    final connections = <Widget>[];
    
    void addConnectionsForNode(GraphNode node) {
      final nodePos = positions[node.id];
      if (nodePos == null) return;
      
      for (final child in node.children) {
        final childPos = positions[child.id];
        if (childPos == null) continue;
        
        connections.add(
          CustomPaint(
            painter: ConnectionPainter(
              from: nodePos,
              to: childPos,
            ),
            size: const Size(2000, 2000),
          ),
        );
        
        addConnectionsForNode(child);
      }
    }
    
    addConnectionsForNode(rootNode);
    return connections;
  }

  List<Widget> _buildNodes(Map<String, Offset> positions) {
    final nodes = <Widget>[];
    
    void addNodesForSubtree(GraphNode node) {
      final pos = positions[node.id];
      if (pos != null) {
        nodes.add(
          Positioned(
            left: pos.dx - 30, // Center the 60px wide node
            top: pos.dy - 30,  // Center the 60px tall node
            child: NodeWidget(node: node),
          ),
        );
      }
      
      for (final child in node.children) {
        addNodesForSubtree(child);
      }
    }
    
    addNodesForSubtree(rootNode);
    return nodes;
  }
}

class ConnectionPainter extends CustomPainter {
  final Offset from;
  final Offset to;
  
  const ConnectionPainter({required this.from, required this.to});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(from, to, paint);
  }
  
  @override
  bool shouldRepaint(ConnectionPainter oldDelegate) {
    return from != oldDelegate.from || to != oldDelegate.to;
  }
}
