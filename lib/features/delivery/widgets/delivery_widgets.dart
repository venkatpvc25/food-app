part of '../screens.dart';

class _DeliveryStatCard extends StatelessWidget {
  const _DeliveryStatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    this.actionLabel,
    this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: AppTheme.glassCardDecoration(radius: 8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onTap != null) const Icon(Icons.arrow_forward_rounded),
              ],
            ),
            const SizedBox(height: 10),
            ShaderMask(
              shaderCallback: (bounds) => AppTheme.heroGradient.createShader(
                Rect.fromLTWH(0, 0, bounds.width, bounds.height),
              ),
              child: Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            Text(subtitle),
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              Text(
                actionLabel!,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.emberRed,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) {
      return content;
    }
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
