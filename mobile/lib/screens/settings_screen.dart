import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_lock_service.dart';
import '../providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AppLockService _lockService = AppLockService();
  bool _lockEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final enabled = await _lockService.isLockEnabled();
    setState(() {
      _lockEnabled = enabled;
      _isLoading = false;
    });
  }

  Future<void> _setupLock() async {
    final biometricAvailable = await _lockService.isBiometricAvailable();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn phương thức khóa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (biometricAvailable)
              ListTile(
                leading: const Icon(Icons.fingerprint),
                title: const Text('Vân tay/Khuôn mặt'),
                onTap: () async {
                  Navigator.pop(context);
                  await _lockService.setLockType('biometric');
                  await _lockService.setLockEnabled(true);
                  _loadSettings();
                },
              ),
            ListTile(
              leading: const Icon(Icons.pin),
              title: const Text('Mã PIN'),
              onTap: () {
                Navigator.pop(context);
                _setupPin();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setupPin() async {
    // Enter PIN
    final pin1 = await showDialog<String>(
      context: context,
      builder: (context) => _PinSetupDialog(title: 'Nhập mã PIN mới'),
    );
    
    if (pin1 == null || pin1.length != 4) return;
    
    // Confirm PIN
    final pin2 = await showDialog<String>(
      context: context,
      builder: (context) => _PinSetupDialog(title: 'Xác nhận mã PIN'),
    );
    
    if (pin1 != pin2) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mã PIN không khớp')),
        );
      }
      return;
    }
    
    await _lockService.setPin(pin1);
    await _lockService.setLockType('pin');
    await _lockService.setLockEnabled(true);
    _loadSettings();
  }

  Future<void> _disableLock() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tắt khóa ứng dụng?'),
        content: const Text('Bạn có chắc chắn muốn tắt tính năng khóa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Tắt'),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await _lockService.clearLock();
      _loadSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Bảo mật',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Khóa ứng dụng'),
                  subtitle: Text(_lockEnabled ? 'Đã bật' : 'Chưa bật'),
                  value: _lockEnabled,
                  onChanged: (value) {
                    if (value) {
                      _setupLock();
                    } else {
                      _disableLock();
                    }
                  },
                  secondary: const Icon(Icons.lock),
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Tài khoản',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Đăng xuất'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await authProvider.logout();
                    if (mounted) {
                      Navigator.pushReplacementNamed(context, '/login');
                    }
                  },
                ),
              ],
            ),
    );
  }
}

class _PinSetupDialog extends StatefulWidget {
  final String title;

  const _PinSetupDialog({required this.title});

  @override
  State<_PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<_PinSetupDialog> {
  String _pin = '';

  void _onDigit(String digit) {
    if (_pin.length < 4) {
      setState(() {
        _pin += digit;
      });
      
      if (_pin.length == 4) {
        Navigator.pop(context, _pin);
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < _pin.length
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey[300],
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                ...List.generate(9, (i) => i + 1).map((num) {
                  return SizedBox(
                    width: 70,
                    height: 70,
                    child: ElevatedButton(
                      onPressed: () => _onDigit(num.toString()),
                      child: Text(num.toString()),
                    ),
                  );
                }),
                const SizedBox(width: 70, height: 70), // Spacer
                SizedBox(
                  width: 70,
                  height: 70,
                  child: ElevatedButton(
                    onPressed: () => _onDigit('0'),
                    child: const Text('0'),
                  ),
                ),
                SizedBox(
                  width: 70,
                  height: 70,
                  child: ElevatedButton(
                    onPressed: _onDelete,
                    child: const Icon(Icons.backspace),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ],
        ),
      ),
    );
  }
}

