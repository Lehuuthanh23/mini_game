import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MinesweeperApp());
}

class MinesweeperApp extends StatelessWidget {
  const MinesweeperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minesweeper',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: const MinesweeperScreen(),
    );
  }
}

class MinesweeperScreen extends StatefulWidget {
  const MinesweeperScreen({super.key});

  @override
  State<MinesweeperScreen> createState() => _MinesweeperScreenState();
}

class _MinesweeperScreenState extends State<MinesweeperScreen> {
  static const int gridSize = 9; // 9x9 grid
  static const int totalMines = 10; // Number of mines
  List<List<String>> board = List.generate(
      gridSize, (_) => List.filled(gridSize, 'covered')); // Cell states
  List<List<bool>> mines = List.generate(
      gridSize, (_) => List.filled(gridSize, false)); // Mine locations
  List<List<int>> numbers = List.generate(
      gridSize, (_) => List.filled(gridSize, 0)); // Adjacent mine counts
  int revealedCount = 0; // Count of revealed safe cells
  int flagCount = 0; // Count of flagged cells
  bool isGameOver = false; // Game over state
  bool isGameWon = false; // Game won state
  Random random = Random();

  @override
  void initState() {
    super.initState();
    startGame();
  }

  // Start or reset the game
  void startGame() {
    setState(() {
      board = List.generate(gridSize, (_) => List.filled(gridSize, 'covered'));
      mines = List.generate(gridSize, (_) => List.filled(gridSize, false));
      numbers = List.generate(gridSize, (_) => List.filled(gridSize, 0));
      revealedCount = 0;
      flagCount = 0;
      isGameOver = false;
      isGameWon = false;
      placeMines();
      calculateNumbers();
    });
  }

  // Place mines randomly
  void placeMines() {
    int minesPlaced = 0;
    while (minesPlaced < totalMines) {
      int row = random.nextInt(gridSize);
      int col = random.nextInt(gridSize);
      if (!mines[row][col]) {
        mines[row][col] = true;
        minesPlaced++;
      }
    }
  }

  // Calculate numbers for each cell
  void calculateNumbers() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (mines[i][j]) continue;
        int count = 0;
        for (int di = -1; di <= 1; di++) {
          for (int dj = -1; dj <= 1; dj++) {
            int ni = i + di;
            int nj = j + dj;
            if (ni >= 0 &&
                ni < gridSize &&
                nj >= 0 &&
                nj < gridSize &&
                mines[ni][nj]) {
              count++;
            }
          }
        }
        numbers[i][j] = count;
      }
    }
  }

  // Reveal a cell
  void revealCell(int row, int col) {
    if (isGameOver ||
        isGameWon ||
        board[row][col] == 'flagged' ||
        board[row][col] == 'revealed') {
      return;
    }

    setState(() {
      board[row][col] = 'revealed';
      revealedCount++;

      if (mines[row][col]) {
        isGameOver = true;
        revealAllMines();
        showGameOverDialog();
        return;
      }

      // If empty cell (number = 0), recursively reveal adjacent cells
      if (numbers[row][col] == 0) {
        for (int di = -1; di <= 1; di++) {
          for (int dj = -1; dj <= 1; dj++) {
            int ni = row + di;
            int nj = col + dj;
            if (ni >= 0 && ni < gridSize && nj >= 0 && nj < gridSize) {
              revealCell(ni, nj);
            }
          }
        }
      }

      // Check win condition
      if (revealedCount == gridSize * gridSize - totalMines) {
        isGameWon = true;
        showGameWonDialog();
      }
    });
  }

  // Toggle flag on a cell
  void toggleFlag(int row, int col) {
    if (isGameOver || isGameWon || board[row][col] == 'revealed') {
      return;
    }

    setState(() {
      if (board[row][col] == 'flagged') {
        board[row][col] = 'covered';
        flagCount--;
      } else if (board[row][col] == 'covered') {
        board[row][col] = 'flagged';
        flagCount++;
      }
    });
  }

  // Reveal all mines on game over
  void revealAllMines() {
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (mines[i][j]) {
          board[i][j] = 'revealed';
        }
      }
    }
  }

  // Show game over dialog
  void showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Game Over!'),
        content: Text('Bạn đã chạm phải mìn!\nĐã mở: $revealedCount ô'),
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

  // Show game won dialog
  void showGameWonDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Chúc mừng!'),
        content: Text('Bạn đã thắng!\nĐã mở: $revealedCount ô'),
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue[100]!, Colors.purple[100]!],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Status display
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mìn còn lại: ${totalMines - flagCount}',
                    style: const TextStyle(
                      fontSize: 20,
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
                  Text(
                    'Ô đã mở: $revealedCount',
                    style: const TextStyle(
                      fontSize: 20,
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
                ],
              ),
            ),
            // Game grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridSize,
                    crossAxisSpacing: 2.0,
                    mainAxisSpacing: 2.0,
                  ),
                  itemCount: gridSize * gridSize,
                  itemBuilder: (context, index) {
                    int row = index ~/ gridSize;
                    int col = index % gridSize;
                    String cellState = board[row][col];
                    bool isMine = mines[row][col];
                    int number = numbers[row][col];

                    Color cellColor;
                    String displayText = '';
                    if (cellState == 'covered') {
                      cellColor = Colors.grey[400]!;
                    } else if (cellState == 'flagged') {
                      cellColor = Colors.yellow[600]!;
                      displayText = '🚩';
                    } else if (cellState == 'revealed') {
                      cellColor = isMine ? Colors.red[600]! : Colors.grey[200]!;
                      displayText =
                          isMine ? '💣' : (number > 0 ? '$number' : '');
                    } else {
                      cellColor = Colors.grey[400]!;
                    }

                    return GestureDetector(
                      onTap: () => revealCell(row, col),
                      onLongPress: () => toggleFlag(row, col),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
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
                        child: Center(
                          child: Text(
                            displayText,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: number > 0 &&
                                      cellState == 'revealed' &&
                                      !isMine
                                  ? Colors.blue[800]
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Play again button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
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
