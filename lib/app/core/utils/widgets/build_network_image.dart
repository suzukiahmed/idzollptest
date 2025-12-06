import 'package:flutter/material.dart';

class BuildNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;
  final String? placeHolderImageSvg;
  final String? placeHolderImagePng;

  const BuildNetworkImage({
    super.key,
    required this.imageUrl,
    this.height = 100.0,
    this.width = 100.0,
    this.placeHolderImageSvg,
    this.placeHolderImagePng,
    this.borderRadius = 0,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return imageUrl == null || imageUrl!.isEmpty
        ? SizedBox(
            height: height,
            width: width,
            child: const Center(
                child: Icon(Icons.image_not_supported,
                    size: 24, color: Colors.grey)))
        : ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Image.network(
              imageUrl!,
              height: height,
              width: width,
              fit: fit,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                }
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            (loadingProgress.expectedTotalBytes ?? 1)
                        : null,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                if (placeHolderImageSvg != null) {
                  return Icon(Icons.broken_image, size: 24, color: Colors.grey);
                }
                if (placeHolderImagePng != null) {
                  return Image.asset(
                    placeHolderImagePng!,
                    height: height,
                    width: width,
                    fit: fit,
                  );
                }
                return Icon(Icons.broken_image, size: 24, color: Colors.grey);
              },
            ),
          );
  }
}
