import 'package:flutter/material.dart';
import '../game_board.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameBoardController _gameController;

  @override
  void initState() {
    super.initState();
    _gameController = GameBoardController();
  }

  void _restartGame() {
    setState(() {
      _gameController = GameBoardController();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscaminas 6x6'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              // Nombre agregado aquí
              Padding(
                padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                child: Text(
                  'Rodolfo Hernández Hernández',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ),
              
              Padding(
                padding: EdgeInsets.all(constraints.maxHeight * 0.02),
                child: ElevatedButton(
                  onPressed: _restartGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                  child: const Text('Reiniciar Juego'),
                ),
              ),
              Expanded(
                child: Center(
                  child: GameBoard(controller: _gameController),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}