// Constantes para colores y configuración del juego
import 'package:flutter/material.dart';

class GameConstants {
  // Colores
  static const Color hiddenCellColor = Colors.grey;
  static const Color safeCellColor = Colors.green;
  static const Color mineCellColor = Colors.red;
  static const Color textColor = Colors.white;
  
  // Configuración del juego
  static const int gridSize = 6;
  static const int totalMines = 6;
  
  // Tamaños
  static const double cellFontSize = 18;
  static const double gameMessageFontSize = 24;
  
  // Mensajes
  static const String winMessage = '¡Ganaste! 🎉';
  static const String loseMessage = '¡Game Over! 💥';
  static const String restartButtonText = 'Reiniciar Juego';
}