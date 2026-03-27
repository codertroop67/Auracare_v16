import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/text.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:myapp/screens/memory_game/widgets/level_complete_dialog.dart';
import 'package:myapp/screens/memory_game/memory_game_theme_screen.dart';

class MemoryGameDialog extends StatefulWidget {
  final Map<String, dynamic> theme;
  final bool showTutorialOnLoad;

  const MemoryGameDialog({
    super.key,
    required this.theme,
    this.showTutorialOnLoad = false,
  });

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
  bool _isPaused = false; // New state for pause

  // Timer variables
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  String _elapsedTime = '00:00';

  // Audio player
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Showcase keys
  final GlobalKey _difficultyKey = GlobalKey();
  final GlobalKey _timeKey = GlobalKey();
  final GlobalKey _movesKey = GlobalKey();
  final GlobalKey _gridKey = GlobalKey();
  final GlobalKey _resetKey = GlobalKey();
  final GlobalKey _exitKey = GlobalKey();
  final GlobalKey _pauseKey = GlobalKey(); // New key for pause button

  @override
  void initState() {
    super.initState();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    _startGame();

    if (widget.showTutorialOnLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ShowCaseWidget.of(context).startShowCase([
          _difficultyKey,
          _timeKey,
          _movesKey,
          _pauseKey, // Add pause key to showcase list
          _gridKey,
          _resetKey,
          _exitKey,
        ]);
      });
    }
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
        _audioPlayer.pause();
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _stopwatch.stop();
        if (_isSoundOn) {
          _audioPlayer.pause();
        }
      } else {
        // When resuming, if two cards were flipped for a mismatch check, flip them back.
        if (_flippedIndices.length == 2) {
          _flipped[_flippedIndices[0]] = false;
          _flipped[_flippedIndices[1]] = false;
          _flippedIndices.clear();
        }
        _stopwatch.start();
        if (_isSoundOn) {
          _audioPlayer.resume();
        }
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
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
    _isPaused = false;
    _playAudio();

    int cardsToTake;
    switch (_selectedDifficulty) {
      case 'Easy':
      case 'Mudah':
        cardsToTake = 2;
        break;
      case 'Medium':
      case 'Sederhana':
        cardsToTake = 3;
        break;
      case 'Hard':
      case 'Susah':
      default:
        cardsToTake = 8;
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
    if (_isPaused ||
        _isShowingCards ||
        _flipped[index] ||
        _flippedIndices.length == 2)
      return;

    setState(() {
      _flipped[index] = true;
      _flippedIndices.add(index);

      if (_flippedIndices.length == 2) {
        _moves++;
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
        if (mounted && !_isPaused) {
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
      builder: (context) => LevelCompleteDialog(
        moves: _moves,
        time: _elapsedTime,
        onReplay: () {
          Navigator.of(context).pop();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const MemoryGameThemeScreen(),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appTexts = AppTexts.of(context);

    return ShowCaseWidget(
      builder: Builder(builder: (context) {
        return ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return Dialog(
              insetPadding:
                  EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 12.0.h),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(context, appTexts),
                        SizedBox(height: 15.h),
                        _buildGameGrid(appTexts),
                        SizedBox(height: 15.h),
                        _buildBottomControls(appTexts),
                        SizedBox(height: 15.h),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildHeader(BuildContext context, AppTexts appTexts) {
    return Container(
      color: const Color.fromARGB(255, 121, 26, 139),
      padding: EdgeInsets.fromLTRB(15.w, 15.h, 15.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Showcase(
                key: _exitKey,
                description: appTexts.gameExitDescription,
                child: IconButton(
                  icon: Icon(Icons.close, color: Colors.white, size: 30.sp),
                  onPressed: () {
                    _stopAudio();
                    Navigator.of(context).pop();
                  },
                ),
              ),
              Row(
                children: [
                  Showcase(
                    key: _pauseKey,
                    description: appTexts.gamePauseDescription,
                    child: IconButton(
                      icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause,
                          color: Colors.white, size: 30.sp),
                      onPressed: _togglePause,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                        _isSoundOn ? Icons.volume_up : Icons.volume_off,
                        color: Colors.white,
                        size: 30.sp),
                    onPressed: _toggleSound,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Showcase(
            key: _difficultyKey,
            description: appTexts.gameDifficultyDescription,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                appTexts.easy,
                appTexts.medium,
                appTexts.hard
              ].map((difficulty) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0.w),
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
                        backgroundColor: _selectedDifficulty == difficulty
                            ? Colors.white
                            : const Color.fromARGB(255, 121, 26, 139),
                        foregroundColor: _selectedDifficulty == difficulty
                            ? const Color.fromARGB(255, 121, 26, 139)
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                          side:
                              BorderSide(color: Colors.white, width: 1.5.w),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                      ),
                      child: FittedBox(
                        child: Text(difficulty,
                            style: TextStyle(fontSize: 16.sp)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 25.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Showcase(
                key: _timeKey,
                description: appTexts.gameTimeDescription,
                child: _buildInfoChip(appTexts.time, _elapsedTime),
              ),
              Showcase(
                key: _movesKey,
                description: appTexts.gameMovesDescription,
                child: _buildInfoChip(appTexts.moves, '$_moves'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(color: Colors.white, fontSize: 16.sp)),
        SizedBox(height: 4.h),
        Text(value,
            style: TextStyle(
                color: Colors.white,
                fontSize: 22.sp,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildGameGrid(AppTexts appTexts) {
    return Showcase(
      key: _gridKey,
      description: appTexts.gameGridDescription,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxWidth,
                  child: _buildDynamicGrid(),
                ),
                if (_isPaused)
                  Container(
                    width: constraints.maxWidth,
                    height: constraints.maxWidth,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                    ),
                    child: Icon(
                      Icons.pause_circle_filled,
                      color: Colors.white.withOpacity(0.8),
                      size: constraints.maxWidth * 0.3,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDynamicGrid() {
    int crossAxisCount;
    switch (_selectedDifficulty) {
      case 'Easy':
      case 'Mudah':
        crossAxisCount = 2;
        break;
      case 'Medium':
      case 'Sederhana':
        crossAxisCount = 3;
        break;
      case 'Hard':
      case 'Susah':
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
          mainAxisSpacing: 8.0.h,
          crossAxisSpacing: 8.0.w,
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
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6.r,
              offset: const Offset(0, 4),
            ),
          ],
          border: _flipped[index]
              ? Border.all(color: Colors.grey.shade300, width: 2.w)
              : null,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: Text(
                _flipped[index] ? _shuffledCards[index] : ' ',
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

  Widget _buildBottomControls(AppTexts appTexts) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
      child: Row(
        children: [
          Expanded(
            child: Showcase(
              key: _resetKey,
              description: appTexts.gameResetDescription,
              child: ElevatedButton.icon(
                onPressed: _resetGame,
                icon: const Icon(Icons.refresh),
                label: Text(appTexts.reset),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  textStyle:
                      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                    side: BorderSide(color: Colors.white, width: 2.w),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                _stopAudio();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.exit_to_app),
              label: Text(appTexts.exit),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[800],
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                textStyle:
                    TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                  side: BorderSide(color: Colors.white, width: 2.w),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
