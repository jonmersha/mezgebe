import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinLockScreen extends StatefulWidget {
  final bool isSetup;
  const PinLockScreen({super.key, required this.isSetup});

  @override
  _PinLockScreenState createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _enteredPin = "";
  final int _pinLength = 4;

  void _onKeyPress(String value) {
    if (_enteredPin.length < _pinLength) {
      setState(() {
        _enteredPin += value;
      });

      if (_enteredPin.length == _pinLength) {
        _verifyPin(_enteredPin);
      }
    }
  }

  void _onDelete() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      });
    }
  }

  Future<void> _verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();

    if (widget.isSetup) {
      // አዲስ ፒን መመዝገብ
      await prefs.setString('user_pin', pin);
      _navigateToHome();
    } else {
      // የተቀመጠውን ፒን ማረጋገጥ
      final storedPin = prefs.getString('user_pin');
      if (pin == storedPin) {
        _navigateToHome();
      } else {
        Future.delayed(const Duration(milliseconds: 300), () {
          setState(() => _enteredPin = "");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("የተሳሳተ የይለፍ ቃል (PIN) ነው!"),
              backgroundColor: Colors.red,
            ),
          );
        });
      }
    }
  }

  void _navigateToHome() => Navigator.pushReplacementNamed(context, '/home');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Icon(Icons.security, size: 60, color: Color(0xFF5CB85C)),
            const SizedBox(height: 20),
            Text(
              widget.isSetup ? "አዲስ የይለፍ ቃል (PIN) ይፍጠሩ" : "ለመግባት የይለፍ ቃልዎን ያስገቡ",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // የፒን ማሳያ ነጥቦች
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pinLength, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < _enteredPin.length
                        ? const Color(0xFF5CB85C)
                        : Colors.grey.shade300,
                  ),
                );
              }),
            ),

            const Spacer(),

            // የቁጥር መጫኛ (Keypad)
            _buildKeypad(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 3,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          ...["1", "2", "3", "4", "5", "6", "7", "8", "9"].map((val) => _numButton(val)),
          _emptyButton(),
          _numButton("0"),
          _iconButton(Icons.backspace_outlined, _onDelete),
        ],
      ),
    );
  }

  Widget _numButton(String text) {
    return InkWell(
      onTap: () => _onKeyPress(text),
      borderRadius: BorderRadius.circular(50),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Center(child: Icon(icon, size: 28, color: Colors.grey)),
    );
  }

  Widget _emptyButton() => const SizedBox.shrink();
}