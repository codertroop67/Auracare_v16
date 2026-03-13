
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class MemoryGameDialog extends StatefulWidget {
  final Map<String, dynamic> theme;

  const MemoryGameDialog({super.key, required this.theme});

  @override
  _MemoryGameDialogState createState() => _MemoryGameDialogState();
}

class _MemoryGameDialogState extends State<MemoryGameDialog> {
  // Game state variables
  late List<String> _shuffledCards;
  List<bool> _flipped = [];
  final List<int> _flippedIndices = [];
  int _pairsFound = 0;
  int _moves = 0;
  bool _isSoundOn = true;
  bool _isShowingCards = true;
  String _selectedDifficulty = 'Hard';
  int _totalPairsToFind = 0;

  // Timer variables
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  String _elapsedTime = '00:00';

  // Audio player
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    _startGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playAudio() {
    if (_isSoundOn) {
      _audioPlayer.play(AssetSource('audio/game_audio.ogg'));
    }
  }

  void _stopAudio() {
    _audioPlayer.stop();
  }

  void _toggleSound() {
    setState(() {
      _isSoundOn = !_isSoundOn;
      if (_isSoundOn) {
        _playAudio();
      } else {
        _stopAudio();
      }
    });
  }

  void _startTimer() {
    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_stopwatch.isRunning) {
        setState(() {
          final elapsed = _stopwatch.elapsed;
          final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
          final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
          _elapsedTime = '$minutes:$seconds';
        });
      }
    });
  }

  void _startGame() {
    _stopwatch.reset();
    _elapsedTime = '00:00';
    _playAudio();

    int cardsToTake;
    switch (_selectedDifficulty) {
      case 'Easy':
        cardsToTake = 2; // 2x2 grid
        break;
      case 'Medium':
        cardsToTake = 3; // 3x2 grid
        break;
      case 'Hard':
      default:
        cardsToTake = 8; // 4x4 grid
        break;
    }
    _totalPairsToFind = cardsToTake;

    final cards = widget.theme['cards'] as List<String>;
    final gameCards = cards.take(cardsToTake).toList();
    _shuffledCards = (gameCards + gameCards)..shuffle();

    _flipped = List<bool>.filled(_shuffledCards.length, true);
    _flippedIndices.clear();
    _pairsFound = 0;
    _moves = 0;
    _isShowingCards = true;

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _flipped = List<bool>.filled(_shuffledCards.length, false);
          _isShowingCards = false;
          _stopwatch.start();
          _startTimer();
        });
      }
    });
  }

  void _onCardTapped(int index) {
    if (_isShowingCards || _flipped[index] || _flippedIndices.length == 2) return;

    setState(() {
      _moves++;
      _flipped[index] = true;
      _flippedIndices.add(index);

      if (_flippedIndices.length == 2) {
        _checkForMatch();
      }
    });
  }

  void _checkForMatch() {
    final index1 = _flippedIndices[0];
    final index2 = _flippedIndices[1];

    if (_shuffledCards[index1] == _shuffledCards[index2]) {
      _pairsFound++;
      _flippedIndices.clear();
      if (_pairsFound == _totalPairsToFind) {
        _stopwatch.stop();
        _timer?.cancel();
        _stopAudio();
        _showGameWonDialog();
      }
    } else {
      Timer(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _flipped[index1] = false;
            _flipped[index2] = false;
            _flippedIndices.clear();
          });
        }
      });
    }
  }

  void _resetGame() {
    _stopwatch.stop();
    _timer?.cancel();
    _stopAudio();
    setState(() {
      _startGame();
    });
  }

  void _showGameWonDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Congratulations!'),
        content: Text('You won the game in $_moves moves in $_elapsedTime!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetGame();
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          color: Colors.white,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                const SizedBox(height: 15),
                _buildGameGrid(),
                const SizedBox(height: 15),
                _buildBottomControls(),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: const Color.fromARGB(255, 121, 26, 139),
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () {
                  _stopAudio();
                  Navigator.of(context).pop();
                },
              ),
              IconButton(
                icon: Icon(_isSoundOn ? Icons.volume_up : Icons.volume_off, color: Colors.white, size: 30),
                onPressed: _toggleSound,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['Easy', 'Medium', 'Hard'].map((difficulty) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ElevatedButton(
                    onPressed: () {
                      if (_selectedDifficulty != difficulty) {
                        setState(() {
                          _selectedDifficulty = difficulty;
                          _resetGame();
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedDifficulty == difficulty ? Colors.white : const Color.fromARGB(255, 121, 26, 139),
                      foregroundColor: _selectedDifficulty == difficulty ? const Color.fromARGB(255, 121, 26, 139) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Colors.white, width: 1.5),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: FittedBox(
                      child: Text(difficulty, style: const TextStyle(fontSize: 16)),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoChip('Time', _elapsedTime),
              _buildInfoChip('Moves', '$_moves'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildGameGrid() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxWidth,
            child: _buildDynamicGrid(),
          );
        },
      ),
    );
  }

  Widget _buildDynamicGrid() {
    int crossAxisCount;
    switch (_selectedDifficulty) {
      case 'Easy':
        crossAxisCount = 2;
        break;
      case 'Medium':
        crossAxisCount = 3;
        break;
      case 'Hard':
      default:
        crossAxisCount = 4;
        break;
    }

    return Center(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 8.0,
          crossAxisSpacing: 8.0,
          childAspectRatio: 1.0,
        ),
        itemCount: _shuffledCards.length,
        itemBuilder: (context, index) {
          return _buildCard(index);
        },
      ),
    );
  }

  Widget _buildCard(int index) {
    if (index >= _shuffledCards.length) {
      return Container();
    }

    return GestureDetector(
      onTap: () => _onCardTapped(index),
      child: Container(
        decoration: BoxDecoration(
          color: _flipped[index] ? Colors.white : const Color(0xFFF9A825),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
          border: _flipped[index] ? Border.all(color: Colors.grey.shade300, width: 2) : null,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: Text(
                _flipped[index] ? _shuffledCards[index] : '❓',
                style: TextStyle(
                  fontSize: constraints.maxWidth * 0.5,
                  color: _flipped[index] ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _resetGame,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.white, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                _stopAudio();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.exit_to_app),
              label: const Text('Exit'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[800],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.white, width: 2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
