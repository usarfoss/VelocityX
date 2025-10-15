import 'dart:async';
import 'package:flutter/material.dart';
import 'package:velocity_x/velocity_x.dart';

class DebouncedButton extends StatefulWidget {
  final Widget child; // Content of the button
  final VoidCallback onPressed; // Action to perform
  final int debounceMilliseconds; // How long to disable button (default 500ms)
  final Color? disabledColor; // Optional color when disabled
  final bool showLoading; // Show spinner while disabled

  const DebouncedButton({
    Key? key,
    required this.child,
    required this.onPressed,
    this.debounceMilliseconds = 500,
    this.disabledColor,
    this.showLoading = true,
  }) : super(key: key);

  @override
  _DebouncedButtonState createState() => _DebouncedButtonState();
}

class _DebouncedButtonState extends State<DebouncedButton> {
  bool _isDisabled = false;

  void _handleTap() {
    if (_isDisabled) return;

    widget.onPressed();

    setState(() => _isDisabled = true);

    Future.delayed(Duration(milliseconds: widget.debounceMilliseconds), () {
      if (mounted) setState(() => _isDisabled = false);
    });
  }

  @override
  Wid
