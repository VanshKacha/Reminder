import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _startAlarm();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  void _startAlarm() async {
    await _audioPlayer.setSource(AssetSource('sounds/alarm.mp3'));
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.setVolume(1.0);
    await _audioPlayer.resume();

    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [500, 1000], repeat: 0);
    }
  }

  void _stopAlarm() {
    _audioPlayer.stop();
    Vibration.cancel();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _stopAlarm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red[800],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.alarm, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              'Alarm Ringing!',
              style: TextStyle(color: Colors.white, fontSize: 28),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _stopAlarm,
              icon: const Icon(Icons.stop),
              label: const Text("Stop Alarm"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class AlarmScreen extends StatefulWidget {
//   const AlarmScreen({super.key});
//
//   @override
//   State<AlarmScreen> createState() => _AlarmScreenState();
// }
//
// class _AlarmScreenState extends State<AlarmScreen> {
//   @override
//   void initState() {
//     super.initState();
//     // Make screen immersive (hides status/navigation bar)
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
//     // TODO: Start sound or vibration here
//   }
//
//   void stopAlarm() {
//     // TODO: Stop alarm sound or vibration here
//     Navigator.pop(context);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.red[800],
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.alarm, size: 100, color: Colors.white),
//             const SizedBox(height: 20),
//             const Text(
//               'Alarm Ringing!',
//               style: TextStyle(color: Colors.white, fontSize: 28),
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton.icon(
//               onPressed: stopAlarm,
//               icon: const Icon(Icons.stop),
//               label: const Text("Stop Alarm"),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.white,
//                 foregroundColor: Colors.red,
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 20,
//                   horizontal: 40,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// // class AlarmScreen extends StatefulWidget {
// //   final String title;
// //   final String? description;
// //
// //   const AlarmScreen({super.key, required this.title, this.description});
// //
// //   @override
// //   State<AlarmScreen> createState() => _AlarmScreenState();
// // }
// //
// // class _AlarmScreenState extends State<AlarmScreen> {
// //   late AudioPlayer _audioPlayer;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
// //     _startAlarm();
// //   }
// //
// //   void _startAlarm() async {
// //     _audioPlayer = AudioPlayer();
// //     await _audioPlayer.setSource(AssetSource('sounds/alarm.mp3'));
// //     await _audioPlayer.setVolume(100.0); // Set volume to maximum
// //     await _audioPlayer.setReleaseMode(ReleaseMode.loop);
// //     await _audioPlayer.resume();
// //
// //     if (await Vibration.hasVibrator() ?? false) {
// //       Vibration.vibrate(pattern: [500, 1000, 500, 1000], repeat: 0);
// //     }
// //   }
// //
// //   void _stopAlarm() {
// //     _audioPlayer.stop();
// //     Vibration.cancel();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _stopAlarm();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.blue[900],
// //       body: Center(
// //         child: Padding(
// //           padding: const EdgeInsets.all(24),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               Icon(Icons.alarm, color: Colors.white, size: 100),
// //               SizedBox(height: 20),
// //               Text(widget.title, style: TextStyle(color: Colors.white, fontSize: 28)),
// //               if (widget.description?.isNotEmpty ?? false)
// //                 Padding(
// //                   padding: const EdgeInsets.symmetric(vertical: 12),
// //                   child: Text(widget.description!, style: TextStyle(color: Colors.white70)),
// //                 ),
// //               SizedBox(height: 40),
// //               ElevatedButton.icon(
// //                 icon: Icon(Icons.stop),
// //                 label: Text("Dismiss"),
// //                 onPressed: () {
// //                   _stopAlarm();
// //                   Navigator.pop(context);
// //                 },
// //               )
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// // // class AlarmScreen extends StatefulWidget {
// // //   final String title;
// // //   final String? description;
// // //
// // //   const AlarmScreen({super.key,  required this.title, this.description});
// // //
// // //   @override
// // //   State<AlarmScreen> createState() => _AlarmScreenState();
// // // }
// // //
// // // class _AlarmScreenState extends State<AlarmScreen> {
// // //   late AudioPlayer _audioPlayer;
// // //
// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _startAlarm();
// // //   }
// // //
// // //   void _startAlarm() async {
// // //     _audioPlayer = AudioPlayer();
// // //
// // //     // ✅ Play from assets
// // //     await _audioPlayer.setSource(AssetSource('sounds/alarm.mp3'));
// // //     await _audioPlayer.setReleaseMode(ReleaseMode.loop);
// // //     await _audioPlayer.resume(); // Start playing
// // //   }
// // //
// // //   void _stopAlarm() {
// // //     _audioPlayer.stop();
// // //   }
// // //
// // //   @override
// // //   void dispose() {
// // //     _stopAlarm();
// // //     super.dispose();
// // //   }
// // //   // Timer? vibrationTimer;
// // //   // AudioPlayer? _audioPlayer;
// // //   //
// // //   // @override
// // //   // void initState() {
// // //   //   super.initState();
// // //   //   _startVibration();
// // //   //   _playAlarmSound();
// // //   // }
// // //   //
// // //   // void _startVibration() {
// // //   //   vibrationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
// // //   //     Vibration.vibrate(duration: 500);
// // //   //   });
// // //   // }
// // //   //
// // //   // void _playAlarmSound() async {
// // //   //   _audioPlayer = AudioPlayer();
// // //   //   await _audioPlayer!.play(AssetSource('assets/sounds/alarm.mp3'), volume: 100);
// // //   //   _audioPlayer!.setReleaseMode(ReleaseMode.loop);
// // //   // }
// // //   //
// // //   // void _stopAlarm() {
// // //   //   vibrationTimer?.cancel();
// // //   //   Vibration.cancel();
// // //   //   _audioPlayer?.stop();
// // //   // }
// // //   //
// // //   // @override
// // //   // void dispose() {
// // //   //   _stopAlarm();
// // //   //   super.dispose();
// // //   // }
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       backgroundColor: Colors.blue[900],
// // //       body: Center(
// // //         child: Padding(
// // //           padding: const EdgeInsets.all(24.0),
// // //           child: Column(
// // //             mainAxisAlignment: MainAxisAlignment.center,
// // //             children: [
// // //               Icon(Icons.alarm, size: 100, color: Colors.white),
// // //               SizedBox(height: 20),
// // //               Text(widget.title, style: TextStyle(fontSize: 28, color: Colors.white)),
// // //               if (widget.description != null && widget.description!.isNotEmpty)
// // //                 Padding(
// // //                   padding: const EdgeInsets.symmetric(vertical: 12.0),
// // //                   child: Text(widget.description!,
// // //                       style: TextStyle(fontSize: 18, color: Colors.white70),
// // //                       textAlign: TextAlign.center),
// // //                 ),
// // //               SizedBox(height: 40),
// // //               ElevatedButton.icon(
// // //                 style: ElevatedButton.styleFrom(
// // //                   backgroundColor: Colors.white,
// // //                   foregroundColor: Colors.blue[900],
// // //                 ),
// // //                 onPressed: () {
// // //                   _stopAlarm();
// // //                   Navigator.pop(context);
// // //                 },
// // //                 icon: Icon(Icons.stop),
// // //                 label: Text("Dismiss"),
// // //               )
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
