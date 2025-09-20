import 'package:flutter/material.dart';
import 'dart:math';

class Cell {
  bool isMine;
  bool isRevealed;
  bool isFlagged;
  int adjacentMines;
  
  Cell({
    this.isMine = false,
    this.isRevealed = false,
    this.isFlagged = false,
    this.adjacentMines = 0,
  });
}

class GameBoardController {
  List<List<Cell>> board = [];
  bool gameOver = false;
  bool gameWon = false;
  int gridSize = 6;
  int totalMines = 6;
  
  GameBoardController() {
    _initializeBoard();
    _placeMines();
    _calculateAdjacentMines();
  }
  
  void _initializeBoard() {
    board = List.generate(
      gridSize,
      (_) => List.generate(
        gridSize,
        (_) => Cell(),
      ),
    );
  }
  
  void _placeMines() {
    final random = Random();
    int minesPlaced = 0;
    
    while (minesPlaced < totalMines) {
      int row = random.nextInt(gridSize);
      int col = random.nextInt(gridSize);
      
      if (!board[row][col].isMine) {
        board[row][col].isMine = true;
        minesPlaced++;
      }
    }
  }
  
  void _calculateAdjacentMines() {
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        if (!board[row][col].isMine) {
          board[row][col].adjacentMines = _countAdjacentMines(row, col);
        }
      }
    }
  }
  
  int _countAdjacentMines(int row, int col) {
    int count = 0;
    
    for (int i = -1; i <= 1; i++) {
      for (int j = -1; j <= 1; j++) {
        if (i == 0 && j == 0) continue;
        
        int newRow = row + i;
        int newCol = col + j;
        
        if (newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize) {
          if (board[newRow][newCol].isMine) {
            count++;
          }
        }
      }
    }
    
    return count;
  }
  
  void revealCell(int row, int col) {
    if (gameOver || board[row][col].isRevealed || board[row][col].isFlagged) {
      return;
    }
    
    board[row][col].isRevealed = true;
    
    if (board[row][col].isMine) {
      gameOver = true;
      // Revelar todas las minas
      for (int i = 0; i < gridSize; i++) {
        for (int j = 0; j < gridSize; j++) {
          if (board[i][j].isMine) {
            board[i][j].isRevealed = true;
          }
        }
      }
    } else if (board[row][col].adjacentMines == 0) {
      // Revelar celdas adyacentes si no hay minas alrededor
      _revealAdjacentCells(row, col);
    }
    
    _checkGameWin();
  }
  
  void _revealAdjacentCells(int row, int col) {
    for (int i = -1; i <= 1; i++) {
      for (int j = -1; j <= 1; j++) {
        if (i == 0 && j == 0) continue;
        
        int newRow = row + i;
        int newCol = col + j;
        
        if (newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize) {
          if (!board[newRow][newCol].isRevealed && !board[newRow][newCol].isMine) {
            board[newRow][newCol].isRevealed = true;
            if (board[newRow][newCol].adjacentMines == 0) {
              _revealAdjacentCells(newRow, newCol);
            }
          }
        }
      }
    }
  }
  
  void _checkGameWin() {
    int unrevealedSafeCells = 0;
    
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        if (!board[row][col].isRevealed && !board[row][col].isMine) {
          unrevealedSafeCells++;
        }
      }
    }
    
    if (unrevealedSafeCells == 0) {
      gameWon = true;
      gameOver = true;
    }
  }
  
  void resetGame() {
    gameOver = false;
    gameWon = false;
    _initializeBoard();
    _placeMines();
    _calculateAdjacentMines();
  }
}

class GameBoard extends StatefulWidget {
  final GameBoardController controller;
  
  const GameBoard({super.key, required this.controller});
  
  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final cellSize = _calculateCellSize(screenSize);
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.controller.gameOver)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              widget.controller.gameWon ? '¡Ganaste! 🎉' : '¡Game Over! 💥',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
        Container(
          constraints: BoxConstraints(
            maxWidth: cellSize * widget.controller.gridSize,
            maxHeight: cellSize * widget.controller.gridSize,
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), 
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: widget.controller.gridSize,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
              childAspectRatio: 1.0, // Mantener celdas cuadradas
            ),
            itemCount: widget.controller.gridSize * widget.controller.gridSize,
            itemBuilder: (context, index) {
              int row = index ~/ widget.controller.gridSize;
              int col = index % widget.controller.gridSize;
              final cell = widget.controller.board[row][col];
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    widget.controller.revealCell(row, col);
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: _getCellColor(cell),
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: _getCellContent(cell, cellSize),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  // Calcular el tamaño de celda basado en el tamaño de la pantalla
  double _calculateCellSize(Size screenSize) {
    // Usar el ancho o alto más pequeño para asegurar que quepa en pantalla
    final minDimension = min(screenSize.width, screenSize.height);
    
    // Restar espacio para el botón y mensajes
    final availableSize = minDimension - 150;
    
    // Calcular tamaño de celda 
    return min(availableSize / widget.controller.gridSize, 60);
  }
  
  Color _getCellColor(Cell cell) {
    if (!cell.isRevealed) {
      return Colors.grey; // Celda no revelada
    }
    
    if (cell.isMine) {
      return Colors.red; // Mina
    }
    
    return Colors.green; // Celda segura
  }
  
  Widget _getCellContent(Cell cell, double cellSize) {
    if (!cell.isRevealed) {
      return const SizedBox.shrink(); // Celda oculta
    }
    
    if (cell.isMine) {
      return Icon(
        Icons.warning, 
        color: Colors.white,
        size: cellSize * 0.6, // Icono proporcional al tamaño de la celda
      );
    }
    
    
    
    return const SizedBox.shrink(); // Celda vacía
  }
}