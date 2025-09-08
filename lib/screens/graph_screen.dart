import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/graph_controller.dart';
import '../widgets/graph_view.dart';

class GraphScreen extends StatelessWidget {
  const GraphScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Graph Builder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<GraphController>().resetGraph();
            },
            tooltip: 'Reset Graph',
          ),
        ],
      ),
      body: const GraphView(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<GraphController>().addChildToSelected();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
