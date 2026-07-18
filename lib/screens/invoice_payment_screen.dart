import 'package:flutter/material.dart';

class InvoicePaymentScreen extends StatefulWidget {
  final String clientName;
  final String carDetails;
  final String serviceTitle;

  const InvoicePaymentScreen({
    Key? key,
    required this.clientName,
    required this.carDetails,
    required this.serviceTitle,
  }) : super(key: key);

  @override
  State<InvoicePaymentScreen> createState() => _InvoicePaymentScreenState();
}

class _InvoicePaymentScreenState extends State<InvoicePaymentScreen> {
  final _maintenanceCostController = TextEditingController();
  final _sparePartsCostController = TextEditingController();
  String _paymentMethod = 'wallet'; // الافتراضي محافظ إلكترونية

  double get _totalAmount {
    double maint = double.tryParse(_maintenanceCostController.text) ?? 0.0;
    double parts = double.tryParse(_sparePartsCostController.text) ?? 0.0;
    return maint + parts;
  }

  @override
  void dispose() {
    _maintenanceCostController.dispose();
    _sparePartsCostController.dispose();
    super.dispose();
  }

void _submitAndPay() {
    if (_totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء تعبئة تكلفة صالحة للفاتورة'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (_paymentMethod == 'instapay') {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text('دفع عبر InstaPay', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الرجاء إتمام عملية التحويل لعنوان الـ IPA الخاص بالشركة والمبين أدناه:',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 15),
              const Center(
                child: SelectableText(
                  'lakhsly@instapay',
                  style: TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'بعد إتمام التحويل من تطبيق انستا باي، انقر على زر تأكيد أدناه لإغلاق الطلب.',
                style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إرسال إشعار الدفع للتحقق ومراجعة المعاملة'), backgroundColor: Colors.green),
                );
                Navigator.pop(context); // العودة للشاشة السابقة
              },
              child: const Text('تم التحويل وتأكيد الدفع', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      );
    } else {
      // المحافظ الإلكترونية
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('جاري معالجة دفع مبلغ $_totalAmount ج.م عبر المحفظة الإلكترونية...'),
          backgroundColor: Colors.amber,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('فاتورة الخدمة والدفع', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.amber),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة تفاصيل الخدمة والعميل المصممة بلمسة راقية
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text('العميل: ${widget.clientName}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 20),
                  Text('السيارة المسجلة: ${widget.carDetails}', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text('الخدمة المنفذة: ${widget.serviceTitle}', style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text('تفاصيل تكلفة الطلب (بالجنيه المصري):', style: TextStyle(color: Colors.amber, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // حقل تكلفة الصيانة
            TextField(
              controller: _maintenanceCostController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'مصنعية الفني / الصيانة',
                labelStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.engineering, color: Colors.amber),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // حقل تكلفة قطع الغيار
            TextField(
              controller: _sparePartsCostController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'تكلفة قطع الغيار المشتراة (إن وجد)',
                labelStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.settings, color: Colors.amber),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 25),

            // عرض المبلغ الكلي بوضوح
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  const Text('المبلغ الإجمالي المستحق الدفع', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 6),
                  Text(
                    '${_totalAmount.toStringAsFixed(2)} ج.م',
                    style: const TextStyle(color: Colors.green, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text('طريقة دفع العميل المفضلة:', style: TextStyle(color: Colors.amber, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // خيار دفع محفظة إلكترونية
            RadioListTile<String>(
              title: const Text('محافظ إلكترونية (فودافون كاش، اتصالات، أورانج)', style: TextStyle(color: Colors.white)),
              value: 'wallet',
              groupValue: _paymentMethod,
              activeColor: Colors.amber,
              onChanged: (val) => setState(() => _paymentMethod = val!),
            ),
            // خيار إنستاباي
            RadioListTile<String>(
              title: const Text('تطبيق انستا باي InstaPay', style: TextStyle(color: Colors.white)),
              value: 'instapay',
              groupValue: _paymentMethod,
              activeColor: Colors.amber,
              onChanged: (val) => setState(() => _paymentMethod = val!),
            ),
            const SizedBox(height: 30),

            // زر تأكيد الفاتورة والبدء بالدفع
            ElevatedButton(
              onPressed: _submitAndPay,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'تأكيد الفاتورة وبدء عملية الدفع',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}