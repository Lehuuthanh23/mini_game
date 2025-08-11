import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const Game2048App());
}

class Game2048App extends StatelessWidget {
  const Game2048App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2048',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const Game2048Screen(),
    );
  }
}

class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> with SingleTickerProviderStateMixin {
  List<List<int>> board =
      List.generate(4, (_) => List.filled(4, 0)); // Lưới 4x4
  int score = 0; // Điểm số
  bool isGameOver = false; // Trạng thái thua
  bool isGameWon = false; // Trạng thái thắng
  Random random = Random();
  
  // Animation controller
  late AnimationController _controller;
  String _lastDirection = '';
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    startGame();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Bắt đầu trò chơi: thêm 2 ô số ngẫu nhiên
  void startGame() {
    board = List.generate(4, (_) => List.filled(4, 0));
    score = 0;
    isGameOver = false;
    isGameWon = false;
    addNewTile();
    addNewTile();
  }

  // Thêm ô mới (2 hoặc 4) vào vị trí ngẫu nhiên
  void addNewTile() {
    List<int> emptyTiles = [];
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (board[i][j] == 0) {
          emptyTiles.add(i * 4 + j);
        }
      }
    }
    if (emptyTiles.isNotEmpty) {
      int index = emptyTiles[random.nextInt(emptyTiles.length)];
      int row = index ~/ 4;
      int col = index % 4;
      board[row][col] = random.nextDouble() < 0.9 ? 2 : 4;
    }
  }

  // Xử lý di chuyển và hợp nhất ô
  bool moveLeft() {
    bool moved = false;
    for (int i = 0; i < 4; i++) {
      List<int> newRow = [];
      int lastMerged = -1;
      // Thu thập các ô không trống
      for (int j = 0; j < 4; j++) {
        if (board[i][j] != 0) {
          if (newRow.isNotEmpty &&
              newRow.last == board[i][j] &&
              lastMerged != newRow.length - 1) {
            newRow[newRow.length - 1] *= 2;
            score += newRow[newRow.length - 1];
            lastMerged = newRow.length - 1;
            if (newRow.last == 2048) isGameWon = true;
          } else {
            newRow.add(board[i][j]);
          }
        }
      }
      // Điền các ô còn lại bằng 0
      while (newRow.length < 4) {
        newRow.add(0);
      }
      // Kiểm tra xem có thay đổi không
      if (newRow.join() != board[i].join()) moved = true;
      board[i] = newRow;
    }
    return moved;
  }

  // Xoay lưới 90 độ ngược chiều kim đồng hồ
  List<List<int>> rotateBoard(List<List<int>> input) {
    List<List<int>> result = List.generate(4, (_) => List.filled(4, 0));
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        result[j][3 - i] = input[i][j];
      }
    }
    return result;
  }

  // Xử lý các hướng di chuyển
  Future<bool> move(String direction) async {
    if (_isAnimating) return false;
    _isAnimating = true;
    _lastDirection = direction;
    
    bool moved = false;
    List<List<int>> originalBoard = List.generate(
      4,
      (i) => List.generate(4, (j) => board[i][j]),
    );

    if (direction == 'left') {
      moved = moveLeft();
    } else if (direction == 'right') {
      board = rotateBoard(rotateBoard(board));
      moved = moveLeft();
      board = rotateBoard(rotateBoard(board));
    } else if (direction == 'up') {
      board = rotateBoard(board);
      moved = moveLeft();
      board = rotateBoard(rotateBoard(rotateBoard(board)));
    } else if (direction == 'down') {
      board = rotateBoard(rotateBoard(rotateBoard(board)));
      moved = moveLeft();
      board = rotateBoard(board);
    }

    if (moved) {
      _controller.forward(from: 0).then((_) {
        setState(() {
          addNewTile();
          if (!canMove()) {
            isGameOver = true;
          }
          _isAnimating = false;
        });
      });
    } else {
      _isAnimating = false;
    }
    return moved;
  }

  // Kiểm tra xem còn di chuyển được không
  bool canMove() {
    // Kiểm tra ô trống
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (board[i][j] == 0) return true;
      }
    }
    // Kiểm tra khả năng hợp nhất
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == board[i][j + 1]) return true;
      }
    }
    for (int j = 0; j < 4; j++) {
      for (int i = 0; i < 3; i++) {
        if (board[i][j] == board[i + 1][j]) return true;
      }
    }
    return false;
  }

  // Xử lý vuốt
  void handleSwipe(DragEndDetails details) {
    if (isGameOver || isGameWon) return;
    setState(() {
      if (details.velocity.pixelsPerSecond.dx > 500) {
        move('right');
      } else if (details.velocity.pixelsPerSecond.dx < -500) {
        move('left');
      } else if (details.velocity.pixelsPerSecond.dy < -500) {
        move('down');
      } else if (details.velocity.pixelsPerSecond.dy > 500) {
        move('up');
      }
    });
  }

  // Đặt lại trò chơi
  void resetGame() {
    setState(() {
      startGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2048'),
        centerTitle: true,
      ),
      body: GestureDetector(
        onVerticalDragEnd: handleSwipe,
        onHorizontalDragEnd: handleSwipe,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Hiển thị điểm số
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Điểm: $score',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            // Lưới 4x4
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8.0,
                    mainAxisSpacing: 8.0,
                  ),
                  itemCount: 16,
                  itemBuilder: (context, index) {
                    int row = index ~/ 4;
                    int col = index % 4;
                    int value = board[row][col];
                    return AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        double offset = 0;
                        if (_isAnimating) {
                          if (_lastDirection == 'left') {
                            offset = -_controller.value * 16;
                          } else if (_lastDirection == 'right') {
                            offset = _controller.value * 16;
                          } else if (_lastDirection == 'up') {
                            offset = -_controller.value * 16;
                          } else if (_lastDirection == 'down') {
                            offset = _controller.value * 16;
                          }
                        }
                        
                        return Transform.translate(
                          offset: Offset(
                            _lastDirection == 'left' || _lastDirection == 'right' ? offset : 0,
                            _lastDirection == 'up' || _lastDirection == 'down' ? offset : 0,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: board[row][col] == 0
                                  ? Colors.grey[200]
                                  : Colors.primaries[board[row][col] % Colors.primaries.length]
                                      [300],
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Center(
                              child: Text(
                                board[row][col] == 0 ? '' : '${board[row][col]}',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            // Nút chơi lại
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: resetGame,
                child: const Text('Chơi lại'),
              ),
            ),
            // Thông báo thắng/thua
            if (isGameWon || isGameOver)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  isGameWon ? 'Bạn đã thắng!' : 'Game Over!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
