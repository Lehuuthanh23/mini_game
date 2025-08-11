import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const SimonSaysApp());
}

class SimonSaysApp extends StatelessWidget {
  const SimonSaysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simon Says',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: const SimonSaysScreen(),
    );
  }
}

class SimonSaysScreen extends StatefulWidget {
  const SimonSaysScreen({super.key});

  @override
  State<SimonSaysScreen> createState() => _SimonSaysScreenState();
}

class _SimonSaysScreenState extends State<SimonSaysScreen> {
  List<int> sequence = []; // Chuỗi màu do máy tạo
  List<int> playerSequence = []; // Chuỗi màu người chơi nhập
  int score = 0; // Điểm số
  bool isGameOver = false; // Trạng thái trò chơi kết thúc
  bool isShowingSequence = false; // Đang phát chuỗi
  int currentSequenceIndex = 0; // Chỉ số màu đang phát
  List<Color> colors = [
    Colors.red[600]!, // 0
    Colors.green[600]!, // 1
    Colors.blue[600]!, // 2
    Colors.yellow[600]!, // 3
  ];
  List<Color> highlightColors = [
    Colors.red[300]!, // 0
    Colors.green[300]!, // 1
    Colors.blue[300]!, // 2
    Colors.yellow[300]!, // 3
  ];
  List<bool> isHighlighted = [
    false,
    false,
    false,
    false
  ]; // Trạng thái sáng của nút
  Random random = Random();
  Timer? sequenceTimer;

  @override
  void initState() {
    super.initState();
    startGame();
  }

  // Bắt đầu hoặc reset trò chơi
  void startGame() {
    setState(() {
      sequence = [];
      playerSequence = [];
      score = 0;
      isGameOver = false;
      isShowingSequence = false;
      isHighlighted = [false, false, false, false];
    });
    addToSequence();
  }

  // Thêm màu mới vào chuỗi và phát
  void addToSequence() {
    setState(() {
      sequence.add(random.nextInt(4));
      playerSequence = [];
      currentSequenceIndex = 0;
      isShowingSequence = true;
    });
    playSequence();
  }

  // Phát chuỗi màu
  void playSequence() {
    if (currentSequenceIndex < sequence.length) {
      setState(() {
        isHighlighted = [false, false, false, false];
        isHighlighted[sequence[currentSequenceIndex]] = true;
      });
      sequenceTimer = Timer(const Duration(milliseconds: 500), () {
        setState(() {
          isHighlighted = [false, false, false, false];
        });
        sequenceTimer = Timer(const Duration(milliseconds: 200), () {
          currentSequenceIndex++;
          playSequence();
        });
      });
    } else {
      setState(() {
        isShowingSequence = false;
        currentSequenceIndex = 0;
      });
    }
  }

  // Xử lý nhấn nút màu
  void handleButtonPress(int index) {
    if (isGameOver || isShowingSequence) return;

    setState(() {
      playerSequence.add(index);
      isHighlighted = [false, false, false, false];
      isHighlighted[index] = true;
    });

    // Tắt highlight sau 200ms
    Timer(const Duration(milliseconds: 200), () {
      setState(() {
        isHighlighted = [false, false, false, false];
      });
    });

    // Kiểm tra chuỗi người chơi
    if (playerSequence[playerSequence.length - 1] !=
        sequence[playerSequence.length - 1]) {
      setState(() {
        isGameOver = true;
      });
      showGameOverDialog();
    } else if (playerSequence.length == sequence.length) {
      setState(() {
        score++;
      });
      Timer(const Duration(milliseconds: 500), () {
        addToSequence();
      });
    }
  }

  // Hiển thị hộp thoại kết thúc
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
    sequenceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.blue[50],
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue[100]!, Colors.purple[100]!],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Hiển thị điểm số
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
                  // Thông báo trạng thái
                  Text(
                    isShowingSequence ? 'Quan sát chuỗi!' : 'Lặp lại chuỗi!',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  // Lưới 4 nút màu - responsive
                  Flexible(
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 350,
                        maxHeight: 350,
                      ),
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16.0,
                            mainAxisSpacing: 16.0,
                            physics: const NeverScrollableScrollPhysics(),
                            children: List.generate(4, (index) {
                              return GestureDetector(
                                onTap: () => handleButtonPress(index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isHighlighted[index]
                                        ? highlightColors[index]
                                        : colors[index],
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 8.0,
                                        offset: const Offset(2.0, 2.0),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Nút chơi lại
                  ElevatedButton(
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
                ],
              ),
            ),
          ),
        ));
  }
}
