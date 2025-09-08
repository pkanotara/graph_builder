# Graph Builder

A Flutter app for creating and managing visual tree-like graphs with interactive nodes.

## Features

- **Interactive Tree Creation**: Start with a root node and add children by selecting nodes and tapping the + button
- **Visual Node Selection**: Tap any node to select it (highlighted with blue glow)
- **Node Deletion**: Delete any non-root node and all its children using the X button
- **Responsive Layout**: Automatic tree layout with proper spacing and connections
- **Smooth Animations**: Scale animations for node creation and selection feedback
- **Color-Coded Levels**: Different colors for different tree levels for visual clarity
- **Zoom and Pan**: Interactive viewer for navigating large trees

## How to Use

1. **Add Nodes**: Select a node (tap on it) and press the floating action button (+) to add a child
2. **Select Nodes**: Tap any node to select it (shows blue glow border)
3. **Delete Nodes**: Tap the X button on any non-root node to delete it and all its children
4. **Navigate**: Use zoom and pan gestures to explore large trees
5. **Reset**: Use the refresh button in the app bar to reset to initial state

## Getting Started

### Prerequisites
- Flutter SDK
- Chrome browser (for web testing) or mobile device/emulator

### Running the App

```bash
# Get dependencies
flutter pub get

# Run on web
flutter run -d chrome

# Run on mobile device
flutter run
```

## Architecture

- **Models**: `GraphNode` class for tree data structure
- **Controllers**: `GraphController` for state management using Provider
- **Views**: Main screen with graph visualization
- **Widgets**: Custom node widgets with selection and deletion functionality

## Technical Details

- Built with Flutter and Dart
- Uses Provider for state management
- Custom painting for connection lines
- Responsive tree layout algorithm
- Material 3 design with dark theme
