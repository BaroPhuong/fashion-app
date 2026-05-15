import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/cart_item_model.dart';
import '../../models/review_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/order_service.dart';
import '../../services/product_service.dart';
import '../../services/user_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../order_success/order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItemModel>? buyNowItems;
  const CheckoutScreen({super.key, this.buyNowItems});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey              = GlobalKey<FormState>();
  final _nameController       = TextEditingController();
  final _phoneController      = TextEditingController();
  final _addressController    = TextEditingController();
  final _couponController     = TextEditingController();
  final _reviewController     = TextEditingController();

  String _selectedPayment  = 'Thanh toán khi nhận hàng';
  bool   _isLoading        = false;
  bool   _isLoadingAddress = true;
  double _discount         = 0;
  double _reviewRating     = 5.0;

  final _orderService   = OrderService();
  final _productService = ProductService();
  final _userService    = UserService();

  List<CartItemModel> get _activeItems {
    return widget.buyNowItems ?? context.read<CartProvider>().items;
  }

  double get _activeTotal {
    return _activeItems.fold(0, (s, i) => s + i.totalPrice);
  }

  final List<String> _paymentMethods = [
    'Thanh toán khi nhận hàng',
    'Thẻ tín dụng / Ghi nợ',
    'Ví MoMo',
    'VNPay',
    'ZaloPay',
  ];

  final Map<String, double> _coupons = {
    'FASHION10': 10,
    'FASHION20': 20,
    'NEWUSER':   15,
  };

  @override
  void initState() {
    super.initState();
    _loadSavedAddress();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _couponController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedAddress() async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      setState(() => _isLoadingAddress = false);
      return;
    }

    final info = await _userService.getShippingInfo(auth.user!.uid);

    if (mounted) {
      setState(() {
        _nameController.text    = info['fullName']    ?? '';
        _phoneController.text   = info['phoneNumber'] ?? '';
        _addressController.text = info['address']     ?? '';
        _isLoadingAddress       = false;
      });
    }
  }

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    if (_coupons.containsKey(code)) {
      setState(() => _discount = _coupons[code]!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Áp dụng mã giảm $_discount%'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã giảm giá không hợp lệ'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final auth = context.read<AuthProvider>();
      final cart = context.read<CartProvider>();

      final shipping       = _activeTotal >= 500000 ? 0.0 : 30000.0;
      final discountAmount = _activeTotal * (_discount / 100);
      final total          = _activeTotal + shipping - discountAmount;

      final fullName    = _nameController.text.trim();
      final phoneNumber = _phoneController.text.trim();
      final address     = _addressController.text.trim();

      final orderId = await _orderService.createOrder(
        userId:          auth.user!.uid,
        items:           _activeItems,
        totalAmount:     total,
        shippingAddress: '$fullName - $phoneNumber - $address',
        paymentMethod:   _selectedPayment,
        couponCode: _couponController.text.isNotEmpty
            ? _couponController.text.trim()
            : null,
        discount: discountAmount,
      );

      if (_reviewController.text.trim().isNotEmpty) {
        for (final item in _activeItems) {
          final review = ReviewModel(
            id:        '',
            userId:    auth.user!.uid,
            userName:  auth.user!.fullName,
            productId: item.product.id,
            rating:    _reviewRating,
            comment:   _reviewController.text.trim(),
            createdAt: DateTime.now(),
          );
          await _productService.addReview(review);
        }
      }

      await _userService.saveShippingInfo(
        uid:         auth.user!.uid,
        fullName:    fullName,
        phoneNumber: phoneNumber,
        address:     address,
      );

      if (widget.buyNowItems == null) {
        cart.clearCart();
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => OrderSuccessScreen(orderId: orderId)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đặt hàng thất bại: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    context.watch<CartProvider>();

    final activeTotal    = _activeTotal;
    final shipping       = activeTotal >= 500000 ? 0.0 : 30000.0;
    final discountAmount = activeTotal * (_discount / 100);
    final total          = activeTotal + shipping - discountAmount;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Thanh toán',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.06), blurRadius: 10),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_shipping_outlined,
                              color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          const Text(
                            'Giao đến địa chỉ',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          if (_addressController.text.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '✓ Đã lưu',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    _isLoadingAddress
                        ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                        : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _AddressField(
                                  controller: _nameController,
                                  label: 'Họ tên',
                                  hint: 'Nguyễn Văn A',
                                  icon: Icons.person_outline,
                                  validator: (v) => v!.isEmpty
                                      ? 'Nhập tên'
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _AddressField(
                                  controller: _phoneController,
                                  label: 'Điện thoại',
                                  hint: '09xxxxxxxx',
                                  icon: Icons.phone_outlined,
                                  keyboard: TextInputType.phone,
                                  validator: (v) => v!.isEmpty
                                      ? 'Nhập SĐT'
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Địa chỉ đầy đủ
                          _AddressField(
                            controller: _addressController,
                            label: 'Số nhà, đường, phường/xã, quận/huyện, tỉnh/thành',
                            hint: 'VD: 123 Nguyễn Trãi, P.Nguyễn Cư Trinh, Q.1, TP.HCM',
                            icon: Icons.location_on_outlined,
                            maxLines: 2,
                            validator: (v) => v!.isEmpty
                                ? 'Nhập địa chỉ'
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── PHƯƠNG THỨC THANH TOÁN ────────────────────
              _Card(
                title: 'Phương thức thanh toán',
                icon: Icons.payment_outlined,
                child: Column(
                  children: _paymentMethods.map((m) {
                    return RadioListTile<String>(
                      value: m,
                      groupValue: _selectedPayment,
                      onChanged: (v) => setState(() => _selectedPayment = v!),
                      title: Text(m, style: const TextStyle(fontSize: 14)),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              _Card(
                title: 'Mã giảm giá',
                icon: Icons.local_offer_outlined,
                child: Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _couponController,
                        label: 'Nhập mã',
                        hint: 'FASHION10',
                        prefixIcon: Icons.confirmation_number_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _applyCoupon,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Áp dụng',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _Card(
                title: 'Đánh giá sản phẩm (tuỳ chọn)',
                icon: Icons.star_outline,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chấm sao',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    RatingBar.builder(
                      initialRating: _reviewRating,
                      minRating: 1,
                      itemSize: 32,
                      itemBuilder: (_, __) =>
                      const Icon(Icons.star, color: Colors.amber),
                      onRatingUpdate: (r) =>
                          setState(() => _reviewRating = r),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _reviewController,
                      label: 'Nhận xét',
                      hint: 'Chia sẻ cảm nhận của bạn về sản phẩm...',
                      prefixIcon: Icons.rate_review_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Đánh giá sẽ được hiển thị trên trang sản phẩm',
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _Card(
                title: 'Tóm tắt đơn hàng',
                icon: Icons.receipt_outlined,
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'Tạm tính (${_activeItems.length} sản phẩm)',
                      value: '${_fmt(activeTotal)}đ',
                    ),
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: 'Phí vận chuyển',
                      value: shipping == 0 ? 'Miễn phí' : '${_fmt(shipping)}đ',
                      valueColor: shipping == 0 ? Colors.green : null,
                    ),
                    if (_discount > 0) ...[
                      const SizedBox(height: 8),
                      _SummaryRow(
                        label: 'Giảm giá ($_discount%)',
                        value: '-${_fmt(discountAmount)}đ',
                        valueColor: Colors.green,
                      ),
                    ],
                    const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider()),
                    _SummaryRow(
                        label: 'Tổng cộng',
                        value: '${_fmt(total)}đ',
                        isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: 'Đặt hàng — ${_fmt(total)}đ',
                onPressed: _isLoading ? null : _placeOrder,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _Card({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.black : Colors.grey[600],
            )),
        Text(value,
            style: TextStyle(
              fontSize: isBold ? 17 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor ??
                  (isBold ? AppColors.primary : Colors.black),
            )),
      ],
    );
  }
}

class _AddressField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final int maxLines;

  const _AddressField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboard,
    this.validator,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      validator: validator,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 12),
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
      ),
    );
  }
}