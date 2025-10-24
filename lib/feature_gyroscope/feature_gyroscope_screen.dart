// import 'package:flutter/material.dart';
// import 'package:sensors_plus/sensors_plus.dart';
//
// import '../finger_print_and_face_auth/finger_and_face_auth_screen.dart';
//
// class HomeScreen extends StatefulWidget {
//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   bool isAuthScreenShown = false; // Flag to track if the auth screen is already shown
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Home Screen')),
//       body: Center(
//         child: Text('Rotate your phone to navigate!', style: TextStyle(fontSize: 18)),
//       ),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _listenToGyroscope();
//   }
//
//   // Listen to gyroscope events and navigate on certain conditions
//   void _listenToGyroscope() {
//     gyroscopeEvents.listen((GyroscopeEvent event) {
//       if (event.y > 7.0 && !isAuthScreenShown) { // Check if the screen is already shown
//         isAuthScreenShown = true; // Set flag to true when navigating to the auth screen
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => FingerAndFaceAuthScreen()),
//         ).then((_) {
//           setState(() {
//             isAuthScreenShown = false; // Reset flag when returning to the home screen
//           });
//         });
//
//       }
//     });
//   }
// }


import 'package:flutter/material.dart';
import '../finger_print_and_face_auth/finger_and_face_auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Offset _dragOffset = Offset.zero;
  final double _threshold = 120.0;
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home Screen")),
      body: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _dragOffset += details.delta; // smooth dragging
          });
        },
        onPanEnd: (_) {
          if (_isNavigating) return;

          final dx = _dragOffset.dx;
          final dy = _dragOffset.dy;

          if (dx > _threshold) {
            // 👉 Swipe Right → Screen 1
            _navigateTo(context, const Screen1(), const Offset(-1, 0));
          } else if (dx < -_threshold) {
            // 👈 Swipe Left → Screen 2
            _navigateTo(context, const Screen2(), const Offset(1, 0));
          } else if (dy < -_threshold) {
            // 👆 Swipe Up → Screen 3
            _navigateTo(context, const Screen3(), const Offset(0, 1));
          } else {
            // Not enough swipe — snap back
            setState(() => _dragOffset = Offset.zero);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(_dragOffset.dx, _dragOffset.dy, 0),
          curve: Curves.easeOut,
          child: const Center(
            child: Text(
              'Swipe ➡️ for Screen 1\nSwipe ⬅️ for Screen 2\nSwipe ⬆️ for Screen 3',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen, Offset beginOffset) {
    setState(() {
      _isNavigating = true;
    });

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, animation, __, child) {
          final tween = Tween(begin: beginOffset, end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(position: animation.drive(tween), child: child);
        },
      ),
    ).then((_) {
      setState(() {
        _isNavigating = false;
        _dragOffset = Offset.zero; // reset after return
      });
    });
  }
}

// Example destination screens
class Screen1 extends StatelessWidget {
  const Screen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(title: const Text('Screen 1')),
      body: const Center(
        child: Text('You swiped RIGHT!', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}

class Screen2 extends StatelessWidget {
  const Screen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[100],
      appBar: AppBar(title: const Text('Screen 2')),
      body: const Center(
        child: Text('You swiped LEFT!', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}

class Screen3 extends StatelessWidget {
  const Screen3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[100],
      appBar: AppBar(title: const Text('Screen 3')),
      body: const Center(
        child: Text('You swiped UP!', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}
