import 'package:flutter/material.dart';
import '../utils/app_lock_service.dart';

class AppLockScreen extends StatefulWidget {
  final VoidCallback? onUnlock;

  const AppLockScreen({super.key, this.onUnlock});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final AppLockService _lockService = AppLockService();
  String _enteredPin = '';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tryBiometric();
  }

  Future<void> _tryBiometric() async {
    final lockType = await _lockService.getLockType();
    if (lockType == 'biometric') {
      final available = await _lockService.isBiometricAvailable();
      if (available) {
        await Future.delayed(const Duration(milliseconds: 500));
        await _authenticate();
      }
    }
  }

  Future<void> _authenticate() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final lockType = await _lockService.getLockType();
    bool success = false;

    if (lockType == 'biometric') {
      success = await _lockService.authenticateWithBiometric();
    } else {
      // PIN authentication handled in _onPinEntered
      return;
    }

    if (success) {
      widget.onUnlock?.call();
    } else {
      setState(() {
        _errorMessage = 'Xác thực thất bại';
        _isLoading = false;
      });
    }
  }

  void _onPinEntered(String digit) {
    setState(() {
      _enteredPin += digit;
      _errorMessage = null;
    });

    if (_enteredPin.length == 4) {
      _verifyPin();
    }
  }

  Future<void> _verifyPin() async {
    setState(() => _isLoading = true);

    final success = await _lockService.authenticateWithPin(_enteredPin);
    
    if (success) {
      widget.onUnlock?.call();
    } else {
      setState(() {
        _enteredPin = '';
        _errorMessage = 'Mã PIN không đúng';
        _isLoading = false;
      });
    }
  }

  void _onDelete() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockType = _lockService.getLockType();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Ứng dụng đã bị khóa',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                if (_errorMessage != null)
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 14,
                    ),
                  ),
                const SizedBox(height: 48),
                // PIN Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index < _enteredPin.length
                            ? Colors.white
                            : Colors.white.withOpacity(0.3),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 48),
                // Keypad
                if (_isLoading)
                  const CircularProgressIndicator(color: Colors.white)
                else
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [1, 2, 3].map((num) => _buildKeypadButton(num.toString())).toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [4, 5, 6].map((num) => _buildKeypadButton(num.toString())).toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [7, 8, 9].map((num) => _buildKeypadButton(num.toString())).toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 80), // Spacer
                          _buildKeypadButton('0'),
                          _buildKeypadButton(
                            '⌫',
                            isDelete: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      FutureBuilder<String?>(
                        future: lockType,
                        builder: (context, snapshot) {
                          if (snapshot.data == 'biometric') {
                            return TextButton.icon(
                              onPressed: _authenticate,
                              icon: const Icon(Icons.fingerprint, color: Colors.white),
                              label: const Text(
                                'Sử dụng vân tay/Khuôn mặt',
                                style: TextStyle(color: Colors.white),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadButton(String text, {bool isDelete = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(40),
        child: InkWell(
          onTap: () {
            if (isDelete) {
              _onDelete();
            } else {
              _onPinEntered(text);
            }
          },
          borderRadius: BorderRadius.circular(40),
          child: Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

