import 'package:flutter/foundation.dart';
import '../models/node.dart';

class GraphController extends ChangeNotifier {
  GraphNode? _rootNode;
  GraphNode? _selectedNode;
  int _nodeCounter = 1;

  GraphController() {
    _initializeGraph();
  }

  GraphNode? get rootNode => _rootNode;
  GraphNode? get selectedNode => _selectedNode;

  /// Initialize the graph with a root node labeled "1"
  void _initializeGraph() {
    _rootNode = GraphNode(
      id: 'node_1',
      label: '1',
      isSelected: true,
    );
    _selectedNode = _rootNode;
    _nodeCounter = 1;
    notifyListeners();
  }

  /// Select a node and deselect all others
  void selectNode(GraphNode node) {
    if (_selectedNode != null) {
      _selectedNode!.isSelected = false;
    }
    
    _selectedNode = node;
    node.isSelected = true;
    notifyListeners();
  }

  /// Add a child node to the currently selected node
  void addChildToSelected() {
    if (_selectedNode == null) return;

    _nodeCounter++;
    final newNode = GraphNode(
      id: 'node_$_nodeCounter',
      label: _nodeCounter.toString(),
    );

    _selectedNode!.addChild(newNode);
    notifyListeners();
  }

  /// Delete a node and all its children (cannot delete root)
  void deleteNode(GraphNode node) {
    if (node == _rootNode) {
      // Cannot delete the root node
      return;
    }

    // If we're deleting the selected node, select its parent
    if (_selectedNode == node) {
      selectNode(node.parent!);
    }

    // Remove the node from the tree
    node.removeFromTree();
    notifyListeners();
  }

  /// Get all nodes in the tree
  List<GraphNode> getAllNodes() {
    return _rootNode?.getAllNodes() ?? [];
  }

  /// Reset the graph to initial state
  void resetGraph() {
    _initializeGraph();
  }
}
