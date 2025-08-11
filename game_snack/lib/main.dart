import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const SnakeGameApp());
}

class SnakeGameApp extends StatelessWidget {
  const SnakeGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snake Game',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: const SnakeGameScreen(),
    );
  }
}

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  static const int gridSize = 20; // 20x20 grid
  List<int> snake = [45, 44]; // Initial snake positions (indices)
  int food = 65; // Initial food position
  String direction = 'right'; // Initial direction
  int score = 0; // Score
  bool isGameOver = false; // Game over state
  Timer? gameTimer; // Timer for snake movement
  Random random = Random();
  String difficulty = 'easy'; // Difficulty level: easy, medium, hard
  bool isPaused = false; // Pause state

  // Speed settings for different difficulty levels
  final Map<String, Duration> speedSettings = {
    'easy': Duration(milliseconds: 200),
    'medium': Duration(milliseconds: 150),
    'hard': Duration(milliseconds: 100),
  };

  @override
  void initState() {
    super.initState();
    startGame();
  }

  // Start or reset the game
  // Toggle pause state
  void togglePause() {
    setState(() {
      isPaused = !isPaused;
    });
  }

  void startGame() {
    setState(() {
      snake = [45, 44]; // Start at center
      food = 65;
      direction = 'right';
      score = 0;
      isGameOver = false;
      isPaused = false;
    });
    gameTimer?.cancel();
    gameTimer = Timer.periodic(speedSettings[difficulty]!, (timer) {
      moveSnake();
    });
  }

  // Generate new food position
  void generateFood() {
    int newFood;
    bool isValidPosition;
    do {
      newFood = random.nextInt(gridSize * gridSize);
      // Kiểm tra xem vị trí mồi có nằm ở biên của lưới không
      int row = newFood ~/ gridSize;
      int col = newFood % gridSize;
      isValidPosition = !snake.contains(newFood) &&
          row > 0 &&
          row < gridSize - 1 &&
          col > 0 &&
          col < gridSize - 1;
    } while (!isValidPosition);
    setState(() {
      food = newFood;
    });
  }

  // Move the snake
  void moveSnake() {
    if (isGameOver || isPaused) return;

    setState(() {
      int head = snake.first;
      int newHead;

      // Calculate new head position based on direction
      switch (direction) {
        case 'up':
          newHead = head - gridSize;
          break;
        case 'down':
          newHead = head + gridSize;
          break;
        case 'left':
          newHead = head - 1;
          break;
        case 'right':
          newHead = head + 1;
          break;
        default:
          return;
      }

      // Check for collisions
      bool hitWall = (direction == 'up' && newHead < 0) ||
          (direction == 'down' && newHead >= gridSize * gridSize) ||
          (direction == 'left' && head % gridSize == 0) ||
          (direction == 'right' && head % gridSize == gridSize - 1);
      bool hitSelf = snake.contains(newHead);

      if (hitWall || hitSelf) {
        gameTimer?.cancel();
        isGameOver = true;
        showGameOverDialog();
        return;
      }

      // Move snake
      snake.insert(0, newHead);
      if (newHead == food) {
        score += 10;
        generateFood();
      } else {
        snake.removeLast();
      }
    });
  }

  // Handle swipe gestures
  void handleSwipe(DragEndDetails details) {
    if (isGameOver || isPaused) return;
    setState(() {
      double dx = details.velocity.pixelsPerSecond.dx;
      double dy = details.velocity.pixelsPerSecond.dy;

      if (dx.abs() > dy.abs()) {
        if (dx > 500 && direction != 'left') {
          direction = 'right';
        } else if (dx < -500 && direction != 'right') {
          direction = 'left';
        }
      } else {
        if (dy < -500 && direction != 'down') {
          direction = 'up';
        } else if (dy > 500 && direction != 'up') {
          direction = 'down';
        }
      }
    });
  }

  // Show game over dialog
  void showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Game Over!'),
        content: Text('Điểm của bạn: $score'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              startGame();
            },
            child: const Text('Chơi lại'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green[100]!, Colors.blue[100]!],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Score and Pause button row
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Điểm: $score',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      shadows: [
                        Shadow(
                          blurRadius: 4.0,
                          color: Colors.black26,
                          offset: Offset(2.0, 2.0),
                        ),
                      ],
                    ),
                  ),
                  if (!isGameOver) // Chỉ hiển thị nút tạm dừng khi game chưa kết thúc
                    ElevatedButton.icon(
                      onPressed: togglePause,
                      icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
                      label: Text(isPaused ? 'Tiếp tục' : 'Tạm dừng'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isPaused ? Colors.green[600] : Colors.orange[600],
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                      ),
                    ),
                ],
              ),
            ),
            // Game grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: GestureDetector(
                  onVerticalDragEnd: handleSwipe,
                  onHorizontalDragEnd: handleSwipe,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridSize,
                      crossAxisSpacing: 2.0,
                      mainAxisSpacing: 2.0,
                    ),
                    itemCount: gridSize * gridSize,
                    itemBuilder: (context, index) {
                      Color cellColor;
                      if (snake.contains(index)) {
                        cellColor = Colors.green[700]!;
                      } else if (index == food) {
                        cellColor = Colors.red[600]!;
                      } else {
                        cellColor = Colors.grey[300]!;
                      }
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        decoration: BoxDecoration(
                          color: cellColor,
                          borderRadius: BorderRadius.circular(4.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 2.0,
                              offset: const Offset(1.0, 1.0),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Difficulty selection
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        difficulty = 'easy';
                        if (!isGameOver) startGame();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: difficulty == 'easy'
                          ? Colors.green[600]
                          : Colors.grey[400],
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                    ),
                    child: const Text('Dễ'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        difficulty = 'medium';
                        if (!isGameOver) startGame();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: difficulty == 'medium'
                          ? Colors.orange[600]
                          : Colors.grey[400],
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                    ),
                    child: const Text('Trung bình'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        difficulty = 'hard';
                        if (!isGameOver) startGame();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: difficulty == 'hard'
                          ? Colors.red[600]
                          : Colors.grey[400],
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                    ),
                    child: const Text('Khó'),
                  ),
                ],
              ),
            ),
            // Play again button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32.0, vertical: 12.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                child: const Text(
                  'Chơi lại',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
