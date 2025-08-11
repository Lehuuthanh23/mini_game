import 'package:flutter/material.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic-Tac-Toe',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            textStyle: const TextStyle(fontSize: 18),
          ),
        ),
      ),
      home: const TicTacToeScreen(),
    );
  }
}

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<String> board = List.filled(9, '');
  bool isXTurn = true;
  String winner = '';
  int moveCount = 0;
  bool isVsComputer = false; // Chế độ chơi với máy
  bool isComputerFirst = false; // Máy đi trước hay không

  // Kiểm tra điều kiện thắng
  String checkWinner() {
    // Các trường hợp thắng: 3 hàng, 3 cột, 2 đường chéo
    List<List<int>> winConditions = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Hàng
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Cột
      [0, 4, 8], [2, 4, 6], // Chéo
    ];

    for (var condition in winConditions) {
      if (board[condition[0]] != '' &&
          board[condition[0]] == board[condition[1]] &&
          board[condition[1]] == board[condition[2]]) {
        return board[condition[0]]; // Trả về X hoặc O
      }
    }

    // Kiểm tra hòa
    if (moveCount == 9) {
      return 'Draw';
    }

    return ''; // Chưa có người thắng
  }

  // Di chuyển của máy
  void computerMove() {
    if (winner != '' ||
        !isVsComputer ||
        (isXTurn && !isComputerFirst) ||
        (!isXTurn && isComputerFirst)) {
      return;
    }

    // Tìm nước đi tốt nhất cho máy
    int bestMove = -1;
    int bestScore = -1000;

    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = isComputerFirst ? 'X' : 'O';
        int score = minimax(board, 0, false, isComputerFirst);
        board[i] = '';

        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }

    if (bestMove != -1) {
      handleTap(bestMove);
    }
  }

  // Thuật toán minimax cho AI
  int minimax(List<String> board, int depth, bool isMaximizing, bool isX) {
    String result = checkWinner();
    if (result != '') {
      if (result == 'Draw') return 0;
      if (result == (isComputerFirst ? 'X' : 'O')) return 10 - depth;
      return depth - 10;
    }

    if (isMaximizing) {
      int bestScore = -1000;
      for (int i = 0; i < 9; i++) {
        if (board[i] == '') {
          board[i] = isX ? 'X' : 'O';
          int score = minimax(board, depth + 1, false, isX);
          board[i] = '';
          bestScore = score > bestScore ? score : bestScore;
        }
      }
      return bestScore;
    } else {
      int bestScore = 1000;
      for (int i = 0; i < 9; i++) {
        if (board[i] == '') {
          board[i] = isX ? 'O' : 'X';
          int score = minimax(board, depth + 1, true, isX);
          board[i] = '';
          bestScore = score < bestScore ? score : bestScore;
        }
      }
      return bestScore;
    }
  }

  // Xử lý khi nhấn vào ô
  void handleTap(int index) {
    if (board[index] == '' && winner == '') {
      setState(() {
        board[index] = isXTurn ? 'X' : 'O';
        moveCount++;
        isXTurn = !isXTurn;
        winner = checkWinner();
      });

      if (winner != '') {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              winner == 'Draw' ? 'Hòa!' : 'Người thắng: $winner',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            content: const Text('Bạn có muốn chơi lại không?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  resetGame();
                },
                child: const Text('Chơi lại', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        );
      } else if (isVsComputer) {
        // Nếu đang chơi với máy, cho máy đi
        Future.delayed(const Duration(milliseconds: 500), () {
          computerMove();
        });
      }
    }
  }

  // Đặt lại trò chơi
  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      isXTurn = true;
      winner = '';
      moveCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Tic-Tac-Toe Game',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.indigo[100]!, Colors.indigo[50]!],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hiển thị lượt chơi
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  winner == ''
                      ? 'Lượt chơi: ${isXTurn ? 'X' : 'O'}'
                      : winner == 'Draw'
                          ? 'Hòa!'
                          : 'Người thắng: $winner',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              // Lưới 3x3
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 4.0,
                      mainAxisSpacing: 4.0,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => handleTap(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.3),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              board[index],
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: board[index] == 'X'
                                    ? Colors.blue[700]
                                    : board[index] == 'O'
                                        ? Colors.red[700]
                                        : Colors.transparent,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Nút chơi lại và chọn chế độ
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: resetGame,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                          ),
                          child: const Text('Chơi lại'),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isVsComputer = !isVsComputer;
                              resetGame();
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isVsComputer ? Colors.orange : Colors.blue,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                          ),
                          child: Text(
                              isVsComputer ? 'Chơi với người' : 'Chơi với máy'),
                        ),
                      ],
                    ),
                    if (isVsComputer) ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                isComputerFirst = !isComputerFirst;
                                resetGame();
                                if (isComputerFirst) {
                                  computerMove();
                                }
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                            ),
                            child: Text(isComputerFirst
                                ? 'Máy đi trước'
                                : 'Người đi trước'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
