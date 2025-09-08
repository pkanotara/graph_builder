import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/graph_controller.dart';
import '../models/node.dart';

class ResponsiveNodeWidget extends StatefulWidget {
  final GraphNode node;
  final bool isMobile;
  
  const ResponsiveNodeWidget({
    super.key, 
    required this.node,
    required this.isMobile,
  });

  @override
  State<ResponsiveNodeWidget> createState() => _ResponsiveNodeWidgetState();
}

class _ResponsiveNodeWidgetState extends State<ResponsiveNodeWidget> with TickerProviderStateMixin {
  late AnimationController _scaleAnimationController;
  late AnimationController _pulseAnimationController;
  late AnimationController _hoverAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _hoverAnimation;
  
  bool _isHovered = false;
  
  @override
  void initState() {
    super.initState();
    
    _scaleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _pulseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _hoverAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleAnimationController, curve: Curves.elasticOut),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseAnimationController, curve: Curves.easeInOut),
    );
    _hoverAnimation = Tween<double>(begin: 1.0, end: widget.isMobile ? 1.05 : 1.1).animate(
      CurvedAnimation(parent: _hoverAnimationController, curve: Curves.easeOut),
    );
    
    _scaleAnimationController.forward();
    
    // Start pulse animation for selected nodes
    if (widget.node.isSelected) {
      _pulseAnimationController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _scaleAnimationController.dispose();
    _pulseAnimationController.dispose();
    _hoverAnimationController.dispose();
    super.dispose();
  }
  
  @override
  void didUpdateWidget(ResponsiveNodeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.node.isSelected != oldWidget.node.isSelected) {
      if (widget.node.isSelected) {
        _pulseAnimationController.repeat(reverse: true);
      } else {
        _pulseAnimationController.stop();
        _pulseAnimationController.reset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GraphController>();
    final isSelected = widget.node.isSelected;
    final isRoot = widget.node.parent == null;
    final nodeSize = widget.isMobile ? 60.0 : 70.0;
    
    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _pulseAnimation, _hoverAnimation]),
      builder: (context, child) {
        final scale = _scaleAnimation.value * 
                     (isSelected ? _pulseAnimation.value : 1.0) * 
                     (_isHovered ? _hoverAnimation.value : 1.0);
        
        return Transform.scale(
          scale: scale,
          child: widget.isMobile
              ? _buildMobileNode(controller, isSelected, isRoot, nodeSize)
              : _buildDesktopNode(controller, isSelected, isRoot, nodeSize),
        );
      },
    );
  }

  Widget _buildMobileNode(
    GraphController controller, 
    bool isSelected, 
    bool isRoot, 
    double nodeSize,
  ) {
    return GestureDetector(
      onTap: () => controller.selectNode(widget.node),
      onLongPress: () => _showMobileContextMenu(context, controller),
      child: SizedBox(
        width: nodeSize,
        height: nodeSize,
        child: Stack(
          children: [
            // Main node circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              width: nodeSize,
              height: nodeSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _getNodeGradient(),
                border: Border.all(
                  color: isSelected ? const Color(0xFF60A5FA) : Colors.grey.withOpacity(0.3),
                  width: isSelected ? 3.0 : 2.0,
                ),
                boxShadow: _getNodeShadows(isSelected, _isHovered, widget.isMobile),
              ),
              child: Center(
                child: Text(
                  widget.node.label,
                  style: TextStyle(
                    color: _getTextColor(),
                    fontSize: widget.isMobile ? 14 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            
            // Delete button for non-root nodes
            if (!isRoot)
              Positioned(
                top: -2,
                right: -2,
                child: GestureDetector(
                  onTap: () => _showDeleteConfirmation(context, controller),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red,
                      border: Border.all(color: Colors.white, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 2,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopNode(
    GraphController controller, 
    bool isSelected, 
    bool isRoot, 
    double nodeSize,
  ) {
    return MouseRegion(
      onEnter: (_) => _onHoverStart(),
      onExit: (_) => _onHoverEnd(),
      child: GestureDetector(
        onTap: () => controller.selectNode(widget.node),
        onLongPress: () => _showNodeContextMenu(context, controller),
        child: SizedBox(
          width: nodeSize,
          height: nodeSize,
          child: Stack(
            children: [
              // Main node circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                width: nodeSize,
                height: nodeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _getNodeGradient(),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF60A5FA) : Colors.grey.withOpacity(0.3),
                    width: isSelected ? 4.0 : 2.0,
                  ),
                  boxShadow: _getNodeShadows(isSelected, _isHovered, widget.isMobile),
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
              
              // Delete button for non-root nodes
              if (!isRoot)
                Positioned(
                  top: -2,
                  right: -2,
                  child: GestureDetector(
                    onTap: () => _showDeleteConfirmation(context, controller),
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
      ),
    );
  }

  void _onHoverStart() {
    setState(() {
      _isHovered = true;
    });
    _hoverAnimationController.forward();
  }
  
  void _onHoverEnd() {
    setState(() {
      _isHovered = false;
    });
    _hoverAnimationController.reverse();
  }
  
  Gradient _getNodeGradient() {
    final level = widget.node.getLevel();
    final gradients = [
      // Root - Blue gradient
      const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF93C5FD), Color(0xFF3B82F6)],
      ),
      // Level 1 - Purple gradient
      const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
      ),
      // Level 2 - Rose gradient
      const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFDA4AF), Color(0xFFE11D48)],
      ),
      // Level 3+ - Green gradient
      const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF86EFAC), Color(0xFF16A34A)],
      ),
    ];
    
    return gradients[level.clamp(0, gradients.length - 1)];
  }
  
  List<BoxShadow> _getNodeShadows(bool isSelected, bool isHovered, bool isMobile) {
    final shadows = <BoxShadow>[
      // Base shadow
      BoxShadow(
        color: Colors.black.withOpacity(0.15),
        blurRadius: isMobile ? 6 : 8,
        spreadRadius: 0,
        offset: Offset(0, isMobile ? 3 : 4),
      ),
    ];
    
    if (isSelected) {
      shadows.addAll([
        BoxShadow(
          color: const Color(0xFF60A5FA).withOpacity(0.6),
          blurRadius: isMobile ? 15 : 20,
          spreadRadius: isMobile ? 1 : 2,
        ),
        BoxShadow(
          color: const Color(0xFF60A5FA).withOpacity(0.3),
          blurRadius: isMobile ? 30 : 40,
          spreadRadius: isMobile ? 3 : 4,
        ),
      ]);
    }
    
    if (isHovered) {
      shadows.add(
        BoxShadow(
          color: Colors.black.withOpacity(0.25),
          blurRadius: isMobile ? 10 : 12,
          spreadRadius: 1,
          offset: Offset(0, isMobile ? 5 : 6),
        ),
      );
    }
    
    return shadows;
  }

  Color _getTextColor() {
    return Colors.white;
  }

  void _showMobileContextMenu(BuildContext context, GraphController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF334155),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Node ${widget.node.label}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            _buildMobileMenuButton(
              icon: Icons.edit_rounded,
              label: 'Edit Label',
              onTap: () {
                Navigator.pop(context);
                _showEditDialog(context, controller);
              },
            ),
            if (widget.node.parent != null) ...[
              const SizedBox(height: 12),
              _buildMobileMenuButton(
                icon: Icons.copy_rounded,
                label: 'Duplicate',
                onTap: () {
                  Navigator.pop(context);
                  controller.duplicateNode(widget.node);
                },
              ),
              const SizedBox(height: 12),
              _buildMobileMenuButton(
                icon: Icons.delete_rounded,
                label: 'Delete',
                color: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(context, controller);
                },
              ),
            ],
            SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileMenuButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: color ?? Colors.white,
                size: 24,
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  color: color ?? Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNodeContextMenu(BuildContext context, GraphController controller) {
    // Desktop context menu - same as mobile for now
    _showMobileContextMenu(context, controller);
  }

  void _showEditDialog(BuildContext context, GraphController controller) {
    final textController = TextEditingController(text: widget.node.label);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF334155),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Node Label',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        content: TextField(
          controller: textController,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            hintText: 'Enter new label',
            hintStyle: TextStyle(color: Colors.white60),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white60),
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue),
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
          autofocus: true,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              controller.editNodeLabel(widget.node, value);
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(fontSize: 16)),
          ),
          TextButton(
            onPressed: () {
              final newLabel = textController.text.trim();
              if (newLabel.isNotEmpty) {
                controller.editNodeLabel(widget.node, newLabel);
                Navigator.pop(context);
              }
            },
            child: const Text('Save', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, GraphController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF334155),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Delete Node',
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          content: Text(
            'Are you sure you want to delete node "${widget.node.label}" and all its children?',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(fontSize: 16)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.deleteNode(widget.node);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      },
    );
  }
}
