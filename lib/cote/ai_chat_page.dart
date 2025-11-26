// lib/screens/ai_chat_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

// ⚠️ هام: استبدل هذا المفتاح بمفتاحك الخاص من:
// https://aistudio.google.com/apikey
const String GEMINI_API_KEY = "AIzaSyDneNT-u1l3Ltt-gQKAmWwx9KZxHSOFYrA";

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      "role": "ai",
      "text": "أهلاً بك! أنا مساعدك الذكي (مدعوم بـ Gemini 2.5 Flash). يمكنني تحليل الصور، الفيديو، والملفات. كيف يمكنني مساعدتك؟ 📷🎥📄",
      "hasMedia": false
    },
  ];

  GenerativeModel? _model;
  ChatSession? _chat;
  final ImagePicker _imagePicker = ImagePicker();

  // لحفظ الملف المؤقت المختار
  File? _selectedFile;
  String? _selectedFileType; // 'image', 'video', 'document'

  @override
  void initState() {
    super.initState();
    if (GEMINI_API_KEY.isNotEmpty) {
      try {
        // 🚀 التعديل: استخدام نموذج gemini-2.5-flash لدعم Vision والملفات الأفضل
        _model = GenerativeModel(
          model: 'gemini-2.5-flash',
          apiKey: GEMINI_API_KEY,
        );
        _chat = _model!.startChat();
      } catch (e) {
        print("Error initializing Gemini Model: $e");
      }
    }
  }

  // 📷 اختيار صورة من الكاميرا
  Future<void> _pickImageFromCamera() async {
    final XFile? photo = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (photo != null) {
      setState(() {
        _selectedFile = File(photo.path);
        _selectedFileType = 'image';
      });
    }
  }

  // 🖼️ اختيار صورة من المعرض
  Future<void> _pickImageFromGallery() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _selectedFile = File(image.path);
        _selectedFileType = 'image';
      });
    }
  }

  // 🎥 اختيار فيديو
  Future<void> _pickVideo() async {
    final XFile? video = await _imagePicker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 1), // حد أقصى دقيقة
    );

    if (video != null) {
      setState(() {
        _selectedFile = File(video.path);
        _selectedFileType = 'video';
      });
    }
  }

  // 📄 اختيار ملف (PDF, Word, Excel, etc.)
  Future<void> _pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xlsx', 'xls'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _selectedFileType = 'document';
      });
    }
  }

  // عرض قائمة خيارات الوسائط
  void _showMediaOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E2A38),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: const Text('التقاط صورة', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.green),
                title: const Text('اختيار صورة', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.video_library, color: Colors.purple),
                title: const Text('اختيار فيديو', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickVideo();
                },
              ),
              ListTile(
                leading: const Icon(Icons.insert_drive_file, color: Colors.orange),
                title: const Text('اختيار ملف', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickDocument();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _sendMessage() async {
    if (_controller.text.isEmpty && _selectedFile == null) return;

    final userMessage = _controller.text;
    final fileToSend = _selectedFile;
    final fileType = _selectedFileType;

    setState(() {
      _messages.add({
        "role": "user",
        "text": userMessage.isEmpty ? "📎 ملف مرفق" : userMessage,
        "file": fileToSend,
        "fileType": fileType,
        "hasMedia": fileToSend != null,
      });
      // مسح الحقول
      _selectedFile = null;
      _selectedFileType = null;
    });

    _controller.clear();
    await _getAIResponse(userMessage, fileToSend, fileType);
  }

  // ✅ دالة الـ AI المحسّنة لدعم الوسائط
  Future<void> _getAIResponse(String prompt, File? file, String? fileType) async {
    if (_model == null || _chat == null) {
      setState(() {
        _messages.add({
          "role": "ai",
          "text": "🛑 خطأ في إعداد API",
          "hasMedia": false,
        });
      });
      return;
    }

    setState(() {
      _messages.add({"role": "ai", "text": "...", "hasMedia": false});
    });

    try {
      GenerateContentResponse response;

      if (file != null) {
        // قراءة الملف كـ bytes
        final bytes = await file.readAsBytes();

        // 🛠️ التعديل: تحسين تحديد MIME type للملفات
        String mimeType = 'application/octet-stream'; // الافتراضي
        final path = file.path.toLowerCase();

        if (fileType == 'image') {
          mimeType = path.endsWith('.png') ? 'image/png' : 'image/jpeg';
        } else if (fileType == 'video') {
          mimeType = 'video/mp4'; // تعيين mp4 كنوع افتراضي للفيديو
        } else if (fileType == 'document') {
          if (path.endsWith('.pdf')) {
            mimeType = 'application/pdf';
          } else if (path.endsWith('.doc') || path.endsWith('.docx')) {
            mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
          } else if (path.endsWith('.xlsx') || path.endsWith('.xls')) {
            mimeType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
          } else if (path.endsWith('.txt')) {
            mimeType = 'text/plain';
          }
        }

        // إنشاء محتوى متعدد (نص + ملف)
        final content = Content.multi([
          TextPart(prompt.isEmpty ? "حلل هذا الملف من فضلك" : prompt),
          DataPart(mimeType, bytes),
        ]);

        response = await _model!.generateContent([content]);
      } else {
        // رسالة نصية عادية
        response = await _chat!.sendMessage(Content.text(prompt));
      }

      final responseText = response.text ?? "عذراً، لم أتمكن من الحصول على إجابة.";

      setState(() {
        _messages.removeLast();
        _messages.add({
          "role": "ai",
          "text": responseText,
          "hasMedia": false,
        });
      });
    } catch (e) {
      setState(() {
        _messages.removeLast();

        String errorMessage = "❌ حدث خطأ في الاتصال";

        // التحقق من نوع الخطأ
        if (e.toString().contains('quota') || e.toString().contains('Quota exceeded')) {
          errorMessage = "⚠️ تم تجاوز حد الاستخدام المجاني!\n\n"
              "💡 الحلول:\n"
              "1️⃣ انتظر قليلاً وحاول مرة أخرى\n"
              "2️⃣ احصل على مفتاح API جديد من:\n"
              "https://aistudio.google.com/apikey";
        } else if (e.toString().contains('API key')) {
          errorMessage = "🔑 خطأ في مفتاح API\n"
              "تأكد من صحة المفتاح أو احصل على مفتاح جديد";
        }

        _messages.add({
          "role": "ai",
          "text": errorMessage,
          "hasMedia": false,
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        title: const Text(
          "مساعد الذكاء الاصطناعي",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0D1B2A),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Column(
        children: [
          // منطقة عرض الرسائل
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return _buildMessageBubble(message);
              },
            ),
          ),

          // عرض الملف المختار (قبل الإرسال)
          if (_selectedFile != null) _buildFilePreview(),

          // شريط إدخال النص
          _buildInputBar(),
        ],
      ),
    );
  }

  // عرض معاينة الملف المختار
  Widget _buildFilePreview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // أيقونة حسب نوع الملف
          Icon(
            _selectedFileType == 'image'
                ? Icons.image
                : _selectedFileType == 'video'
                ? Icons.videocam
                : Icons.insert_drive_file,
            color: Colors.white70,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _selectedFile!.path.split('/').last,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () {
              setState(() {
                _selectedFile = null;
                _selectedFileType = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          // زر إضافة ملف
          IconButton(
            icon: const Icon(Icons.attach_file, color: Colors.white70),
            onPressed: _showMediaOptions,
          ),
          // حقل النص
          Expanded(
            child: TextField(
              controller: _controller,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white),
              maxLines: null,
              decoration: InputDecoration(
                hintText: "اكتب رسالتك أو أرفق ملف...",
                hintStyle: TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.grey.shade800,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          // زر الإرسال
          FloatingActionButton(
            onPressed: _sendMessage,
            mini: true,
            backgroundColor: Colors.green.shade400,
            foregroundColor: Colors.white,
            child: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['role'] == 'user';
    final text = message['text'] as String;
    final hasMedia = message['hasMedia'] == true;
    final file = message['file'] as File?;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue.shade700 : Colors.grey.shade700,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(4),
            bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عرض الصورة إذا كانت موجودة
            if (hasMedia && file != null && message['fileType'] == 'image')
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            if (hasMedia && file != null && message['fileType'] == 'image')
              const SizedBox(height: 8),
            // النص
            Text(
              text,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}