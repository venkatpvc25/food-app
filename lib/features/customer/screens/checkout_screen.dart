part of '../screens.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    this.cartCubit,
    this.addressCubit,
    this.ordersCubit,
    this.initialCouponCode = '',
  });

  final CartCubit? cartCubit;
  final AddressCubit? addressCubit;
  final OrdersCubit? ordersCubit;
  final String initialCouponCode;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}
