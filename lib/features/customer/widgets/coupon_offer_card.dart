part of '../screens.dart';

class _CouponOfferCard extends StatelessWidget {
  const _CouponOfferCard({
    required this.coupon,
    required this.icon,
    required this.sourceLabel,
    required this.onSelected,
  });

  final CouponModel coupon;
  final IconData icon;
  final String sourceLabel;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final discount = _discountLabel();
    final description = coupon.description.trim().isEmpty
        ? 'Use this coupon during checkout.'
        : coupon.description.trim();
    final validTo = formatCouponDateTime(coupon.validTo);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _select(context),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.borderGray),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.darkCarbon,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppTheme.saffronGold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            coupon.code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          discount,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: AppTheme.emberRed,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.darkCarbon.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _CouponPill(label: sourceLabel),
                        _CouponPill(label: coupon.discountType),
                        if (coupon.restaurantName.isNotEmpty)
                          _CouponPill(label: coupon.restaurantName),
                        if (coupon.minOrderAmount > 0)
                          _CouponPill(
                            label:
                                'Min ₹${coupon.minOrderAmount.toStringAsFixed(0)}',
                          ),
                        if (coupon.maxDiscountAmount != null)
                          _CouponPill(
                            label:
                                'Max ₹${coupon.maxDiscountAmount!.toStringAsFixed(0)}',
                          ),
                        if (validTo.isNotEmpty)
                          _CouponPill(label: 'Valid till $validTo'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'Use coupon',
                onPressed: () => _select(context),
                icon: const Icon(Icons.content_copy_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _discountLabel() {
    if (coupon.discountType == 'PERCENTAGE') {
      final maxLabel = coupon.maxDiscountAmount == null
          ? ''
          : ' up to ₹${coupon.maxDiscountAmount!.toStringAsFixed(0)}';
      return '${coupon.discountValue.toStringAsFixed(0)}% off$maxLabel';
    }
    return 'Flat ₹${coupon.discountValue.toStringAsFixed(0)} off';
  }

  void _select(BuildContext context) {
    final code = coupon.code.trim().toUpperCase();
    if (code.isEmpty) {
      return;
    }
    Clipboard.setData(ClipboardData(text: code));
    onSelected(code);
    showSuccessSnackBar(context, '$code copied for checkout.');
  }
}
