part of '../screens.dart';

class _RoundedNetworkImage extends StatelessWidget {
  const _RoundedNetworkImage({
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.icon,
    this.borderRadius = 20,
  });

  final String imageUrl;
  final double width;
  final double height;
  final IconData icon;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl.trim().isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: AppTheme.heroGradient,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: hasImage
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _fallback();
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) {
                    return child;
                  }
                  return _fallback();
                },
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    final baseSize = width.isFinite
        ? width
        : height.isFinite
        ? height
        : 160.0;
    final iconSize = (baseSize * 0.34).clamp(24.0, 72.0);
    return Center(
      child: Icon(icon, color: Colors.white, size: iconSize),
    );
  }
}
