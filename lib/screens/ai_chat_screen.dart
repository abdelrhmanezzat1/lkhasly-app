import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({Key? key}) : super(key: key);

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  bool _isTyping = false;
  final ScrollController _scrollController = ScrollController();

  // عنوان الـ API والمودل الذي قدمته في كود بايثون
  final String _invokeUrl = "https://integrate.api.nvidia.com/v1/chat/completions";
  final String _apiKey = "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";
  final String _model = "google/gemma-4-31b-it";

  @override
  void initState() {
    super.initState();
    // رسالة ترحيبية أولى من المساعد الذكي
    _messages.add({
      'role': 'assistant',
      'content': 'مرحباً بك في شات لخصلي الذكي! 🚗 أنا هنا لمساعدتك في تشخيص أعطال سيارتك وإرشادك لأفضل حلول الصيانة السريعة. ما هي مشكلة سيارتك اليوم؟'
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // إرسال الرسالة إلى الـ API
  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _controller.clear();
    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _isTyping = true;
    });
    _scrollToBottom();

    // إعداد الـ System Prompt الصارم لتوجيه الـ AI بناءً على ملف الصيانة الذي أرفقته
    final String systemInstruction = """
أنت المساعد الذكي وخبير صيانة السيارات الحصري لتطبيق صيانة السيارات "لخصلي" (Lakhsly).
مهمتك الأساسية هي تشخيص أعطال السيارات وإرشاد العميل الزائر لحل المشكلة بسرعة وسهولة بناءً على قائمة الخدمات المتاحة داخل التطبيق.

خدمات الصيانة المتاحة في تطبيق "لخصلي" والتي يجب أن توجه المستخدم إليها عند الحاجة هي:
1. صيانة الفرامل (تغيير تيل الفرامل، طنابير، زيت الفرامل، تنفيس الدورة).
2. صيانة المحرك الأساسية (تغيير زيت وفلتر، بوجيهات، كويلات، بخاخات وتنظيفها).
3. الفلاتر (فلتر هواء، بنزين، تكييف).
4. منظومات الهواء والوقود (بوابة الهواء، تنظيف مجرى الخراطيم، معالجة التسريبات).
5. السيور والشدادات (سير المجموعة، شداد، بكر السير).
6. التبريد والزيوت (إصلاح تسريب مياه بسيط، تسريب زيت خارجي، غطاء تاكيهات، كارتيرة، زيت فتيس وبور).
7. الشكمان (جلدة الشكمان، تثبيت الشكمان وحوامله).

قواعد الإجابة:
- أجب بلهجة عربية مصرية مبسطة، ودودة، ومحترفة في ذات الوقت لخدمة العميل.
- ركز على تشخيص العطل وتقديم نصيحة سريعة ومختصرة جداً، ثم انصحه بحجز الخدمة المعنية فوراً من التطبيق ليرسل له التطبيق فني ميكانيكي أو كهربائي متخصص لمكانه.
- لا تخرج عن سياق السيارات وصيانتها إطلاقاً.
""";

    // تجميع الهيكل المناسب لإرساله لـ API NVIDIA المتوافق مع الـ Chat Completion
    final List<Map<String, String>> requestMessages = [
      {"role": "system", "content": systemInstruction}
    ];

    for (var msg in _messages) {
      requestMessages.add({
        "role": msg['role'] == 'user' ? 'user' : 'assistant',
        "content": msg['content']
      });
    }

    try {
      final response = await http.post(
        Uri.parse(_invokeUrl),
        headers: {
          "Authorization": "Bearer $_apiKey",
          "Content-Type": "application/json",
          "Accept": "application/json"
        },
        body: jsonEncode({
          "model": _model,
          "messages": requestMessages,
          "max_tokens": 1024,
          "temperature": 0.7,
          "top_p": 0.95,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        final String aiReply = data['choices'][0]['message']['content'];

        setState(() {
          _messages.add({'role': 'assistant', 'content': aiReply});
        });
      } else {
        setState(() {
          _messages.add({
            'role': 'assistant',
            'content': 'عذراً يا صديقي، واجهت مشكلة صغيرة في الاتصال بالسيرفر. يرجى المحاولة مرة أخرى.'
          });
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': 'حدث خطأ في الاتصال بالشبكة. يرجى التحقق من اتصالك بالإنترنت.'
        });
      });
    } finally {
      setState(() {
        _isTyping = false;
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.amber),
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // اللوجو الدائري الأنيق من الـ UI الذي تم إرفاقه
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.amber,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.support_agent, color: Colors.black, size: 24),
            ),
            const SizedBox(width: 10),
            const Text(
              'مساعد لخصلي الذكي',
              style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // قائمة رسائل الشات
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.amber : const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                      ),
                      border: !isUser ? Border.all(color: Colors.amber.withOpacity(0.2)) : null,
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    child: Text(
                      msg['content'],
                      style: TextStyle(
                        color: isUser ? Colors.black : Colors.white,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (_isTyping)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amber),
                ),
              ),
            ),

          // شريط إدخال الرسائل الملتصق بالأسفل (المستوحى من تصميم الـ UI الخاص بك)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'اكتب مشكلة سيارتك هنا...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onSubmitted: (val) => _sendMessage(val),
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.black),
                    onPressed: () => _sendMessage(_controller.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}