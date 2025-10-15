/*
 * Copyright 2020 Pawan Kumar. All rights reserved.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 * http://www.apache.org/licenses/LICENSE-2.0
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import 'package:flutter/material.dart';
import 'package:velocity_x/src/flutter/toast.dart';
import 'package:velocity_x/velocity_x.dart';

extension VxContextExtensions on BuildContext {
  /// Renders a toast message.
  void showToast(
    Widget msg, {
    VxToastPosition position = VxToastPosition.bottom,
    Duration duration = const Duration(seconds: 2),
    Color? bgColor,
    Color? textColor,
    double? textSize,
  }) {
    VxToast.show(
      this,
      msg: msg,
      position: position,
      time: duration.inSeconds,
      bgColor: bgColor,
      textColor: textColor,
      textSize: textSize,
    );
  }

  /// dismiss the toast message.
  void dismissToast() {
    VxToast.dismiss(this);
  }

  /// show a loading indicator.
  void showLoading({
    Widget? msg,
    Color? bgColor,
    Color? textColor,
    double? textSize,
    bool? cancelable, // New parameter to control dismissal
  }) {
    VxToast.show(
      this,
      msg: PopScope(
        // Use the new cancelable flag to control back button dismissal
        canPop: cancelable ?? false,
        child: GestureDetector(
          // Use the new cancelable flag to control tap dismissal
          onTap: () {
            if (cancelable ?? false) {
              VxToast.dismiss(this);
            }
          },
          // Use an opaque behavior to ensure the tap is caught everywhere
          behavior: HitTestBehavior.opaque,
          child: Material(
            type: MaterialType.transparency,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor ??
                      (Theme.of(this).brightness == Brightness.light
                          ? Vx.gray200
                          : Vx.gray800),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    if (msg != null) ...[
                      const SizedBox(height: 12),
                      msg,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      position: VxToastPosition.center,
      time: 30, // Large time to simulate indefinite loading
      bgColor: Colors.transparent,
    );
  }

  /// dismiss the loading indicator.
  void dismissLoading() {
    VxToast.dismiss(this);
  }
}