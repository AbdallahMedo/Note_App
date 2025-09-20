import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RememberMeCheckbox extends StatefulWidget {
  final ValueChanged<bool> onChanged;

  const RememberMeCheckbox({
    super.key,
    required this.onChanged,
  });

  @override
  State<RememberMeCheckbox> createState() => _RememberMeCheckboxState();
}

class _RememberMeCheckboxState extends State<RememberMeCheckbox> {
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _rememberMe = prefs.getBool("rememberMe") ?? false; // 🔑 unified key
    });
    widget.onChanged(_rememberMe);
  }

  Future<void> _saveRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("rememberMe", value); // 🔑 unified key
  }

  void _toggleRememberMe(bool? value) {
    setState(() {
      _rememberMe = value ?? false;
    });
    _saveRememberMe(_rememberMe);
    widget.onChanged(_rememberMe);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _toggleRememberMe(!_rememberMe),
      child: Row(
        children: [
          Checkbox(
            value: _rememberMe,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            onChanged: _toggleRememberMe,
          ),
          const Text("Remember Me"),
        ],
      ),
    );
  }
}
