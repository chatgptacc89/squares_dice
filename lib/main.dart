import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const SquaresAndDiceApp());
}

class SquaresAndDiceApp extends StatelessWidget {
  const SquaresAndDiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Squares and Dice',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  static const int gridSize = 5;
  static const int totalSquares = 16;
  
  late List<List<bool>> horizontalLines;
  late List<List<bool>> verticalLines;
  late List<List<int>> squareOwners;
  
  int currentPlayer = 1; // 1 or 2
  int diceValue = 1;
  int remainingMoves = 0;
  int player1Score = 0;
  int player2Score = 0;
  bool isGameOver = false;
  bool isDiceRolling = false;
  
  late AnimationController _diceController;
  late Animation<double> _diceAnimation;
  
  final Random _random = Random();
  
  @override
  void initState() {
    super.initState();
    _initializeGame();
    
    _diceController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _diceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _diceController,
      curve: Curves.easeInOut,
    ));
  }
  
  void _initializeGame() {
    horizontalLines = List.generate(
      gridSize - 1,
      (i) => List.generate(gridSize, (j) => false),
    );
    
    verticalLines = List.generate(
      gridSize,
      (i) => List.generate(gridSize - 1, (j) => false),
    );
    
    squareOwners = List.generate(
      gridSize - 1,
      (i) => List.generate(gridSize - 1, (j) => 0),
    );
    
    currentPlayer = 1;
    diceValue = 1;
    remainingMoves = 0;
    player1Score = 0;
    player2Score = 0;
    isGameOver = false;
  }
  
  void _rollDice() {
    if (isDiceRolling || remainingMoves > 0) return;
    
    setState(() {
      isDiceRolling = true;
    });
    
    _diceController.forward().then((_) {
      setState(() {
        diceValue = _random.nextInt(6) + 1;
        remainingMoves = diceValue;
        isDiceRolling = false;
      });
    });
  }
  
  void _connectDots(int row, int col, bool isHorizontal) {
    if (remainingMoves <= 0 || isGameOver) return;
    
    setState(() {
      if (isHorizontal && row < gridSize - 1 && col < gridSize) {
        if (!horizontalLines[row][col]) {
          horizontalLines[row][col] = true;
          remainingMoves--;
          _checkSquares();
        }
      } else if (!isHorizontal && row < gridSize && col < gridSize - 1) {
        if (!verticalLines[row][col]) {
          verticalLines[row][col] = true;
          remainingMoves--;
          _checkSquares();
        }
      }
      
      if (remainingMoves <= 0) {
        _switchPlayer();
      }
    });
  }
  
  void _checkSquares() {
    for (int i = 0; i < gridSize - 1; i++) {
      for (int j = 0; j < gridSize - 1; j++) {
        if (squareOwners[i][j] == 0) {
          if (_isSquareComplete(i, j)) {
            squareOwners[i][j] = currentPlayer;
            if (currentPlayer == 1) {
              player1Score++;
            } else {
              player2Score++;
            }
          }
        }
      }
    }
    
    if (player1Score + player2Score >= totalSquares) {
      _endGame();
    }
  }
  
  bool _isSquareComplete(int row, int col) {
    return horizontalLines[row][col] &&
           horizontalLines[row][col + 1] &&
           verticalLines[row][col] &&
           verticalLines[row + 1][col];
  }
  
  void _switchPlayer() {
    currentPlayer = currentPlayer == 1 ? 2 : 1;
    diceValue = 1;
    remainingMoves = 0;
  }
  
  void _endGame() {
    setState(() {
      isGameOver = true;
    });
    
    _showGameOverDialog();
  }
  
  void _showGameOverDialog() {
    String winner;
    if (player1Score > player2Score) {
      winner = "Player 1";
    } else if (player2Score > player1Score) {
      winner = "Player 2";
    } else {
      winner = "It's a tie!";
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Game Over!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Final Score:'),
              SizedBox(height: 10),
              Text('Player 1: $player1Score', style: TextStyle(color: Colors.red)),
              Text('Player 2: $player2Score', style: TextStyle(color: Colors.blue)),
              SizedBox(height: 10),
              Text(
                winner == "It's a tie!" ? winner : '$winner wins!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: Text('New Game'),
            ),
          ],
        );
      },
    );
  }
  
  void _resetGame() {
    setState(() {
      _initializeGame();
    });
  }
  
  @override
  void dispose() {
    _diceController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Squares and Dice'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _resetGame,
            icon: Icon(Icons.refresh),
            tooltip: 'New Game',
          ),
        ],
      ),
      body: Column(
        children: [
          // Game Info
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Player 1 Info
                Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: currentPlayer == 1 ? Colors.red.withOpacity(0.3) : Colors.transparent,
                        border: Border.all(
                          color: Colors.red,
                          width: currentPlayer == 1 ? 3 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Player 1',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('Score: $player1Score'),
                  ],
                ),
                
                // Dice Section
                Column(
                  children: [
                    GestureDetector(
                      onTap: _rollDice,
                      child: AnimatedBuilder(
                        animation: _diceAnimation,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _diceAnimation.value * 2 * pi * 3,
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.black, width: 2),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 5,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  '$diceValue',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Moves: $remainingMoves',
                      style: TextStyle(fontSize: 16),
                    ),
                    if (remainingMoves > 0)
                      Text(
                        'Tap lines to connect!',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
                
                // Player 2 Info
                Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: currentPlayer == 2 ? Colors.blue.withOpacity(0.3) : Colors.transparent,
                        border: Border.all(
                          color: Colors.blue,
                          width: currentPlayer == 2 ? 3 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Player 2',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('Score: $player2Score'),
                  ],
                ),
              ],
            ),
          ),
          
          // Game Grid
          Expanded(
            child: Center(
              child: Container(
                padding: EdgeInsets.all(20),
                child: InteractiveGameGrid(
                  horizontalLines: horizontalLines,
                  verticalLines: verticalLines,
                  squareOwners: squareOwners,
                  currentPlayer: currentPlayer,
                  onLineTap: _connectDots,
                ),
              ),
            ),
          ),
          
          // Instructions
          Container(
            padding: EdgeInsets.all(16),
            child: Text(
              'Roll the dice, then tap lines to connect dots and close squares!',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class InteractiveGameGrid extends StatelessWidget {
  final List<List<bool>> horizontalLines;
  final List<List<bool>> verticalLines;
  final List<List<int>> squareOwners;
  final int currentPlayer;
  final Function(int, int, bool) onLineTap;
  
  const InteractiveGameGrid({
    super.key,
    required this.horizontalLines,
    required this.verticalLines,
    required this.squareOwners,
    required this.currentPlayer,
    required this.onLineTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 300,
      child: Stack(
        children: [
          // Draw the grid background
          CustomPaint(
            size: Size(300, 300),
            painter: GridBackgroundPainter(),
          ),
          
          // Interactive horizontal lines
          for (int i = 0; i < 4; i++)
            for (int j = 0; j < 5; j++)
              Positioned(
                left: j * 60.0,
                top: i * 60.0 + 30.0,
                child: GestureDetector(
                  onTap: () => onLineTap(i, j, true),
                  child: Container(
                    width: 60.0,
                    height: 20.0,
                    color: Colors.transparent,
                    child: horizontalLines[i][j]
                        ? Container(
                            height: 4,
                            color: currentPlayer == 1 ? Colors.red : Colors.blue,
                          )
                        : Container(
                            height: 4,
                            color: Colors.grey.withOpacity(0.3),
                          ),
                  ),
                ),
              ),
          
          // Interactive vertical lines
          for (int i = 0; i < 5; i++)
            for (int j = 0; j < 4; j++)
              Positioned(
                left: j * 60.0 + 30.0,
                top: i * 60.0,
                child: GestureDetector(
                  onTap: () => onLineTap(i, j, false),
                  child: Container(
                    width: 20.0,
                    height: 60.0,
                    color: Colors.transparent,
                    child: verticalLines[i][j]
                        ? Container(
                            width: 4,
                            color: currentPlayer == 1 ? Colors.red : Colors.blue,
                          )
                        : Container(
                            width: 4,
                            color: Colors.grey.withOpacity(0.3),
                          ),
                  ),
                ),
              ),
          
          // Draw completed squares with X marks
          for (int i = 0; i < 4; i++)
            for (int j = 0; j < 4; j++)
              if (squareOwners[i][j] > 0)
                Positioned(
                  left: j * 60.0 + 30.0,
                  top: i * 60.0 + 30.0,
                  child: Container(
                    width: 60.0,
                    height: 60.0,
                    child: Center(
                      child: Text(
                        'X',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    decoration: BoxDecoration(
                      color: squareOwners[i][j] == 1 ? Colors.red : Colors.blue,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class GridBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    final dotPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    final gridSize = 5;
    final cellSize = size.width / gridSize;
    
    // Draw dots
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        canvas.drawCircle(
          Offset(j * cellSize, i * cellSize),
          4,
          dotPaint,
        );
      }
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
