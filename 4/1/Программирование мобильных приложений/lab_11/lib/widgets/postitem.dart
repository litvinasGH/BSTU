import 'package:flutter/material.dart';

import '../screens/profile.dart';
import 'formatted_text.dart';

class PostItem extends StatelessWidget {
  const PostItem({
    super.key,
    required this.images,
    required this.avatar,
    required this.name,
    required this.postedTime,
    this.text = '',
    this.subgroup = '',
    this.postId,
    this.isLiked = false,
    this.likeEnabled = true,
    this.onLikeToggle,
  });

  final List<String> images;
  final String avatar;
  final String name;
  final String postedTime;
  final String text;
  final String subgroup;
  final String? postId;
  final bool isLiked;
  final bool likeEnabled;
  final VoidCallback? onLikeToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              spreadRadius: 0.1,
              blurRadius: 5,
              offset: const Offset(5, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 15, right: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProfileScreen(name: name, image: avatar),
                          ),
                        );
                      },
                      child: CircleAvatar(
                        backgroundImage: avatar.startsWith('http')
                            ? NetworkImage(avatar)
                            : (avatar.isNotEmpty ? AssetImage(avatar) : null),
                        radius: 25,
                        child: avatar.isEmpty
                            ? Text(name.isEmpty ? '?' : name[0].toUpperCase())
                            : null,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          subgroup.isNotEmpty
                              ? Text(
                                  'Posted in $subgroup - ',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : const SizedBox.shrink(),
                          Text(postedTime, style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 15),
              FormattedText(text: text, style: const TextStyle(fontSize: 16)),
              if (images.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: SizedBox(height: 180, child: Gallery(images: images)),
                )
              else
                const SizedBox(height: 20),
              // Единственное новое действие прямо в карточке — лайк/избранное.
              if (postId != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: !likeEnabled
                        ? 'Лайки отключены через Remote Config'
                        : (isLiked ? 'Убрать из избранного' : 'Нравится'),
                    onPressed: likeEnabled ? onLikeToggle : null,
                    icon: Icon(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                      color: !likeEnabled
                          ? Colors.grey.shade300
                          : (isLiked ? Colors.redAccent : Colors.grey),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Gallery extends StatelessWidget {
  const Gallery({super.key, required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    switch (images.length) {
      case 1:
        return _oneImage();

      case 2:
        return _twoImages();

      case 3:
        return _threeImages();

      default:
        return _manyImages();
    }
  }

  // 1 КАРТИНКА

  Widget _oneImage() {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Stack(
        children: [
          // Центральная
          Positioned(
            left: 0,
            right: 0,
            top: 5,
            child: Align(alignment: Alignment(0, 0), child: _image(images[0])),
          ),
        ],
      ),
    );
  }

  // 2 КАРТИНКИ

  Widget _twoImages() {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Stack(
        children: [
          // Левая
          Positioned(
            left: 0,
            right: 0,
            top: 15,
            child: Transform.rotate(
              angle: -0.10,
              child: Align(
                alignment: Alignment(-0.3, 0),
                child: _image(images[0]),
              ),
            ),
          ),

          // Правая
          Positioned(
            right: 0,
            left: 0,
            top: 5,
            child: Transform.rotate(
              angle: 0.10,
              child: Align(
                alignment: Alignment(0.3, 0),
                child: _image(images[1]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3 КАРТИНКИ

  Widget _threeImages() {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Stack(
        children: [
          // Левая
          Positioned(
            left: 0,
            top: 10,
            right: 0,
            child: Transform.rotate(
              angle: -0.10,
              child: Align(
                alignment: Alignment(-0.9, 0),
                child: _image(images[0]),
              ),
            ),
          ),

          // Правая
          Positioned(
            right: 0,
            left: 0,
            top: 5,
            child: Transform.rotate(
              angle: 0.10,
              child: Align(
                alignment: Alignment(0.9, 0),
                child: _image(images[2]),
              ),
            ),
          ),

          // Центральная
          Positioned(
            left: 0,
            right: 0,
            top: 30,
            child: Align(alignment: Alignment(0, 0), child: _image(images[1])),
          ),
        ],
      ),
    );
  }

  // 4+ КАРТИНОК

  Widget _manyImages() {
    final remaining = images.length - 3;

    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Stack(
        children: [
          // Левая
          Positioned(
            left: 0,
            top: 10,
            right: 0,
            child: Transform.rotate(
              angle: -0.10,
              child: Align(
                alignment: Alignment(-0.9, 0),
                child: _image(images[0]),
              ),
            ),
          ),

          // Правая
          Positioned(
            right: 0,
            left: 0,
            top: 5,
            child: Transform.rotate(
              angle: 0.10,
              child: Align(
                alignment: Alignment(0.9, 0),
                child: _imageWithOverlay(images[2], "+$remaining"),
              ),
            ),
          ),

          // Центральная
          Positioned(
            left: 0,
            right: 0,
            top: 30,
            child: Align(alignment: Alignment(0, 0), child: _image(images[1])),
          ),
        ],
      ),
    );
  }

  // Обычная картинка
  Widget _image(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(path, width: 145, height: 190, fit: BoxFit.cover),
    );
  }

  // Картинка с +N
  Widget _imageWithOverlay(String path, String text) {
    return FractionallySizedBox(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Image.asset(path, width: 145, height: 190, fit: BoxFit.cover),

            // Затемнение
            Container(
              width: 145,
              height: 190,
              color: Colors.black.withValues(alpha: 0.45),
            ),

            // +N
            Positioned.fill(
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
