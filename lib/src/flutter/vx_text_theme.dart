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

/// A widget that provides default text style for VxTextBuilder throughout the widget tree.
/// 
/// VxTextTheme can be wrapped around MaterialApp to change the default text style
/// for all VxTextBuilder widgets in the application.
/// 
/// ## Usage
/// 
/// ```dart
/// VxTextTheme(
///   defaultTextStyle: TextStyle(
///     fontSize: 16,
///     color: Colors.blue,
///     fontWeight: FontWeight.w500,
///   ),
///   child: MaterialApp(
///     home: MyHomePage(),
///   ),
/// )
/// ```
/// 
/// ## Priority Order
/// 
/// VxTextBuilder will apply styles in the following priority order:
/// 1. Explicit styles set on VxTextBuilder (highest priority)
/// 2. Theme styles from Material Design
/// 3. VxTextTheme default style
/// 4. VxTextBuilder default style (lowest priority)
/// 
/// This allows for flexible theming while still permitting individual customization.
class VxTextTheme extends InheritedWidget {
  const VxTextTheme({
    Key? key,
    required this.defaultTextStyle,
    required Widget child,
  }) : super(key: key, child: child);

  /// The default text style to be applied to VxTextBuilder widgets
  final TextStyle defaultTextStyle;

  /// Retrieves the nearest VxTextTheme from the widget tree.
  /// 
  /// Returns null if no VxTextTheme is found in the widget tree.
  /// 
  /// Example:
  /// ```dart
  /// final theme = VxTextTheme.of(context);
  /// if (theme != null) {
  ///   // Use theme.defaultTextStyle
  /// }
  /// ```
  static VxTextTheme? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<VxTextTheme>();
  }

  @override
  bool updateShouldNotify(VxTextTheme oldWidget) {
    return defaultTextStyle != oldWidget.defaultTextStyle;
  }
}