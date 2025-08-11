import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const TetrisApp());
}

class TetrisApp extends StatelessWidget {
  const TetrisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tetris',
      theme: ThemeData.dark(),
      home: const TetrisGame(),
    );
  }
}

// Định nghĩa các hình dạng Tetromino
class TetrominoShape {
  static const List<List<List<int>>> shapes = [
    // I - Thanh thẳng
    [
      [1, 1, 1, 1]
    ],
    // O - Hình vuông
    [
      [1, 1],
      [1, 1]
    ],
    // T - Hình chữ T
    [
      [0, 1, 0],
      [1, 1, 1]
    ],
    // S - Hình S
    [
      [0, 1, 1],
      [1, 1, 0]
    ],
    // Z - Hình Z
    [
      [1, 1, 0],
      [0, 1, 1]
    ],
    // J - Hình L ngược
    [
      [1, 0, 0],
      [1, 1, 1]
    ],
    // L - Hình L
    [
      [0, 0, 1],
      [1, 1, 1]
    ],
  ];

  static const List<Color> colors = [
    Colors.cyan, // I
    Colors.yellow, // O
    Colors.purple, // T
    Colors.green, // S
    Colors.red, // Z
    Colors.blue, // J
    Colors.orange, // L
  ];
}

class Tetromino {
  List<List<int>> shape;
  int x, y;
  Color color;
  int type;

  Tetromino(this.type, this.x, this.y)
      : shape = TetrominoShape.shapes[type]
            .map((row) => List<int>.from(row))
            .toList(),
        color = TetrominoShape.colors[type];

  // Xoay khối 90 độ
  void rotate() {
    int n = shape.length;
    int m = shape[0].length;
    List<List<int>> rotated =
        List.generate(m, (i) => List.generate(n, (j) => 0));

    for (int i = 0; i < n; i++) {
      for (int j = 0; j < m; j++) {
        rotated[j][n - 1 - i] = shape[i][j];
      }
    }
    shape = rotated;
  }

  // Tạo bản sao
  Tetromino copy() {
    Tetromino newTetromino = Tetromino(type, x, y);
    newTetromino.shape = shape.map((row) => List<int>.from(row)).toList();
    return newTetromino;
  }
}

class TetrisGame extends StatefulWidget {
  const TetrisGame({super.key});

  @override
  State<TetrisGame> createState() => _TetrisGameState();
}

class _TetrisGameState extends State<TetrisGame> {
  static const int boardWidth = 10;
  static const int boardHeight = 20;

  List<List<Color?>> board =
      List.generate(boardHeight, (i) => List.generate(boardWidth, (j) => null));

  Tetromino? currentPiece;
  Tetromino? nextPiece;
  Timer? gameTimer;
  Random random = Random();

  int score = 0;
  int level = 1;
  int lines = 0;
  bool gameOver = false;
  bool isPaused = false;

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    setState(() {
      board = List.generate(
          boardHeight, (i) => List.generate(boardWidth, (j) => null));
      score = 0;
      level = 1;
      lines = 0;
      gameOver = false;
      isPaused = false;
    });

    spawnPiece();
    startTimer();
  }

  void startTimer() {
    gameTimer?.cancel();
    int speed = 1000 - (level - 1) * 100;
    if (speed < 100) speed = 100;

    gameTimer = Timer.periodic(Duration(milliseconds: speed), (timer) {
      if (!isPaused && !gameOver) {
        movePieceDown();
      }
    });
  }

  void spawnPiece() {
    if (nextPiece == null) {
      nextPiece = Tetromino(random.nextInt(7), boardWidth ~/ 2 - 1, 0);
    }

    currentPiece = nextPiece;
    nextPiece = Tetromino(random.nextInt(7), boardWidth ~/ 2 - 1, 0);

    if (currentPiece != null && !isValidPosition(currentPiece!)) {
      setState(() {
        gameOver = true;
      });
      gameTimer?.cancel();
    }
  }

  bool isValidPosition(Tetromino piece) {
    for (int i = 0; i < piece.shape.length; i++) {
      for (int j = 0; j < piece.shape[i].length; j++) {
        if (piece.shape[i][j] == 1) {
          int boardX = piece.x + j;
          int boardY = piece.y + i;

          if (boardX < 0 ||
              boardX >= boardWidth ||
              boardY >= boardHeight ||
              (boardY >= 0 && board[boardY][boardX] != null)) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void movePieceDown() {
    if (currentPiece == null) return;

    currentPiece!.y++;
    if (!isValidPosition(currentPiece!)) {
      currentPiece!.y--;
      placePiece();
      clearLines();
      spawnPiece();
    }
    setState(() {});
  }

  void movePieceLeft() {
    if (currentPiece == null || isPaused || gameOver) return;

    currentPiece!.x--;
    if (!isValidPosition(currentPiece!)) {
      currentPiece!.x++;
    }
    setState(() {});
  }

  void movePieceRight() {
    if (currentPiece == null || isPaused || gameOver) return;

    currentPiece!.x++;
    if (!isValidPosition(currentPiece!)) {
      currentPiece!.x--;
    }
    setState(() {});
  }

  void rotatePiece() {
    if (currentPiece == null || isPaused || gameOver) return;

    Tetromino temp = currentPiece!.copy();
    temp.rotate();

    if (isValidPosition(temp)) {
      currentPiece = temp;
      setState(() {});
    }
  }

  void dropPiece() {
    if (currentPiece == null || isPaused || gameOver) return;

    while (isValidPosition(currentPiece!)) {
      currentPiece!.y++;
    }
    currentPiece!.y--;
    movePieceDown();
  }

  void placePiece() {
    if (currentPiece == null) return;

    for (int i = 0; i < currentPiece!.shape.length; i++) {
      for (int j = 0; j < currentPiece!.shape[i].length; j++) {
        if (currentPiece!.shape[i][j] == 1) {
          int boardX = currentPiece!.x + j;
          int boardY = currentPiece!.y + i;
          if (boardY >= 0 &&
              boardY < boardHeight &&
              boardX >= 0 &&
              boardX < boardWidth) {
            board[boardY][boardX] = currentPiece!.color;
          }
        }
      }
    }
  }

  void clearLines() {
    int linesCleared = 0;

    for (int i = boardHeight - 1; i >= 0; i--) {
      bool fullLine = true;
      for (int j = 0; j < boardWidth; j++) {
        if (board[i][j] == null) {
          fullLine = false;
          break;
        }
      }

      if (fullLine) {
        board.removeAt(i);
        board.insert(0, List.generate(boardWidth, (j) => null));
        linesCleared++;
        i++; // Kiểm tra lại hàng này
      }
    }

    if (linesCleared > 0) {
      setState(() {
        lines += linesCleared;
        score += linesCleared * 100 * level;
        level = (lines ~/ 10) + 1;
      });
      startTimer(); // Tăng tốc độ
    }
  }

  void togglePause() {
    setState(() {
      isPaused = !isPaused;
    });
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Row(
              children: [
                // Bảng game chính
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: AspectRatio(
                      aspectRatio: boardWidth / boardHeight,
                      child: Container(
                        color: Colors.grey[900],
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: boardWidth,
                          ),
                          itemCount: boardWidth * boardHeight,
                          itemBuilder: (context, index) {
                            int row = index ~/ boardWidth;
                            int col = index % boardWidth;

                            Color? cellColor = board[row][col];

                            // Hiển thị khối đang rơi
                            if (currentPiece != null) {
                              int relativeRow = row - currentPiece!.y;
                              int relativeCol = col - currentPiece!.x;

                              if (relativeRow >= 0 &&
                                  relativeRow < currentPiece!.shape.length &&
                                  relativeCol >= 0 &&
                                  relativeCol <
                                      currentPiece!.shape[relativeRow].length &&
                                  currentPiece!.shape[relativeRow]
                                          [relativeCol] ==
                                      1) {
                                cellColor = currentPiece!.color;
                              }
                            }

                            return Container(
                              decoration: BoxDecoration(
                                color: cellColor ?? Colors.transparent,
                                border: Border.all(
                                  color: Colors.grey[800]!,
                                  width: 0.5,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // Panel thông tin và điều khiển
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Thông tin điểm số
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text('SCORE: $score',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text('LEVEL: $level',
                                  style: const TextStyle(fontSize: 16)),
                              const SizedBox(height: 4),
                              Text('LINES: $lines',
                                  style: const TextStyle(fontSize: 16)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Khối tiếp theo
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              const Text('NEXT:',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              if (nextPiece != null)
                                Container(
                                  height: 60,
                                  child: GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount:
                                          nextPiece!.shape[0].length,
                                    ),
                                    itemCount: nextPiece!.shape.length *
                                        nextPiece!.shape[0].length,
                                    itemBuilder: (context, index) {
                                      int row =
                                          index ~/ nextPiece!.shape[0].length;
                                      int col =
                                          index % nextPiece!.shape[0].length;

                                      return Container(
                                        decoration: BoxDecoration(
                                          color: nextPiece!.shape[row][col] == 1
                                              ? nextPiece!.color
                                              : Colors.transparent,
                                          border: Border.all(
                                              color: Colors.grey[600]!,
                                              width: 0.5),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Nút điều khiển
                        Expanded(
                          child: Column(
                            children: [
                              // Nút xoay
                              ElevatedButton(
                                onPressed: rotatePiece,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  minimumSize: const Size(80, 50),
                                ),
                                child: const Text('XOAY',
                                    style: TextStyle(color: Colors.white)),
                              ),

                              const SizedBox(height: 10),

                              // Nút di chuyển
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  ElevatedButton(
                                    onPressed: movePieceLeft,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      minimumSize: const Size(60, 50),
                                    ),
                                    child: const Text('←',
                                        style: TextStyle(
                                            fontSize: 20, color: Colors.white)),
                                  ),
                                  ElevatedButton(
                                    onPressed: movePieceRight,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      minimumSize: const Size(60, 50),
                                    ),
                                    child: const Text('→',
                                        style: TextStyle(
                                            fontSize: 20, color: Colors.white)),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              // Nút thả xuống
                              ElevatedButton(
                                onPressed: dropPiece,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  minimumSize: const Size(double.infinity, 50),
                                ),
                                child: const Text('XUỐNG',
                                    style: TextStyle(color: Colors.white)),
                              ),

                              const SizedBox(height: 20),

                              // Nút tạm dừng
                              ElevatedButton(
                                onPressed: togglePause,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  minimumSize: const Size(double.infinity, 50),
                                ),
                                child: Text(isPaused ? 'TIẾP TỤC' : 'TẠM DỪNG',
                                    style:
                                        const TextStyle(color: Colors.white)),
                              ),

                              const SizedBox(height: 10),

                              // Nút chơi lại
                              ElevatedButton(
                                onPressed: startGame,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.purple,
                                  minimumSize: const Size(double.infinity, 50),
                                ),
                                child: const Text('CHƠI LẠI',
                                    style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Hiển thị game over overlay
          if (gameOver)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black.withOpacity(0.8),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red, width: 2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'GAME OVER!',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Điểm số cuối: $score',
                        style:
                            const TextStyle(fontSize: 20, color: Colors.white),
                      ),
                      Text(
                        'Level: $level',
                        style:
                            const TextStyle(fontSize: 18, color: Colors.white),
                      ),
                      Text(
                        'Lines: $lines',
                        style:
                            const TextStyle(fontSize: 18, color: Colors.white),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: startGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          minimumSize: const Size(150, 50),
                        ),
                        child: const Text('CHƠI LẠI',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
