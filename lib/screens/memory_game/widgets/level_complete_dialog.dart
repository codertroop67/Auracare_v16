import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/text.dart';

class LevelCompleteDialog extends StatelessWidget {
  final int moves;
  final String time;
  final VoidCallback onReplay;

  const LevelCompleteDialog({
    super.key,
    required this.moves,
    required this.time,
    required this.onReplay,
  });

  @override
  Widget build(BuildContext context) {
    final appTexts = AppTexts.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: _buildDialogContent(context, appTexts),
    );
  }

  Widget _buildDialogContent(BuildContext context, AppTexts appTexts) {
    return Stack(
      alignment: Alignment.topCenter,
      children: <Widget>[
        Container(
          margin: EdgeInsets.only(top: 50.h), // Space for the trophy icon
          padding: EdgeInsets.fromLTRB(20.w, 70.h, 20.w, 20.h), // Padding for content
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(50),
                blurRadius: 10.r,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                appTexts.congratulations,
                style: TextStyle(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 74, 20, 140),
                ),
              ),
              SizedBox(height: 15.h),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                  children: [
                    TextSpan(text: '${appTexts.youWonIn} '),
                    TextSpan(
                      text: '$moves',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple),
                    ),
                    TextSpan(text: ' ${appTexts.movesAnd} '),
                    TextSpan(
                      text: time,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              SizedBox(height: 25.h),
              ElevatedButton.icon(
                onPressed: onReplay,
                icon: const Icon(Icons.replay),
                label: Text(appTexts.playAgain),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 15.h),
                  textStyle: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Trophy Icon
        CircleAvatar(
          radius: 50.r,
          backgroundColor: Colors.white,
          child: Icon(
            Icons.emoji_events,
            size: 60.sp,
            color: Colors.amber,
          ),
        ),
      ],
    );
  }
}
