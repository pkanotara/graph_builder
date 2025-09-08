import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/graph_controller.dart';
import '../models/node.dart';

class NodeWidget extends StatefulWidget {
  final GraphNode node;
  
  const NodeWidget({super.key, required this.node});

  @override
  State<NodeWidget> createState() => _NodeWidgetState();
}

class _NodeWidgetState extends State<NodeWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GraphController>();
    final isSelected = widget.node.isSelected;
    final isRoot = widget.node.parent == null;
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              children: [
                // Main node circle
                GestureDetector(
                  onTap: () {
                    controller.selectNode(widget.node);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _getNodeColor(),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey.withOpacity(0.5),
                        width: isSelected ? 3.0 : 1.0,
                      ),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.5),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ] : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 5,
                          spreadRadius: 1,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        widget.node.label,
                        style: TextStyle(
                          color: _getTextColor(),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Delete button (X) - only show for non-root nodes
                if (!isRoot)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: GestureDetector(
                      onTap: () {
                        _showDeleteConfirmation(context, controller);
                      },
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                          border: Border.all(color: Colors.white, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 3,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getNodeColor() {
    // Different colors based on node level/depth for visual distinction
    final level = widget.node.getLevel();
    final colors = [
      const Color(0xFF93C5FD), // Light blue (root)
      const Color(0xFFA78BFA), // Light purple (level 1)
      const Color(0xFFFC8181), // Light red (level 2)
      const Color(0xFF68D391), // Light green (level 3+)
    ];
    
    return colors[level.clamp(0, colors.length - 1)];
  }

  Color _getTextColor() {
    return Colors.black87;
  }

  void _showDeleteConfirmation(BuildContext context, GraphController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF334155),
          title: const Text(
            'Delete Node',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Are you sure you want to delete node "${widget.node.label}" and all its children?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.deleteNode(widget.node);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
