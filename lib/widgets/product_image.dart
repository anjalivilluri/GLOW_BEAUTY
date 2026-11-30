import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageAsset,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String imageAsset;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final child = imageAsset.isNotEmpty
        ? Image.asset(
            imageAsset,
            fit: fit,
            errorBuilder: (_, _, _) => _fallback(),
          )
        : _fallback();

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _fallback() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.softPink, AppColors.nudeBeige],
          ),
        ),
        child: const Center(
          child: Icon(
            Icons.auto_awesome,
            size: 40,
            color: AppColors.primary,
          ),
        ),
      );
}
