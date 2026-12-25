// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:pocket/utils/logger.dart';

class PhotoView extends HookWidget {
  final List<String> imgs;
  final int position;

  PhotoView(this.imgs, this.position, {super.key});

  late PageController _controller;

  @override
  Widget build(BuildContext context) {
    _controller  = PageController(initialPage: position);
    final currentIndex = useState(position);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: SizedBox(
        height: double.infinity,
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            PhotoViewGallery.builder(
              scrollPhysics: const BouncingScrollPhysics(),
              builder: (BuildContext context, int index) {
                return PhotoViewGalleryPageOptions(
                  imageProvider: imgs[index].imageProvider(),
                  initialScale: PhotoViewComputedScale.contained,
                  heroAttributes: PhotoViewHeroAttributes(tag: imgs[index]),
                );
              },
              itemCount: imgs.length,
              loadingBuilder: (context, event) => Center(
                child: SizedBox(
                  width: 20.0,
                  height: 20.0,
                  child: CircularProgressIndicator(
                    value: event == null
                        ? 0
                        : event.cumulativeBytesLoaded /
                        (event.expectedTotalBytes ?? 100),
                  ),
                ),
              ),
              onPageChanged: (page) => {currentIndex.value = page},
              pageController: _controller,
            ),
            Container(
              padding: const EdgeInsets.all(20.0),
              alignment: Alignment.bottomCenter,
              child: Text(
                "${currentIndex.value + 1}/${imgs.length}",
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.0,
                    fontWeight: FontWeight.normal,
                    decoration: TextDecoration.none),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
extension _ImageProvider on String {
  ImageProvider imageProvider () {
    if (startsWith("http")) {
      return NetworkImage(this);
    } else if (startsWith("file://")) {
      return FileImage(File(Uri.parse(this).toFilePath()));
    } else {
      return FileImage(File(this));
    }

  }
}

