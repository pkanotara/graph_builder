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
    if (_selectedNode == null || _rootNode == null) return;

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
    if (node == _rootNode || _rootNode == null) {
      // Cannot delete the root node or if no root exists
      return;
    }
    
    if (node.parent == null) {
      // Additional safety check - cannot delete orphaned nodes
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
  
  /// Edit the label of a node
  void editNodeLabel(GraphNode node, String newLabel) {
    if (newLabel.trim().isEmpty) return;
    if (_rootNode == null) return;
    
    // Validate that the node exists in our tree
    final allNodes = _rootNode!.getAllNodes();
    if (!allNodes.contains(node)) return;
    
    node.label = newLabel.trim();
    notifyListeners();
  }
  
  /// Duplicate a node and its subtree
  void duplicateNode(GraphNode node) {
    if (node.parent == null) return; // Cannot duplicate root
    
    final duplicatedNode = _duplicateSubtree(node);
    node.parent!.addChild(duplicatedNode);
    notifyListeners();
  }
  
  /// Move a node to a different parent
  void moveNode(GraphNode nodeToMove, GraphNode newParent) {
    if (nodeToMove == _rootNode) return; // Cannot move root
    if (newParent == nodeToMove) return; // Cannot move to itself
    if (_isAncestor(nodeToMove, newParent)) return; // Cannot create cycles
    
    // Remove from current parent
    nodeToMove.parent?.removeChild(nodeToMove);
    
    // Add to new parent
    newParent.addChild(nodeToMove);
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
  
  // Graph Theory Properties
  
  /// Get the total number of nodes in the graph
  int get nodeCount {
    return _rootNode?.getAllNodes().length ?? 0;
  }
  
  /// Get the height/depth of the tree (maximum level)
  int get treeHeight {
    if (_rootNode == null) return 0;
    return _getMaxDepth(_rootNode!);
  }
  
  /// Get the number of leaf nodes (nodes with no children)
  int get leafNodeCount {
    if (_rootNode == null) return 0;
    return _rootNode!.getAllNodes().where((node) => node.children.isEmpty).length;
  }
  
  /// Get the number of internal nodes (nodes with children, excluding leaves)
  int get internalNodeCount {
    if (_rootNode == null) return 0;
    return _rootNode!.getAllNodes().where((node) => node.children.isNotEmpty).length;
  }
  
  /// Get the branching factor (average number of children per internal node)
  double get averageBranchingFactor {
    if (_rootNode == null) return 0.0;
    final internalNodes = _rootNode!.getAllNodes().where((node) => node.children.isNotEmpty);
    if (internalNodes.isEmpty) return 0.0;
    
    final totalChildren = internalNodes.fold(0, (sum, node) => sum + node.children.length);
    return totalChildren / internalNodes.length;
  }
  
  /// Get nodes at a specific level
  List<GraphNode> getNodesAtLevel(int level) {
    if (_rootNode == null) return [];
    final result = <GraphNode>[];
    _getNodesAtLevel(_rootNode!, 0, level, result);
    return result;
  }
  
  /// Get the width of the tree at each level
  Map<int, int> get levelWidths {
    final widths = <int, int>{};
    for (int i = 0; i <= treeHeight; i++) {
      widths[i] = getNodesAtLevel(i).length;
    }
    return widths;
  }
  
  /// Get the path from root to a specific node
  List<GraphNode> getPathToNode(GraphNode target) {
    final path = <GraphNode>[];
    GraphNode? current = target;
    
    while (current != null) {
      path.insert(0, current);
      current = current.parent;
    }
    
    return path;
  }
  
  /// Check if the tree is balanced (height difference between subtrees <= 1)
  bool get isBalanced {
    if (_rootNode == null) return true;
    return _isBalancedHelper(_rootNode!) != -1;
  }
  
  // Helper methods
  
  int _getMaxDepth(GraphNode node) {
    if (node.children.isEmpty) return 0;
    return 1 + node.children.map(_getMaxDepth).reduce((a, b) => a > b ? a : b);
  }
  
  void _getNodesAtLevel(GraphNode node, int currentLevel, int targetLevel, List<GraphNode> result) {
    if (currentLevel == targetLevel) {
      result.add(node);
      return;
    }
    
    for (final child in node.children) {
      _getNodesAtLevel(child, currentLevel + 1, targetLevel, result);
    }
  }
  
  int _isBalancedHelper(GraphNode node) {
    if (node.children.isEmpty) return 0;
    
    final leftHeight = node.children.isNotEmpty ? _isBalancedHelper(node.children.first) : 0;
    if (leftHeight == -1) return -1;
    
    final rightHeight = node.children.length > 1 ? _isBalancedHelper(node.children[1]) : 0;
    if (rightHeight == -1) return -1;
    
    if ((leftHeight - rightHeight).abs() > 1) return -1;
    
    return 1 + (leftHeight > rightHeight ? leftHeight : rightHeight);
  }
  
  GraphNode _duplicateSubtree(GraphNode original) {
    _nodeCounter++;
    final duplicated = GraphNode(
      id: 'node_$_nodeCounter',
      label: '${original.label}_copy',
    );
    
    // Duplicate all children recursively
    for (final child in original.children) {
      duplicated.addChild(_duplicateSubtree(child));
    }
    
    return duplicated;
  }
  
  bool _isAncestor(GraphNode ancestor, GraphNode descendant) {
    GraphNode? current = descendant.parent;
    while (current != null) {
      if (current == ancestor) return true;
      current = current.parent;
    }
    return false;
  }
}
