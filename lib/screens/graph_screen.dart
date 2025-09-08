import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/graph_controller.dart';
import '../widgets/responsive_graph_view.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});
  
  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> with TickerProviderStateMixin {
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  
  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeOut),
    );
    _fabAnimationController.forward();
  }
  
  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final isTablet = screenSize.width > 600;
    final isMobile = screenSize.width < 600;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Graph Builder',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isMobile ? 18 : 20,
          ),
        ),
        elevation: 0,
        toolbarHeight: isMobile ? 56 : 64,
        actions: [
          if (!isMobile) ...[
            Consumer<GraphController>(
              builder: (context, controller, child) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${controller.nodeCount} nodes',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ],
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<GraphController>().resetGraph();
              _fabAnimationController.forward();
            },
            tooltip: 'Reset Graph',
            iconSize: isMobile ? 20 : 24,
          ),
          SizedBox(width: isMobile ? 4 : 8),
        ],
      ),
      body: const ResponsiveGraphView(),
      floatingActionButton: _buildResponsiveFAB(context, isMobile),
      floatingActionButtonLocation: isMobile 
          ? FloatingActionButtonLocation.centerFloat
          : FloatingActionButtonLocation.endFloat,
    );
  }
  
  Widget _buildResponsiveFAB(BuildContext context, bool isMobile) {
    return ScaleTransition(
      scale: _fabAnimation,
      child: isMobile
          ? FloatingActionButton(
              onPressed: () {
                context.read<GraphController>().addChildToSelected();
              },
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_rounded, size: 28),
              elevation: 8,
            )
          : FloatingActionButton.extended(
              onPressed: () {
                context.read<GraphController>().addChildToSelected();
              },
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Node'),
              elevation: 8,
            ),
    );
  }
}
