import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart_store/features/coupon/domain/models/coupon_body_model.dart';

void main() {
  test('reads decimals, strings and missing fields without crashing', () {
    final c = CouponBodyModel.fromJson({
      'id': 3, 'code': 'WELCOME', 'discount': 10.0, 'min_purchase': '150.00', 'max_discount': 99.5,
      'limit': '2', 'status': 1, 'customer_id': null, 'discount_type': 'percent',
    });
    expect(c.discountText, '10');
    expect(c.minPurchaseText, '150');
    expect(c.maxDiscountText, '99.5');
    expect(c.limit, 2);
    expect(c.customerId, isNull);
  });
}
