/*
 * Copyright (c) 2020 Pawan Kumar. All rights reserved.
 *
 *  * Licensed under the Apache License, Version 2.0 (the "License");
 *  * you may not use this file except in compliance with the License.
 *  * You may obtain a copy of the License at
 *  * http://www.apache.org/licenses/LICENSE-2.0
 *  * Unless required by applicable law or agreed to in writing, software
 *  * distributed under the License is distributed on an "AS IS" BASIS,
 *  * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *  * See the License for the specific language governing permissions and
 *  * limitations under the License.
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:velocity_x/src/flutter/builder.dart';
import 'package:velocity_x/src/flutter/velocityx_mixins/color_mixin.dart';

import 'common/velocity_curve.dart';

enum VxToastPosition {
  top,
  bottom,
  center,
}

void _defaultOnTap() {}

class VxToast {
  static void show(
    BuildContext context, {
    required Widget msg,
    Color? bgColor,
    int? time,
    Color? textColor,
    double? textSize,
    VxToastPosition? position,
    bool? isSmiley,
    Function? onTap,
  }) {
    //Remove any toast that may be showing
    VxToast.dismiss(context);

    final VxToastRequest request = VxToastRequest(
      context: context,
      msg: msg,
      bgColor: bgColor,
      time: time,
      textColor: textColor,
      textSize: textSize,
      position: position,
      isSmiley: isSmiley,
      onTap: onTap,
    );
    // This is where the toast is actually displayed
    _showOverlay(
      request.context,
      (BuildContext context) {
        return _VxToastWidget(
          request: request,
        );
      },
    );
  }

  static void dismiss(BuildContext context) {
    // If there is no toast to dismiss, do nothing
    if (ModalRoute.of(context)?.overlayEntries == null) {
      return;
    }

    try {
      // Find the first overlay entry that is a toast and remove it
      for (final entry in ModalRoute.of(context)!.overlayEntries) {
        if (entry.toString().contains('_VxToastWidget')) {
          entry.remove();
          return;
        }
      }
    } catch (e) {
      // Catch any exceptions that may occur while dismissing the toast
    }
  }
}

class VxToastRequest {
  VxToastRequest({
    required this.context,
    this.msg,
    this.time,
    this.bgColor,
    this.textColor,
    this.textSize,
    this.position,
    this.isSmiley = false,
    this.onTap,
  });

  final BuildContext context;
  final Widget? msg;
  final int? time;
  final Color? bgColor;
  final Color? textColor;
  final double? textSize;
  final VxToastPosition? position;
  final bool? isSmiley;
  final Function? onTap;
}

void _showOverlay(BuildContext context, Widget Function(BuildContext) builder) {
  final OverlayState overlayState = Overlay.of(context);
  final OverlayEntry overlayEntry = OverlayEntry(builder: builder);
  overlayState.insert(overlayEntry);
}

class _VxToastWidget extends StatefulWidget {
  const _VxToastWidget({
    Key? key,
    required this.request,
  }) : super(key: key);

  final VxToastRequest request;

  @override
  _VxToastWidgetState createState() => _VxToastWidgetState();
}

class _VxToastWidgetState extends State<_VxToastWidget>
    with SingleTickerProviderStateMixin {
  late Animation<double> _animation;
  late AnimationController _animationController;
  late Timer _timer;

  VxToastPosition get toastPosition =>
      widget.request.position ?? VxToastPosition.bottom;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: const VelocityCurve(),
    );

    // This is where the toast is animated
    _animationController.forward();
    // This is where the toast is removed after a certain time
    _timer = Timer(Duration(seconds: widget.request.time ?? 2), () {
      _animationController.reverse();
      // This is where the toast is removed from the screen
      Future.delayed(const Duration(milliseconds: 400), () {
        VxToast.dismiss(context);
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    final double width = MediaQuery.of(context).size.width;
    final bool _isWeb = kIsWeb;

    Widget toastMsg = Material(
      color: Colors.transparent,
      child: widget.request.msg,
    );

    // This is the toast widget that is displayed
    return ScaleTransition(
      scale: _animation,
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: () {
            widget.request.onTap == null
                ? _defaultOnTap()
                : widget.request.onTap!();
          },
          child: VxBox(
            child: toastMsg,
          )
              .alignCenter
              .withRounded(value: 4.0)
              .color(
                widget.request.bgColor ??
                    (Theme.of(context).brightness == Brightness.light
                        ? Vx.gray800
                        : Vx.gray200),
              )
              .make()
              .p16()
              .positioned(
                ///
                /// This is the fix. We add the bottom system padding to the toast's position
                /// to ensure it appears above the navigation bar in edge-to-edge mode.
                ///
                bottom: toastPosition == VxToastPosition.bottom
                    ? _isWeb
                        ? 50
                        : height * 0.10 + MediaQuery.of(context).viewPadding.bottom
                    : null,
                top: toastPosition == VxToastPosition.top
                    ? _isWeb
                        ? 50
                        : height * 0.10
                    : null,
                left: (width * 0.5) - (width * 0.25),
                right: (width * 0.5) - (width * 0.25),
              ),
        ),
      ),
    );
  }
}