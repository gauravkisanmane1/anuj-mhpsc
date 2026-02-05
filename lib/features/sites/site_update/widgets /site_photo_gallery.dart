import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Horizontal scrollable photo gallery for displaying site visit images
class SitePhotoGallery extends StatelessWidget {
  final List<dynamic> imageUrls;
  final int imageCount;
  final String baseUrl;

  const SitePhotoGallery({
    Key? key,
    required this.imageUrls,
    required this.imageCount,
    required this.baseUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 18,
              color: Palette.accentOrange,
            ),
            SizedBox(width: 8),
            Text(
              'Photos ($imageCount)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Palette.textMuted,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: imageUrls.length,
            itemBuilder: (context, imgIndex) {
              final imageItem = imageUrls[imgIndex];
              String imageUrl = '';

              if (imageItem is Map<String, dynamic>) {
                imageUrl = imageItem['file']?.toString() ??
                    imageItem['url']?.toString() ??
                    imageItem['image']?.toString() ??
                    imageItem['photo']?.toString() ??
                    '';
              }

              return Container(
                width: 80,
                height: 80,
                margin: EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Palette.primary.withOpacity(0.2),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Palette.shadow,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: imageUrl.isNotEmpty && imageUrl != 'null'
                      ? Image.network(
                    baseUrl + imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Palette.scaffoldBackground,
                        child: Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 28,
                            color: Palette.textMuted,
                          ),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Palette.scaffoldBackground,
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Palette.primary,
                              strokeWidth: 2,
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        ),
                      );
                    },
                  )
                      : Container(
                    color: Palette.scaffoldBackground,
                    child: Icon(
                      Icons.image_outlined,
                      size: 28,
                      color: Palette.textMuted,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
