/*
 * Copyright (c) 2020 Pawan Kumar. All rights reserved.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * You may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 * http://www.apache.org/licenses/LICENSE-2.0
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:velocity_x/src/extensions/context_ext.dart';

/// Toast position
enum VxToastPosition {
  top,
  center,
  bottom,
}

enum VxToastType {
  text,
  loading,
}

mixin VxToast {
  static void show(
    BuildContext context, {
    required String msg,

    /// show duration in ms
    int showTime = 2000,
    Color? bgColor,
    Color? textColor,
    double textSize = 14,
    VxToastPosition position = VxToastPosition.bottom,
    double pdHorizontal = 20,
    double pdVertical = 10,
  }) {
    _showToast(
      context,
      msg: msg,
      showTime: showTime,
      bgColor: bgColor,
      textColor: textColor,
      textSize: textSize,
      position: position,
      pdHorizontal: pdHorizontal,
      pdVertical: pdVertical,
      type: VxToastType.text,
    );
  }

  static Function showLoading(
    BuildContext context, {
    String? msg,
    Color? bgColor,
    Color? textColor,
    double pdHorizontal = 20,
    double pdVertical = 10,
    double textSize = 14,

    /// new flag to control dismissibility
    bool dismissible = true,
  }) {
    return _showToast(
      context,
      msg: msg,
      bgColor: bgColor,
      textColor: textColor,
      textSize: textSize,
      pdHorizontal: pdHorizontal,
      pdVertical: pdVertical,
      type: VxToastType.loading,
      dismissible: dismissible,
    );
  }
}

Function _showToast(
  BuildContext context, {
  String? msg,
  int showTime = 1000,
  Color? bgColor,
  Color? textColor,
  double? textSize,
  VxToastPosition position = VxToastPosition.center,
  double? pdHorizontal,
  double? pdVertical,
  VxToastType type = VxToastType.text,

  /// control touch outside & back key cancel
  bool dismissible = true,
}) {
  final OverlayState overlayState = Overlay.of(context);
  final GlobalKey<_VxToastViewState> key = GlobalKey();

  final OverlayEntry overlayEntry = OverlayEntry(
    builder: (BuildContext context) => _VxToastView(
      msg,
      key: key,
      bgColor: bgColor,
      textColor: textColor,
      textSize: textSize,
      toastPosition: position,
      pdHorizontal: pdHorizontal,
      pdVertical: pdVertical,
      type: type,
      dismissible: dismissible,
    ),
  );

  overlayState.insert(overlayEntry);

  if (type == VxToastType.text) {
    Future.delayed(Duration(milliseconds: showTime), () {
      key.currentState?._hide();
      overlayEntry.remove();
    });
  }

  return () {
    key.currentState?._hide();
    overlayEntry.remove();
  };
}

class _VxToastView extends StatefulWidget {
  final String? msg;
  final Color? bgColor;
  final Color? textColor;
  final double? textSize;
  final VxToastPosition? toastPosition;
  final double? pdHorizontal;
  final double? pdVertical;
  final VxToastType? type;

  /// new flag
  final bool dismissible;

  const _VxToastView(
    this.msg, {
    super.key,
    this.bgColor,
    this.textColor,
    this.textSize,
    this.toastPosition,
    this.pdHorizontal,
    this.pdVertical,
    this.type,
    this.dismissible = true,
  });

  @override
  _VxToastViewState createState() => _VxToastViewState();
}

class _VxToastViewState extends State<_VxToastView>
    with SingleTickerProviderStateMixin {
  static const Duration _fadeInDuration = Duration(milliseconds: 150);
  static const Duration _fadeOutDuration = Duration(milliseconds: 75);
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: _fadeInDuration,
      reverseDuration: _fadeOutDuration,
      vsync: this,
    );
    _show();
  }

  @override
  Widget build(BuildContext context) {
    final Widget toastView = FadeTransition(
      opacity: _controller!,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        width: MediaQuery.sizeOf(context).width,
        alignment: Alignment.center,
        child: _buildToastWidget(),
      ),
    );

    final toastBody = GestureDetector(
      onTap: widget.dismissible
          ? () {
              _hide();
              Navigator.of(context).pop();
            }
          : null,
      behavior: HitTestBehavior.translucent,
      child: WillPopScope(
        onWillPop: () async => widget.dismissible,
        child: toastView,
      ),
    );

    if (widget.toastPosition == VxToastPosition.center ||
        widget.type == VxToastType.loading) {
      return toastBody;
    }
    return Positioned(
      top: buildToastPosition(context),
      child: toastBody,
    );
  }

  Widget _buildToastWidget() {
    if (widget.type == VxToastType.text) {
      return Center(
        child: Card(
          color: widget.bgColor ?? Theme.of(context).cardColor,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.pdHorizontal!,
              vertical: widget.pdVertical!,
            ),
            child: Text(
              widget.msg!,
              style: TextStyle(
                fontSize: widget.textSize,
                color: widget.textColor ?? context.textTheme.bodyLarge!.color,
              ),
            ),
          ),
        ),
      );
    } else if (widget.type == VxToastType.loading) {
      return Center(
        child: Card(
          color: widget.bgColor ?? context.textTheme.titleLarge!.color,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.pdHorizontal!,
              vertical: widget.pdVertical!,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                CircularProgressIndicator(
                  strokeWidth: 3.0,
                  valueColor: AlwaysStoppedAnimation(
                    Theme.of(context).colorScheme.surface,
                  ),
                ),
                const SizedBox(height: 8),
                if (widget.msg != null)
                  Text(
                    widget.msg!,
                    style: TextStyle(
                      fontSize: widget.textSize,
                      color:
                          widget.textColor ?? context.textTheme.bodyLarge!.color,
                    ),
                  )
              ],
            ),
          ),
        ),
      );
    }
    return const Offstage();
  }

  dynamic buildToastPosition(context) {
    if (widget.toastPosition == VxToastPosition.top) {
      return MediaQuery.sizeOf(context).height * 1 / 6;
    } else if (widget.toastPosition == VxToastPosition.center) {
      return MediaQuery.sizeOf(context).height * 1 / 2;
    } else {
      return MediaQuery.sizeOf(context).height * 0.9;
    }
  }

  void _show() {
    _controller?.forward();
  }

  void _hide() {
    _controller?.reverse();
  }

  @override
  void dispose() {
    _hide();
    _controller!.dispose();
    super.dispose();
  }
}

extension VxToastExtension on BuildContext {
  void showToast({
    required String msg,
    int showTime = 2000,
    Color? bgColor,
    Color? textColor,
    double textSize = 14,
    VxToastPosition position = VxToastPosition.bottom,
    double pdHorizontal = 20,
    double pdVertical = 10,
  }) =>
      VxToast.show(
        this,
        msg: msg,
        bgColor: bgColor,
        pdHorizontal: pdHorizontal,
        pdVertical: pdVertical,
        position: position,
        showTime: showTime,
        textColor: textColor,
        textSize: textSize,
      );

  Function showLoading({
    required String msg,
    Color? bgColor,
    Color? textColor,
    double textSize = 14,
    double pdHorizontal = 20,
    double pdVertical = 10,

    /// new flag
    bool dismissible = true,
  }) =>
      VxToast.showLoading(
        this,
        msg: msg,
        bgColor: bgColor,
        pdHorizontal: pdHorizontal,
        pdVertical: pdVertical,
        textColor: textColor,
        textSize: textSize,
        dismissible: dismissible,
      );
}
