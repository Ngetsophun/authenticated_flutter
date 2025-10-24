import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FingerAndFaceAuthScreen extends StatefulWidget {
  const FingerAndFaceAuthScreen({super.key});

  @override
  State<FingerAndFaceAuthScreen> createState() => _FingerAndFaceAuthScreenState();
}

class _FingerAndFaceAuthScreenState extends State<FingerAndFaceAuthScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  String _status = "Not Authenticated";
  String? _savedUserId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  // Load the saved user ID from SharedPreferences
  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedUserId = prefs.getString('userId');
    });
  }

  // Save the user ID to SharedPreferences
  Future<void> _saveUserId(String userId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', userId);
  }

  Future<void> _authenticate() async {
    bool canCheck = await auth.canCheckBiometrics;
    bool isDeviceSupported = await auth.isDeviceSupported();

    if (!canCheck || !isDeviceSupported) {
      setState(() {
        _status = "Biometric not available";
      });
      return;
    }

    // Check which biometrics are available on the device
    List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();

    if (availableBiometrics.isEmpty) {
      setState(() {
        _status = "No biometrics available on this device";
      });
      return;
    }

    try {
      // Request authentication with available biometrics (Face ID or Fingerprint)
      bool authenticated = await auth.authenticate(
        localizedReason: 'Scan your face or fingerprint to login',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        // For demonstration, you could generate a unique userId for each user
        String userId = 'user123';  // This should be a unique ID from your user data

        // If no user is saved, save the user ID
        if (_savedUserId == null) {
          await _saveUserId(userId);
          setState(() {
            _status = "Authenticated ✅";
          });
        } else {
          // If the user is different from the saved ID, fail authentication
          if (_savedUserId != userId) {
            setState(() {
              _status = "Authentication Failed: User mismatch ❌";
            });
          } else {
            setState(() {
              _status = "Authenticated ✅";
            });
          }
        }
      } else {
        setState(() {
          _status = "Failed ❌";
        });
      }
    } catch (e) {
      setState(() {
        _status = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  AppBar(title: Text("Face ID or Fingerprint Login")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_status, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _authenticate,
              icon: const Icon(Icons.fingerprint),
              label: const Text("Authenticate"),
            ),
          ],
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:local_auth/local_auth.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class BiometricAuthScreen extends StatefulWidget {
//   @override
//   State<BiometricAuthScreen> createState() => _BiometricAuthScreenState();
// }
//
// class _BiometricAuthScreenState extends State<BiometricAuthScreen> {
//   final LocalAuthentication auth = LocalAuthentication();
//   String _status = "Not Authenticated";
//   String? _savedUserId;
//   String _pin = ''; // To store the PIN input
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserId();
//   }
//
//   // Load the saved user ID from SharedPreferences
//   Future<void> _loadUserId() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _savedUserId = prefs.getString('userId');
//     });
//   }
//
//   // Save the user ID to SharedPreferences
//   Future<void> _saveUserId(String userId) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.setString('userId', userId);
//   }
//
//   // Authenticate using biometrics (Face ID or Fingerprint)
//   Future<void> _authenticateBiometrics() async {
//     bool canCheck = await auth.canCheckBiometrics;
//     bool isDeviceSupported = await auth.isDeviceSupported();
//
//     if (!canCheck || !isDeviceSupported) {
//       setState(() {
//         _status = "Biometric not available";
//       });
//       return;
//     }
//
//     try {
//       bool authenticated = await auth.authenticate(
//         localizedReason: 'Scan your face or fingerprint to login',
//         options: const AuthenticationOptions(
//           biometricOnly: true,
//           stickyAuth: true,
//         ),
//       );
//
//       if (authenticated) {
//         String userId = 'user123';  // Example user ID
//         if (_savedUserId == null) {
//           await _saveUserId(userId);
//           setState(() {
//             _status = "Authenticated ✅";
//           });
//         } else {
//           if (_savedUserId != userId) {
//             setState(() {
//               _status = "Authentication Failed: User mismatch ❌";
//             });
//           } else {
//             setState(() {
//               _status = "Authenticated ✅";
//             });
//           }
//         }
//       } else {
//         setState(() {
//           _status = "Failed ❌";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _status = "Error: $e";
//       });
//     }
//   }
//
//   // Authenticate using PIN code
//   Future<void> _authenticatePIN() async {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text("Enter PIN"),
//           content: TextField(
//             onChanged: (value) {
//               setState(() {
//                 _pin = value;
//               });
//             },
//             keyboardType: TextInputType.number,
//             decoration: const InputDecoration(
//               labelText: 'PIN Code',
//               hintText: 'Enter your 4-digit PIN',
//             ),
//             obscureText: true, // You can make it visible for debugging
//           ),
//           actions: <Widget>[
//             TextButton(
//               onPressed: () {
//                 // Check if PIN matches the saved one
//                 if (_pin == '1234') {  // Replace with your saved PIN
//                   setState(() {
//                     _status = "PIN Authenticated ✅";
//                   });
//                   Navigator.of(context).pop();
//                 } else {
//                   setState(() {
//                     _status = "Invalid PIN ❌";
//                   });
//                   Navigator.of(context).pop();
//                 }
//               },
//               child: const Text('Submit'),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('Cancel'),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   // Authenticate using both biometrics and PIN
//   Future<void> _authenticate() async {
//     // First, try biometric authentication
//     bool canUseBiometrics = await auth.canCheckBiometrics;
//     if (canUseBiometrics) {
//       await _authenticateBiometrics();
//     } else {
//       // If biometrics are not available or not supported, fallback to PIN
//       await _authenticatePIN();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar:  AppBar(title: Text("Login with Biometric or PIN")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(_status, style: const TextStyle(fontSize: 20)),
//             const SizedBox(height: 20),
//             ElevatedButton.icon(
//               onPressed: _authenticate,
//               icon: const Icon(Icons.fingerprint),
//               label: const Text("Authenticate"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
