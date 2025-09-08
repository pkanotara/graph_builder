class GraphNode {
  final String id;
  String label;
  bool isSelected;
  List<GraphNode> children;
  GraphNode? parent;

  GraphNode({
    required this.id,
    required this.label,
    this.isSelected = false,
    List<GraphNode>? children,
    this.parent,
  }) : children = children ?? [];

  /// Add a child node to this node
  void addChild(GraphNode child) {
    child.parent = this;
    children.add(child);
  }

  /// Remove a child node from this node
  void removeChild(GraphNode child) {
    child.parent = null;
    children.remove(child);
  }

  /// Remove this node and all its descendants from the tree
  void removeFromTree() {
    if (parent != null) {
      parent!.removeChild(this);
    }
    // Clear all children relationships
    for (final child in children) {
      child.parent = null;
    }
    children.clear();
  }

  /// Get all nodes in the tree (this node and all descendants)
  List<GraphNode> getAllNodes() {
    List<GraphNode> nodes = [this];
    for (final child in children) {
      nodes.addAll(child.getAllNodes());
    }
    return nodes;
  }

  /// Find the root node of this tree
  GraphNode getRoot() {
    GraphNode current = this;
    while (current.parent != null) {
      current = current.parent!;
    }
    return current;
  }

  /// Get the depth/level of this node (root is level 0)
  int getLevel() {
    int level = 0;
    GraphNode? current = parent;
    while (current != null) {
      level++;
      current = current.parent;
    }
    return level;
  }

  @override
  String toString() {
    return 'GraphNode(id: $id, label: $label, children: ${children.length})';
  }
}
