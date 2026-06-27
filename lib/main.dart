import 'package:flutter/material.dart';
import 'package:flutter_chess_board/flutter_chess_board.dart';

void main() {
  runApp(const PlayStoreChessApp());
}

class PlayStoreChessApp extends StatelessWidget {
  const PlayStoreChessApp({Key? key}) : super(key: key);

  @override
  Widget build(key) {
    return MaterialApp(
      title: 'Grandmaster Chess',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.amber,
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
      ),
      home: const ChessGamePage(),
    );
  }
}

class ChessGamePage extends StatefulWidget {
  const ChessGamePage({Key? key}) : super(key: key);

  @override
  State<ChessGamePage> createState() => _ChessGamePageState();
}

class _ChessGamePageState extends State<ChessGamePage> {
  // The controller handles all move inputs and game rules under the hood
  late ChessBoardController _controller;
  String _gameStatus = "White's Turn";

  @override
  void initState() {
    super.initState();
    _controller = ChessBoardController();
    
    // Listen for moves to update the game status (check, checkmate, draw)
    _controller.addListener(_updateGameStatus);
  }

  void _updateGameStatus() {
    if (!mounted) return;

    setState(() {
      if (_controller.isCheckmate()) {
        _gameStatus = "Game Over: Checkmate!";
        _showGameOverDialog("Checkmate!");
      } else if (_controller.isDraw()) {
        _gameStatus = "Game Over: It's a Draw!";
        _showGameOverDialog("Draw!");
      } else if (_controller.isGameOver()) {
        _gameStatus = "Game Over!";
        _showGameOverDialog("Game Over!");
      } else {
        // Find out whose turn it is
        // 'w' stands for White, 'b' stands for Black
        final nextTurn = _controller.game.turn.toString();
        _gameStatus = nextTurn == 'w' ? "White's Turn" : "Black's Turn";
      }
    });
  }

  void _showGameOverDialog(String result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Match Finished"),
          content: Text(result),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: const Text("Play Again"),
            ),
          ],
        );
      },
    );
  }

  void _resetGame() {
    setState(() {
      _controller.resetGame();
      _gameStatus = "White's Turn";
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_updateGameStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grandmaster Chess'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2C2C2C),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Game',
            onPressed: _resetGame,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2C),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _gameStatus,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
            
            // The Interactive Chess Board
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ChessBoard(
                controller: _controller,
                boardColor: BoardColor.brown,
                boardOrientation: PlayerColor.white,
              ),
            ),

            const SizedBox(height: 24),
            
            // Decorative Prompt Info
            const Text(
              "Drag and drop pieces to make your move.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
