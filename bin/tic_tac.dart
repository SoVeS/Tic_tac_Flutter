import 'dart:io';
import 'dart:math';

void main() {
  print('🎮 Добро пожаловать в игру Крестики-Нолики!');
  
  bool playAgain = true;
  
  while (playAgain) {
    // Выбор режима игры
    GameMode mode = selectGameMode();
    
    // Запуск игры
    playGame(mode);
    
    // Спросить, хочет ли пользователь играть снова
    playAgain = askToPlayAgain();
  }
  
  print('👋 Спасибо за игру! До свидания!');
}

/// Перечисление режимов игры
enum GameMode {
  vsFriend('Игра против друга'),
  vsEasyRobot('Игра против легкого робота'),
  vsHardRobot('Игра против сложного робота');

  final String description;
  const GameMode(this.description);
}

/// Выбор режима игры
GameMode selectGameMode() {
  print('\n🎯 Выберите режим игры:');
  print('1. ${GameMode.vsFriend.description}');
  print('2. ${GameMode.vsEasyRobot.description}');
  print('3. ${GameMode.vsHardRobot.description}');
  
  while (true) {
    print('\nВведите номер режима (1-3):');
    
    try {
      String input = stdin.readLineSync()?.trim() ?? '';
      int? choice = int.tryParse(input);
      
      if (choice == null) {
        print('❌ Ошибка: пожалуйста, введите число.');
        continue;
      }
      
      switch (choice) {
        case 1:
          print('✅ Выбран режим: ${GameMode.vsFriend.description}');
          return GameMode.vsFriend;
        case 2:
          print('✅ Выбран режим: ${GameMode.vsEasyRobot.description}');
          return GameMode.vsEasyRobot;
        case 3:
          print('✅ Выбран режим: ${GameMode.vsHardRobot.description}');
          return GameMode.vsHardRobot;
        default:
          print('❌ Ошибка: выберите номер от 1 до 3');
      }
    } catch (e) {
      print('❌ Произошла ошибка: $e');
    }
  }
}

/// Основная функция игры
void playGame(GameMode mode) {
  // Получение размера поля от пользователя
  int size = getBoardSize();
  
  // Инициализация игрового поля
  List<List<String>> board = initializeBoard(size);
  
  // Случайный выбор первого игрока
  String currentPlayer = Random().nextBool() ? 'X' : 'O';
  print('\n🎲 Первым ходит: ${getPlayerName(currentPlayer, mode)}');
  
  bool gameOver = false;
  String winner = '';
  int moveCount = 0;
  final totalMoves = size * size;
  
  // Основной игровой цикл
  while (!gameOver) {
    // Отображение текущего состояния поля
    printBoard(board);
    
    // Ход текущего игрока
    if (isRobotTurn(currentPlayer, mode)) {
      // Ход робота
      makeRobotMove(board, currentPlayer, mode, size);
      print('🤖 Робот сделал ход!');
    } else {
      // Ход человека
      makeHumanMove(board, currentPlayer, size);
    }
    
    moveCount++;
    
    // Проверка на победу
    if (checkWin(board, currentPlayer)) {
      gameOver = true;
      winner = currentPlayer;
      printBoard(board);
      print('🎉 Поздравляем! ${getPlayerName(winner, mode)} победил!');
    } 
    // Проверка на ничью
    else if (moveCount == totalMoves) {
      gameOver = true;
      printBoard(board);
      print('🤝 Ничья! Игра завершена.');
    } 
    // Смена игрока
    else {
      currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
      print('\n📢 Теперь ходит: ${getPlayerName(currentPlayer, mode)}');
    }
  }
}

/// Получение имени игрока для отображения
String getPlayerName(String player, GameMode mode) {
  if (mode == GameMode.vsFriend) {
    return 'Игрок $player';
  } else {
    return player == 'X' ? 'Игрок X (Вы)' : 'Робот O';
  }
}

/// Проверка, является ли текущий ход ходом робота
bool isRobotTurn(String player, GameMode mode) {
  return (mode != GameMode.vsFriend) && player == 'O';
}

/// Ход робота
void makeRobotMove(List<List<String>> board, String player, GameMode mode, int size) {
  // Небольшая задержка для реалистичности
  sleep(const Duration(milliseconds: 1000));
  
  List<int> move;
  
  switch (mode) {
    case GameMode.vsEasyRobot:
      move = _makeEasyRobotMove(board, size);
      break;
    case GameMode.vsHardRobot:
      move = _makeHardRobotMove(board, player, size);
      break;
    case GameMode.vsFriend:
      // Не должно происходить в этом режиме
      move = [0, 0];
      break;
  }
  
  board[move[0]][move[1]] = player;
}

/// Легкий робот (случайные ходы)
List<int> _makeEasyRobotMove(List<List<String>> board, int size) {
  final random = Random();
  List<List<int>> emptyCells = [];
  
  // Собираем все свободные клетки
  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        emptyCells.add([i, j]);
      }
    }
  }
  
  // Выбираем случайную свободную клетку
  return emptyCells[random.nextInt(emptyCells.length)];
}

/// Сложный робот (с элементами ИИ)
List<int> _makeHardRobotMove(List<List<String>> board, String robotPlayer, int size) {
  final humanPlayer = robotPlayer == 'X' ? 'O' : 'X';
  final random = Random();
  
  // 1. Попытаться выиграть (если есть выигрышный ход)
  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        board[i][j] = robotPlayer;
        if (checkWin(board, robotPlayer)) {
          board[i][j] = ' '; // Откатываем временный ход
          return [i, j];
        }
        board[i][j] = ' '; // Откатываем временный ход
      }
    }
  }
  
  // 2. Попытаться блокировать выигрыш противника
  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        board[i][j] = humanPlayer;
        if (checkWin(board, humanPlayer)) {
          board[i][j] = ' '; // Откатываем временный ход
          return [i, j];
        }
        board[i][j] = ' '; // Откатываем временный ход
      }
    }
  }
  
  // 3. Попытаться занять центр (если доступен)
  if (size % 2 == 1) { // Только для нечетных размеров
    int center = size ~/ 2;
    if (board[center][center] == ' ') {
      return [center, center];
    }
  }
  
  // 4. Попытаться занять углы
  List<List<int>> corners = [
    [0, 0], [0, size - 1],
    [size - 1, 0], [size - 1, size - 1]
  ];
  
  List<List<int>> emptyCorners = [];
  for (var corner in corners) {
    if (board[corner[0]][corner[1]] == ' ') {
      emptyCorners.add(corner);
    }
  }
  
  if (emptyCorners.isNotEmpty) {
    return emptyCorners[random.nextInt(emptyCorners.length)];
  }
  
  // 5. Случайный ход (как легкий робот)
  return _makeEasyRobotMove(board, size);
}

/// Ход человека
void makeHumanMove(List<List<String>> board, String player, int size) {
  bool validMove = false;
  int row = -1;
  int col = -1;
  
  while (!validMove) {
    print('\n🎯 ${getPlayerName(player, GameMode.vsFriend)}, введите ваш ход (строка и столбец через пробел):');
    
    try {
      String input = stdin.readLineSync()?.trim() ?? '';
      List<String> coordinates = input.split(' ');
      
      if (coordinates.length != 2) {
        print('❌ Ошибка: введите два числа через пробел (например: 1 2)');
        continue;
      }
      
      row = int.tryParse(coordinates[0]) ?? -1;
      col = int.tryParse(coordinates[1]) ?? -1;
      
      // Проверка корректности ввода
      if (row == -1 || col == -1) {
        print('❌ Ошибка: введите числовые значения');
        continue;
      }
      
      // Преобразование в индексы (пользователь вводит с 1, а не с 0)
      row--;
      col--;
      
      // Проверка границ
      if (row < 0 || row >= size || col < 0 || col >= size) {
        print('❌ Ошибка: координаты должны быть от 1 до $size');
        continue;
      }
      
      // Проверка, что клетка свободна
      if (board[row][col] != ' ') {
        print('❌ Ошибка: эта клетка уже занята!');
        continue;
      }
      
      // Ход valid
      board[row][col] = player;
      validMove = true;
      
    } catch (e) {
      print('❌ Произошла ошибка: $e');
      print('Пожалуйста, попробуйте снова.');
    }
  }
}

/// Запрос размера игрового поля у пользователя
int getBoardSize() {
  int? size;
  bool validInput = false;
  
  while (!validInput) {
    print('\n📏 Введите размер игрового поля (от 3 до 10):');
    
    try {
      String input = stdin.readLineSync()?.trim() ?? '';
      size = int.tryParse(input);
      
      if (size == null) {
        print('❌ Ошибка: пожалуйста, введите число.');
      } else if (size < 3 || size > 10) {
        print('❌ Ошибка: размер должен быть от 3 до 10.');
        size = null;
      } else {
        validInput = true;
        print('✅ Размер поля установлен: ${size}x$size');
      }
    } catch (e) {
      print('❌ Произошла ошибка: $e');
    }
  }
  
  return size!;
}

/// Инициализация пустого игрового поля
List<List<String>> initializeBoard(int size) {
  return List.generate(
    size, 
    (_) => List.filled(size, ' ')
  );
}

/// Отображение игрового поля в консоли
void printBoard(List<List<String>> board) {
  final size = board.length;
  
  print('\n' + '═' * (size * 4 - 1));
  
  // Отображение номеров столбцов
  String header = '   ';
  for (int j = 0; j < size; j++) {
    header += ' ${j + 1}  ';
  }
  print(header);
  
  for (int i = 0; i < size; i++) {
    String row = '${i + 1} │';
    for (int j = 0; j < size; j++) {
      row += ' ${board[i][j]} ';
      if (j < size - 1) {
        row += '│';
      }
    }
    row += '│';
    print(row);
    
    if (i < size - 1) {
      String separator = '  ├';
      for (int j = 0; j < size; j++) {
        separator += '───';
        if (j < size - 1) {
          separator += '┼';
        }
      }
      separator += '┤';
      print(separator);
    }
  }
  
  String footer = '  └';
  for (int j = 0; j < size; j++) {
    footer += '───';
    if (j < size - 1) {
      footer += '┴';
    }
  }
  footer += '┘';
  print(footer);
}

/// Проверка победы
bool checkWin(List<List<String>> board, String player) {
  final size = board.length;
  
  // Проверка строк
  for (int i = 0; i < size; i++) {
    if (board[i].every((cell) => cell == player)) {
      return true;
    }
  }
  
  // Проверка столбцов
  for (int j = 0; j < size; j++) {
    bool win = true;
    for (int i = 0; i < size; i++) {
      if (board[i][j] != player) {
        win = false;
        break;
      }
    }
    if (win) return true;
  }
  
  // Проверка главной диагонали
  bool mainDiagonalWin = true;
  for (int i = 0; i < size; i++) {
    if (board[i][i] != player) {
      mainDiagonalWin = false;
      break;
    }
  }
  if (mainDiagonalWin) return true;
  
  // Проверка побочной диагонали
  bool antiDiagonalWin = true;
  for (int i = 0; i < size; i++) {
    if (board[i][size - 1 - i] != player) {
      antiDiagonalWin = false;
      break;
    }
  }
  if (antiDiagonalWin) return true;
  
  return false;
}

/// Запрос на повторную игру
bool askToPlayAgain() {
  while (true) {
    print('\n🔄 Хотите сыграть еще раз? (да/нет):');
    
    try {
      String input = stdin.readLineSync()?.trim().toLowerCase() ?? '';
      
      if (input == 'да' || input == 'д' || input == 'yes' || input == 'y') {
        return true;
      } else if (input == 'нет' || input == 'н' || input == 'no' || input == 'n') {
        return false;
      } else {
        print('❌ Пожалуйста, введите "да" или "нет"');
      }
    } catch (e) {
      print('❌ Произошла ошибка: $e');
    }
  }
}