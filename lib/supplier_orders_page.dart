
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupplierOrdersPage extends StatefulWidget {
  final String language;

  const SupplierOrdersPage({
    super.key,
    required this.language,
  });

  @override
  State<SupplierOrdersPage> createState() =>
      _SupplierOrdersPageState();
}

class _SupplierOrdersPageState
    extends State<SupplierOrdersPage> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> orders = [];
  bool isLoading = true;

  String getText(String ku, String ar, String en) {
    if (widget.language == 'ar') return ar;
    if (widget.language == 'en') return en;
    return ku;
  }

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    setState(() => isLoading = true);

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please login again');
      }

      final company = await supabase
          .from('companies')
          .select('id')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (company == null) {
        throw Exception('Company not found');
      }

      final data = await supabase
          .from('orders')
          .select('*, products(name_ku, name_ar, name_en, unit)')
          .eq('company_id', company['id'])
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        orders = List<Map<String, dynamic>>.from(data);
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  String productName(Map<String, dynamic> order) {
    final product = order['products'];

    if (product == null) {
      return getText(
        'بەرهەمی نەدۆزرایەوە',
        'المنتج غير موجود',
        'Product not found',
      );
    }

    if (widget.language == 'ar') {
      return (product['name_ar'] ?? '').toString();
    }

    if (widget.language == 'en') {
      return (product['name_en'] ?? '').toString();
    }

    return (product['name_ku'] ?? '').toString();
  }

  String statusName(String status) {
    switch (status) {
      case 'new':
        return getText('نوێ', 'جديد', 'New');
      case 'accepted':
        return getText('پەسەندکراوە', 'مقبول', 'Accepted');
      case 'delivered':
        return getText('گەیەنراوە', 'تم التوصيل', 'Delivered');
      case 'cancelled':
        return getText('هەڵوەشێنراوە', 'ملغي', 'Cancelled');
      default:
        return status;
    }
  }

  Future<void> updateStatus(
    Map<String, dynamic> order,
    String status,
  ) async {
    try {
      await supabase
          .from('orders')
          .update({'status': status})
          .eq('id', order['id']);

      await loadOrders();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              getText(
                'دۆخی داواکاری نوێکرایەوە',
                'تم تحديث حالة الطلب',
                'Order status updated',
              ),
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  Widget orderCard(Map<String, dynamic> order) {
    final status = (order['status'] ?? 'new').toString();
    final quantity =
        double.tryParse(order['quantity'].toString()) ?? 0;
    final price =
        double.tryParse(order['unit_price']?.toString() ?? '') ?? 0;

    final total = quantity * price;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              productName(order),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${getText('کڕیار', 'الزبون', 'Customer')}: ${order['customer_name']}',
            ),
            Text(
              '${getText('مۆبایل', 'الهاتف', 'Phone')}: ${order['customer_phone']}',
            ),
            Text(
              '${getText('بڕ', 'الكمية', 'Quantity')}: $quantity',
            ),
            Text(
              '${getText('نرخی یەکە', 'سعر الوحدة', 'Unit price')}: $price',
            ),
            const SizedBox(height: 6),
            Text(
              '${getText('کۆی گشتی', 'المجموع', 'Total')}: ${total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
                fontSize: 16,
              ),
            ),
            if ((order['address'] ?? '').toString().isNotEmpty)
              Text(
                '${getText('ناونیشان', 'العنوان', 'Address')}: ${order['address']}',
              ),
            if ((order['location_link'] ?? '').toString().isNotEmpty)
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.location_on),
                label: Text(
                  getText(
                    'بەستەری شوێن',
                    'رابط الموقع',
                    'Location link',
                  ),
                ),
              ),
            const Divider(height: 24),
            Text(
              '${getText('دۆخ', 'الحالة', 'Status')}: ${statusName(status)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: status,
              decoration: InputDecoration(
                labelText: getText(
                  'گۆڕینی دۆخی داواکاری',
                  'تغيير حالة الطلب',
                  'Change order status',
                ),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'new',
                  child: Text(statusName('new')),
                ),
                DropdownMenuItem(
                  value: 'accepted',
                  child: Text(statusName('accepted')),
                ),
                DropdownMenuItem(
                  value: 'delivered',
                  child: Text(statusName('delivered')),
                ),
                DropdownMenuItem(
                  value: 'cancelled',
                  child: Text(statusName('cancelled')),
                ),
              ],
              onChanged: (value) {
                if (value != null && value != status) {
                  updateStatus(order, value);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          getText('داواکارییەکان', 'الطلبات', 'Orders'),
        ),
        actions: [
          IconButton(
            onPressed: loadOrders,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? Center(
                  child: Text(
                    getText(
                      'هێشتا هیچ داواکارییەک نییە',
                      'لا توجد طلبات بعد',
                      'No orders yet',
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: orders.length,
                    itemBuilder: (context, index) =>
                        orderCard(orders[index]),
                  ),
                ),
    );
  }
}
