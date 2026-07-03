import 'package:equatable/equatable.dart';

enum UserRole { customer, restaurant, deliveryPartner, admin }

extension UserRoleX on UserRole {
  String get apiValue {
    switch (this) {
      case UserRole.customer:
        return 'CUSTOMER';
      case UserRole.restaurant:
        return 'RESTAURANT';
      case UserRole.deliveryPartner:
        return 'DELIVERY_PARTNER';
      case UserRole.admin:
        return 'ADMIN';
    }
  }

  String get label {
    switch (this) {
      case UserRole.customer:
        return 'Customer';
      case UserRole.restaurant:
        return 'Restaurant Owner';
      case UserRole.deliveryPartner:
        return 'Delivery Partner';
      case UserRole.admin:
        return 'Admin';
    }
  }
}

UserRole parseUserRole(String? value) {
  switch (value) {
    case 'CUSTOMER':
      return UserRole.customer;
    case 'RESTAURANT':
      return UserRole.restaurant;
    case 'DELIVERY_PARTNER':
      return UserRole.deliveryPartner;
    case 'ADMIN':
      return UserRole.admin;
    default:
      return UserRole.customer;
  }
}

class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.role,
  });

  final String accessToken;
  final String refreshToken;
  final String userId;
  final UserRole role;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      role: parseUserRole(json['role']?.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'userId': userId,
      'role': role.apiValue,
    };
  }

  @override
  List<Object?> get props => [accessToken, refreshToken, userId, role];
}

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: _asString(json['id']),
      name: _asString(json['name']),
      email: _asString(json['email']),
      phone: _asString(json['phone']),
      role: parseUserRole(json['role']?.toString()),
    );
  }

  @override
  List<Object?> get props => [id, name, email, phone, role];
}

class RestaurantModel extends Equatable {
  const RestaurantModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.open,
    required this.razorpayLinkedAccountId,
    required this.averageRating,
    required this.ratingCount,
  });

  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  final bool open;
  final String razorpayLinkedAccountId;
  final double averageRating;
  final int ratingCount;

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: _asString(json['id']),
      name: _asString(json['name']),
      description: _asString(json['description']),
      imageUrl: _asString(json['imageUrl']),
      phone: _asString(json['phone']),
      address: _asString(json['address']),
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      open: _asBool(json['open'], fallback: true),
      razorpayLinkedAccountId: _asString(json['razorpayLinkedAccountId']),
      averageRating: _asDouble(json['averageRating']),
      ratingCount: _asInt(json['ratingCount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'phone': phone,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'open': open,
      'razorpayLinkedAccountId': razorpayLinkedAccountId,
      'averageRating': averageRating,
      'ratingCount': ratingCount,
    };
  }

  RestaurantModel copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
    bool? open,
    String? razorpayLinkedAccountId,
    double? averageRating,
    int? ratingCount,
  }) {
    return RestaurantModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      open: open ?? this.open,
      razorpayLinkedAccountId:
          razorpayLinkedAccountId ?? this.razorpayLinkedAccountId,
      averageRating: averageRating ?? this.averageRating,
      ratingCount: ratingCount ?? this.ratingCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    imageUrl,
    phone,
    address,
    latitude,
    longitude,
    open,
    razorpayLinkedAccountId,
    averageRating,
    ratingCount,
  ];
}

class RazorpayCheckoutModel extends Equatable {
  const RazorpayCheckoutModel({
    required this.keyId,
    required this.razorpayOrderId,
    required this.amount,
    required this.currency,
    required this.receipt,
  });

  final String keyId;
  final String razorpayOrderId;
  final int amount;
  final String currency;
  final String receipt;

  factory RazorpayCheckoutModel.fromJson(Map<String, dynamic> json) {
    return RazorpayCheckoutModel(
      keyId: _asString(json['keyId']),
      razorpayOrderId: _asString(json['razorpayOrderId']),
      amount: _asInt(json['amount']),
      currency: _asString(json['currency'], fallback: 'INR'),
      receipt: _asString(json['receipt']),
    );
  }

  bool get isReady => keyId.isNotEmpty && razorpayOrderId.isNotEmpty;

  @override
  List<Object?> get props => [
    keyId,
    razorpayOrderId,
    amount,
    currency,
    receipt,
  ];
}

class CategoryModel extends Equatable {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.displayOrder,
  });

  final String id;
  final String name;
  final int displayOrder;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: _asString(json['id']),
      name: _asString(json['name']),
      displayOrder: _asInt(json['displayOrder']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'displayOrder': displayOrder};
  }

  @override
  List<Object?> get props => [id, name, displayOrder];
}

class MenuItemModel extends Equatable {
  const MenuItemModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.veg,
    required this.available,
    required this.displayOrder,
    required this.averageRating,
    required this.ratingCount,
  });

  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool veg;
  final bool available;
  final int displayOrder;
  final double averageRating;
  final int ratingCount;

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: _asString(json['id']),
      categoryId: _asString(json['categoryId']),
      name: _asString(json['name']),
      description: _asString(json['description']),
      price: _asDouble(json['price']),
      imageUrl: _asString(json['imageUrl']),
      veg: _asBool(json['veg'], fallback: false),
      available: _asBool(json['available'], fallback: true),
      displayOrder: _asInt(json['displayOrder']),
      averageRating: _asDouble(json['averageRating']),
      ratingCount: _asInt(json['ratingCount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'veg': veg,
      'available': available,
      'displayOrder': displayOrder,
      'averageRating': averageRating,
      'ratingCount': ratingCount,
    };
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    name,
    description,
    price,
    imageUrl,
    veg,
    available,
    displayOrder,
    averageRating,
    ratingCount,
  ];
}

class CouponPreviewModel extends Equatable {
  const CouponPreviewModel({
    required this.couponId,
    required this.code,
    required this.subtotal,
    required this.discountAmount,
    required this.discountedSubtotal,
  });

  final String couponId;
  final String code;
  final double subtotal;
  final double discountAmount;
  final double discountedSubtotal;

  factory CouponPreviewModel.fromJson(Map<String, dynamic> json) {
    return CouponPreviewModel(
      couponId: _asString(json['couponId']),
      code: _asString(json['code']),
      subtotal: _asDouble(json['subtotal']),
      discountAmount: _asDouble(json['discountAmount']),
      discountedSubtotal: _asDouble(json['discountedSubtotal']),
    );
  }

  @override
  List<Object?> get props => [
    couponId,
    code,
    subtotal,
    discountAmount,
    discountedSubtotal,
  ];
}

class CouponModel extends Equatable {
  const CouponModel({
    required this.id,
    required this.code,
    required this.description,
    required this.discountType,
    required this.discountValue,
    required this.maxDiscountAmount,
    required this.minOrderAmount,
    required this.restaurantId,
    required this.restaurantName,
    required this.active,
    required this.validFrom,
    required this.validTo,
    required this.usageLimit,
  });

  final String id;
  final String code;
  final String description;
  final String discountType;
  final double discountValue;
  final double? maxDiscountAmount;
  final double minOrderAmount;
  final String restaurantId;
  final String restaurantName;
  final bool active;
  final String validFrom;
  final String validTo;
  final int usageLimit;

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: _asString(json['id']),
      code: _asString(json['code']),
      description: _asString(json['description']),
      discountType: _asString(json['discountType'], fallback: 'FIXED'),
      discountValue: _asDouble(json['discountValue']),
      maxDiscountAmount: json['maxDiscountAmount'] == null
          ? null
          : _asDouble(json['maxDiscountAmount']),
      minOrderAmount: _asDouble(json['minOrderAmount']),
      restaurantId: _asString(json['restaurantId']),
      restaurantName: _asString(json['restaurantName']),
      active: _asBool(json['active'], fallback: true),
      validFrom: _asString(json['validFrom']),
      validTo: _asString(json['validTo']),
      usageLimit: _asInt(json['usageLimit']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'description': description,
      'discountType': discountType,
      'discountValue': discountValue,
      'maxDiscountAmount': maxDiscountAmount,
      'minOrderAmount': minOrderAmount,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'active': active,
      'validFrom': validFrom,
      'validTo': validTo,
      'usageLimit': usageLimit,
    };
  }

  @override
  List<Object?> get props => [
    id,
    code,
    description,
    discountType,
    discountValue,
    maxDiscountAmount,
    minOrderAmount,
    restaurantId,
    restaurantName,
    active,
    validFrom,
    validTo,
    usageLimit,
  ];
}

class CartItemModel extends Equatable {
  const CartItemModel({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.lineTotal,
  });

  final String id;
  final String menuItemId;
  final String name;
  final double price;
  final int quantity;
  final double lineTotal;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: _asString(json['id']),
      menuItemId: _asString(json['menuItemId']),
      name: _asString(json['name']),
      price: _asDouble(json['price']),
      quantity: _asInt(json['quantity'], fallback: 1),
      lineTotal: _asDouble(json['lineTotal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menuItemId': menuItemId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'lineTotal': lineTotal,
    };
  }

  CartItemModel copyWith({
    String? id,
    String? menuItemId,
    String? name,
    double? price,
    int? quantity,
    double? lineTotal,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      menuItemId: menuItemId ?? this.menuItemId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      lineTotal: lineTotal ?? this.lineTotal,
    );
  }

  @override
  List<Object?> get props => [id, menuItemId, name, price, quantity, lineTotal];
}

class CartModel extends Equatable {
  const CartModel({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.subtotal,
  });

  final String id;
  final String restaurantId;
  final String restaurantName;
  final List<CartItemModel> items;
  final double subtotal;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? <dynamic>[])
        .map(
          (item) =>
              CartItemModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    return CartModel(
      id: _asString(json['id']),
      restaurantId: _asString(json['restaurantId']),
      restaurantName: _asString(json['restaurantName']),
      items: items,
      subtotal: _asDouble(json['subtotal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
    };
  }

  const CartModel.empty()
    : id = '',
      restaurantId = '',
      restaurantName = '',
      items = const [],
      subtotal = 0;

  bool get isEmpty => items.isEmpty;

  CartModel copyWith({
    String? id,
    String? restaurantId,
    String? restaurantName,
    List<CartItemModel>? items,
    double? subtotal,
  }) {
    return CartModel(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  List<Object?> get props => [
    id,
    restaurantId,
    restaurantName,
    items,
    subtotal,
  ];
}

class AddressModel extends Equatable {
  const AddressModel({
    required this.id,
    required this.title,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.defaultAddress,
  });

  final String id;
  final String title;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final bool defaultAddress;

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: _asString(json['id']),
      title: _asString(json['title']),
      addressLine1: _asString(json['addressLine1']),
      addressLine2: _asString(json['addressLine2']),
      city: _asString(json['city']),
      state: _asString(json['state']),
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      defaultAddress: _asBool(json['defaultAddress'], fallback: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'state': state,
      'latitude': latitude,
      'longitude': longitude,
      'defaultAddress': defaultAddress,
    };
  }

  @override
  List<Object?> get props => [
    id,
    title,
    addressLine1,
    addressLine2,
    city,
    state,
    latitude,
    longitude,
    defaultAddress,
  ];
}

class OrderItemModel extends Equatable {
  const OrderItemModel({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.lineTotal,
  });

  final String id;
  final String menuItemId;
  final String name;
  final double price;
  final int quantity;
  final double lineTotal;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: _asString(json['id']),
      menuItemId: _asString(json['menuItemId']),
      name: _asString(json['name']),
      price: _asDouble(json['price']),
      quantity: _asInt(json['quantity']),
      lineTotal: _asDouble(json['lineTotal']),
    );
  }

  @override
  List<Object?> get props => [id, menuItemId, name, price, quantity, lineTotal];
}

class OrderModel extends Equatable {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    required this.restaurantId,
    required this.restaurantName,
    required this.deliveryPartnerId,
    required this.deliveryPartnerName,
    required this.addressId,
    required this.status,
    required this.subtotal,
    required this.deliveryCharge,
    required this.deliveryTipAmount,
    required this.tax,
    required this.discountAmount,
    required this.couponCode,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.notes,
    required this.items,
    required this.restaurantPayoutAmount,
    required this.platformCommissionAmount,
    required this.deliveryPartnerEarningAmount,
    required this.deliveryPartnerTipAmount,
    required this.deliveryPartnerPayoutAmount,
    required this.deliveryPayoutStatus,
    required this.deliveryPayoutFailureReason,
    required this.deliveryPartnerRazorpayTransferId,
    required this.refundStatus,
    required this.refundReason,
    this.razorpayCheckout,
  });

  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String restaurantId;
  final String restaurantName;
  final String deliveryPartnerId;
  final String deliveryPartnerName;
  final String addressId;
  final String status;
  final double subtotal;
  final double deliveryCharge;
  final double deliveryTipAmount;
  final double tax;
  final double discountAmount;
  final String couponCode;
  final double total;
  final String paymentMethod;
  final String paymentStatus;
  final String notes;
  final List<OrderItemModel> items;
  final double restaurantPayoutAmount;
  final double platformCommissionAmount;
  final double deliveryPartnerEarningAmount;
  final double deliveryPartnerTipAmount;
  final double deliveryPartnerPayoutAmount;
  final String deliveryPayoutStatus;
  final String deliveryPayoutFailureReason;
  final String deliveryPartnerRazorpayTransferId;
  final String refundStatus;
  final String refundReason;
  final RazorpayCheckoutModel? razorpayCheckout;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? <dynamic>[])
        .map(
          (item) =>
              OrderItemModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    return OrderModel(
      id: _asString(json['id']),
      orderNumber: _asString(json['orderNumber']),
      customerId: _asString(json['customerId']),
      customerName: _asString(json['customerName']),
      restaurantId: _asString(json['restaurantId']),
      restaurantName: _asString(json['restaurantName']),
      deliveryPartnerId: _asString(json['deliveryPartnerId']),
      deliveryPartnerName: _asString(json['deliveryPartnerName']),
      addressId: _asString(json['addressId']),
      status: _asString(json['status']),
      subtotal: _asDouble(json['subtotal']),
      deliveryCharge: _asDouble(json['deliveryCharge']),
      deliveryTipAmount: _asDouble(json['deliveryTipAmount']),
      tax: _asDouble(json['tax']),
      discountAmount: _asDouble(json['discountAmount']),
      couponCode: _asString(json['couponCode']),
      total: _asDouble(json['total']),
      paymentMethod: _asString(json['paymentMethod']),
      paymentStatus: _asString(json['paymentStatus']),
      notes: _asString(json['notes']),
      items: items,
      restaurantPayoutAmount: _asDouble(json['restaurantPayoutAmount']),
      platformCommissionAmount: _asDouble(json['platformCommissionAmount']),
      deliveryPartnerEarningAmount: _asDouble(
        json['deliveryPartnerEarningAmount'],
        fallback: _asDouble(json['deliveryCharge']),
      ),
      deliveryPartnerTipAmount: _asDouble(json['deliveryPartnerTipAmount']),
      deliveryPartnerPayoutAmount: _asDouble(
        json['deliveryPartnerPayoutAmount'],
        fallback: _asDouble(json['deliveryPartnerEarningAmount']),
      ),
      deliveryPayoutStatus: _asString(json['deliveryPayoutStatus']),
      deliveryPayoutFailureReason: _asString(
        json['deliveryPayoutFailureReason'],
      ),
      deliveryPartnerRazorpayTransferId: _asString(
        json['deliveryPartnerRazorpayTransferId'],
      ),
      refundStatus: _asString(json['refundStatus']),
      refundReason: _asString(json['refundReason']),
      razorpayCheckout: json['razorpayCheckout'] is Map
          ? RazorpayCheckoutModel.fromJson(
              Map<String, dynamic>.from(json['razorpayCheckout'] as Map),
            )
          : null,
    );
  }

  OrderModel copyWithRazorpay(RazorpayCheckoutModel checkout) {
    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      customerId: customerId,
      customerName: customerName,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      deliveryPartnerId: deliveryPartnerId,
      deliveryPartnerName: deliveryPartnerName,
      addressId: addressId,
      status: status,
      subtotal: subtotal,
      deliveryCharge: deliveryCharge,
      deliveryTipAmount: deliveryTipAmount,
      tax: tax,
      discountAmount: discountAmount,
      couponCode: couponCode,
      total: total,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      notes: notes,
      items: items,
      restaurantPayoutAmount: restaurantPayoutAmount,
      platformCommissionAmount: platformCommissionAmount,
      deliveryPartnerEarningAmount: deliveryPartnerEarningAmount,
      deliveryPartnerTipAmount: deliveryPartnerTipAmount,
      deliveryPartnerPayoutAmount: deliveryPartnerPayoutAmount,
      deliveryPayoutStatus: deliveryPayoutStatus,
      deliveryPayoutFailureReason: deliveryPayoutFailureReason,
      deliveryPartnerRazorpayTransferId: deliveryPartnerRazorpayTransferId,
      refundStatus: refundStatus,
      refundReason: refundReason,
      razorpayCheckout: checkout,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    customerId,
    customerName,
    restaurantId,
    restaurantName,
    deliveryPartnerId,
    deliveryPartnerName,
    addressId,
    status,
    subtotal,
    deliveryCharge,
    deliveryTipAmount,
    tax,
    discountAmount,
    couponCode,
    total,
    paymentMethod,
    paymentStatus,
    notes,
    items,
    restaurantPayoutAmount,
    platformCommissionAmount,
    deliveryPartnerEarningAmount,
    deliveryPartnerTipAmount,
    deliveryPartnerPayoutAmount,
    deliveryPayoutStatus,
    deliveryPayoutFailureReason,
    deliveryPartnerRazorpayTransferId,
    refundStatus,
    refundReason,
    razorpayCheckout,
  ];
}

class DeliveryDashboardModel extends Equatable {
  const DeliveryDashboardModel({
    required this.activeOrderCount,
    required this.deliveredOrderCount,
    required this.totalEarnings,
    required this.totalTips,
    required this.totalEarningsWithTips,
    required this.activeOrders,
    required this.deliveredOrders,
  });

  const DeliveryDashboardModel.empty()
    : activeOrderCount = 0,
      deliveredOrderCount = 0,
      totalEarnings = 0,
      totalTips = 0,
      totalEarningsWithTips = 0,
      activeOrders = const [],
      deliveredOrders = const [];

  final int activeOrderCount;
  final int deliveredOrderCount;
  final double totalEarnings;
  final double totalTips;
  final double totalEarningsWithTips;
  final List<OrderModel> activeOrders;
  final List<OrderModel> deliveredOrders;

  factory DeliveryDashboardModel.fromJson(Map<String, dynamic> json) {
    return DeliveryDashboardModel(
      activeOrderCount: _asInt(json['activeOrderCount']),
      deliveredOrderCount: _asInt(json['deliveredOrderCount']),
      totalEarnings: _asDouble(json['totalEarnings']),
      totalTips: _asDouble(json['totalTips']),
      totalEarningsWithTips: _asDouble(
        json['totalEarningsWithTips'],
        fallback:
            _asDouble(json['totalEarnings']) + _asDouble(json['totalTips']),
      ),
      activeOrders: _orderList(json['activeOrders']),
      deliveredOrders: _orderList(json['deliveredOrders']),
    );
  }

  @override
  List<Object?> get props => [
    activeOrderCount,
    deliveredOrderCount,
    totalEarnings,
    totalTips,
    totalEarningsWithTips,
    activeOrders,
    deliveredOrders,
  ];
}

class NotificationModel extends Equatable {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    required this.type,
    required this.targetType,
    required this.targetId,
    required this.route,
  });

  final String id;
  final String title;
  final String message;
  final bool read;
  final String type;
  final String targetType;
  final String targetId;
  final String route;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _asString(json['id']),
      title: _asString(json['title']),
      message: _asString(json['message']),
      read: _asBool(json['read'], fallback: false),
      type: _asString(json['type']),
      targetType: _asString(json['targetType']),
      targetId: _asString(json['targetId']),
      route: _asString(json['route']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    message,
    read,
    type,
    targetType,
    targetId,
    route,
  ];
}

class GuestCheckoutResult extends Equatable {
  const GuestCheckoutResult({
    required this.order,
    required this.session,
    required this.phoneVerified,
  });

  final OrderModel order;
  final AuthSession session;
  final bool phoneVerified;

  factory GuestCheckoutResult.fromJson(Map<String, dynamic> json) {
    return GuestCheckoutResult(
      order: OrderModel.fromJson(
        Map<String, dynamic>.from(json['order'] as Map? ?? const {}),
      ),
      session: AuthSession.fromJson(
        Map<String, dynamic>.from(json['auth'] as Map? ?? const {}),
      ),
      phoneVerified: _asBool(json['phoneVerified'], fallback: false),
    );
  }

  @override
  List<Object?> get props => [order, session, phoneVerified];
}

String _asString(Object? value, {String fallback = ''}) =>
    value?.toString() ?? fallback;

double _asDouble(Object? value, {double fallback = 0}) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

int _asInt(Object? value, {int fallback = 0}) {
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

bool _asBool(Object? value, {bool fallback = false}) {
  if (value is bool) {
    return value;
  }
  if (value is String) {
    return value.toLowerCase() == 'true';
  }
  return fallback;
}

List<OrderModel> _orderList(Object? value) {
  final list = value as List<dynamic>? ?? <dynamic>[];
  return list
      .map(
        (item) => OrderModel.fromJson(Map<String, dynamic>.from(item as Map)),
      )
      .toList();
}
