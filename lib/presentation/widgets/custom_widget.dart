// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/material.dart';

class FilledLoadingButton extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onPressed;

  const FilledLoadingButton({
    Key? key,
    required this.child,
    required this.onPressed,
  }) : super(key: key);

  @override
  _FilledLoadingButtonState createState() => _FilledLoadingButtonState();
}

class _FilledLoadingButtonState extends State<FilledLoadingButton> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: _isLoading ? null : () => _handlePressed(),
      child: _isLoading
          ? Stack(
              children: [
                widget.child,
                const SizedBox(
                  width: 24.0,
                  height: 24.0,
                  child: CircularProgressIndicator(
                    strokeWidth: 3.0,
                  ),
                )
              ],
            )
          : widget.child,
    );
  }

  Future<void> _handlePressed() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await widget.onPressed();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
