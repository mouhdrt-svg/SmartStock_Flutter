// lib/screens/ai_chat_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage>
    with SingleTickerProviderStateMixin {
  // ─── Chat ───────────────────────────────────────────────────────────────────
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      "role": "ai",
      "text":
      "Bonjour ! Je suis votre assistant intelligent (propulsé par Gemini 2.5 Flash), expert en systèmes ERP. "
          "Je peux analyser des images, des vidéos et des rapports métier.\n\n"
          "⚙️ Commencez par saisir votre clé API Gemini en appuyant sur l'icône 🔑 en haut à droite. 📊📋",
      "hasMedia": false,
    },
  ];

  GenerativeModel? _model;
  ChatSession? _chat;
  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedFile;
  String? _selectedFileType;

  final String _erpSystemInstruction =
      "Vous êtes un expert en systèmes ERP (Enterprise Resource Planning), en analyse de données et en processus métier. "
      "Lors de l'analyse de fichiers, concentrez-vous sur l'extraction des données clés, l'identification des incohérences "
      "et la suggestion d'améliorations dans les workflows ou les rapports financiers. "
      "Répondez en français professionnel et formel.";

  bool _systemInstructionSent = false;

  // ─── API Key ─────────────────────────────────────────────────────────────────
  final TextEditingController _apiKeyController = TextEditingController();
  bool _isKeyObscured = true;
  bool _showApiKeyBar = false;
  static const String _prefKey = 'gemini_api_key';

  // ─── Animation for expandable bar ────────────────────────────────────────────
  late AnimationController _barAnimController;
  late Animation<double> _barAnimation;

  // ─────────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _barAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _barAnimation = CurvedAnimation(
      parent: _barAnimController,
      curve: Curves.easeInOut,
    );
    _loadAndInitialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    _apiKeyController.dispose();
    _barAnimController.dispose();
    super.dispose();
  }

  // ─── Load key from SharedPreferences then initialize Gemini ──────────────────
  Future<void> _loadAndInitialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString(_prefKey) ?? '';
    if (savedKey.isNotEmpty) {
      _apiKeyController.text = savedKey;
      _initializeGemini(savedKey);
    }
  }

  // ─── Initialize (or re-initialize) Gemini model ──────────────────────────────
  void _initializeGemini(String apiKey) {
    if (apiKey.trim().isEmpty) return;
    try {
      _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey.trim(),
      );
      _chat = _model!.startChat();
      _systemInstructionSent = false; // reset so system prompt is re-sent
      setState(() {});
    } catch (e) {
      debugPrint("Erreur d'initialisation Gemini : $e");
    }
  }

  // ─── Save key and re-initialize ──────────────────────────────────────────────
  Future<void> _saveAndApplyKey() async {
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      _showSnackBar("⚠️ Veuillez saisir une clé API valide.", isError: true);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, key);
    _initializeGemini(key);
    _toggleApiKeyBar(); // collapse bar
    _showSnackBar("✅ Clé API enregistrée et activée avec succès !");
  }

  // ─── Toggle API key bar ───────────────────────────────────────────────────────
  void _toggleApiKeyBar() {
    setState(() {
      _showApiKeyBar = !_showApiKeyBar;
    });
    if (_showApiKeyBar) {
      _barAnimController.forward();
    } else {
      _barAnimController.reverse();
    }
  }

  // ─── SnackBar helper ─────────────────────────────────────────────────────────
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ─── Media pickers ───────────────────────────────────────────────────────────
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

  Future<void> _pickVideo() async {
    final XFile? video = await _imagePicker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 1),
    );
    if (video != null) {
      setState(() {
        _selectedFile = File(video.path);
        _selectedFileType = 'video';
      });
    }
  }

  Future<void> _pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xlsx', 'xls', 'csv', 'json'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _selectedFileType = 'document';
      });
    }
  }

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
                title: const Text('Prendre une photo',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.green),
                title: const Text('Choisir une image',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
              ListTile(
                leading:
                const Icon(Icons.video_library, color: Colors.purple),
                title: const Text('Choisir une vidéo',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickVideo();
                },
              ),
              ListTile(
                leading: const Icon(Icons.insert_drive_file,
                    color: Colors.orange),
                title: const Text('Choisir un fichier',
                    style: TextStyle(color: Colors.white)),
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

  // ─── Send message ────────────────────────────────────────────────────────────
  void _sendMessage() async {
    if (_controller.text.isEmpty && _selectedFile == null) return;

    // Guard: model not initialized
    if (_model == null || _chat == null) {
      _showSnackBar(
        "🔑 Clé API manquante. Appuyez sur l'icône 🔑 en haut pour la configurer.",
        isError: true,
      );
      return;
    }

    final userMessage = _controller.text;
    final fileToSend = _selectedFile;
    final fileType = _selectedFileType;

    setState(() {
      _messages.add({
        "role": "user",
        "text": userMessage.isEmpty ? "📎 Fichier joint" : userMessage,
        "file": fileToSend,
        "fileType": fileType,
        "hasMedia": fileToSend != null,
      });
      _selectedFile = null;
      _selectedFileType = null;
    });

    _controller.clear();
    await _getAIResponse(userMessage, fileToSend, fileType);
  }

  // ─── AI response ─────────────────────────────────────────────────────────────
  Future<void> _getAIResponse(
      String prompt, File? file, String? fileType) async {
    if (_model == null || _chat == null) {
      setState(() {
        _messages.add({
          "role": "ai",
          "text":
          "🛑 Modèle non initialisé. Veuillez configurer votre clé API Gemini.",
          "hasMedia": false,
        });
      });
      return;
    }

    String finalPrompt = prompt;
    if (!_systemInstructionSent) {
      finalPrompt =
      "$_erpSystemInstruction\n\n--- Message de l'utilisateur ---\n$prompt";
      _systemInstructionSent = true;
    }

    setState(() {
      _messages.add({"role": "ai", "text": "...", "hasMedia": false});
    });

    try {
      GenerateContentResponse response;

      if (file != null) {
        final bytes = await file.readAsBytes();

        String mimeType = 'application/octet-stream';
        final extension = p.extension(file.path).toLowerCase();

        if (fileType == 'image') {
          mimeType = (extension == '.png') ? 'image/png' : 'image/jpeg';
        } else if (fileType == 'video') {
          mimeType = 'video/mp4';
        } else if (fileType == 'document') {
          switch (extension) {
            case '.pdf':
              mimeType = 'application/pdf';
              break;
            case '.doc':
            case '.docx':
              mimeType =
              'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
              break;
            case '.xlsx':
            case '.xls':
              mimeType =
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
              break;
            case '.txt':
              mimeType = 'text/plain';
              break;
            case '.csv':
              mimeType = 'text/csv';
              break;
            case '.json':
              mimeType = 'application/json';
              break;
            default:
              mimeType = 'application/octet-stream';
          }
        }

        final content = Content.multi([
          TextPart(finalPrompt.isEmpty
              ? "Analysez ce fichier et fournissez un rapport exécutif basé sur votre expertise ERP."
              : finalPrompt),
          DataPart(mimeType, bytes),
        ]);

        response = await _model!.generateContent([content]);
      } else {
        response = await _chat!.sendMessage(Content.text(finalPrompt));
      }

      final responseText =
          response.text ?? "Désolé, je n'ai pas pu obtenir de réponse.";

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

        String errorMessage = "❌ Une erreur de connexion s'est produite.";

        if (e.toString().contains('quota') ||
            e.toString().contains('Quota exceeded')) {
          errorMessage =
          "⚠️ Quota d'utilisation gratuit dépassé !\n\n"
              "💡 Solutions :\n"
              "1️⃣ Patientez un moment et réessayez\n"
              "2️⃣ Obtenez une nouvelle clé API sur :\n"
              "https://aistudio.google.com/apikey";
        } else if (e.toString().contains('API key')) {
          errorMessage =
          "🔑 Clé API invalide.\n"
              "Vérifiez votre clé ou obtenez-en une nouvelle.";
        }

        _messages.add({
          "role": "ai",
          "text": errorMessage,
          "hasMedia": false,
        });
      });
    }
  }

  // ─── BUILD ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        title: const Text(
          "Assistant ERP Intelligent",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF000033),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          // Key status indicator dot
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _model != null
                      ? Colors.greenAccent
                      : Colors.red.shade400,
                ),
              ),
            ),
          ),
          // Toggle API key bar
          IconButton(
            tooltip: 'Configurer la clé API Gemini',
            icon: Icon(
              Icons.vpn_key_outlined,
              color: _model != null
                  ? Colors.greenAccent.shade200
                  : Colors.orange.shade300,
            ),
            onPressed: _toggleApiKeyBar,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Expandable API Key Bar ────────────────────────────────────────
          SizeTransition(
            sizeFactor: _barAnimation,
            axisAlignment: -1,
            child: _buildApiKeyBar(),
          ),

          // ── Messages ─────────────────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16.0, vertical: 8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message =
                _messages[_messages.length - 1 - index];
                return _buildMessageBubble(message);
              },
            ),
          ),

          // ── File preview ─────────────────────────────────────────────────
          if (_selectedFile != null) _buildFilePreview(),

          // ── Input bar ────────────────────────────────────────────────────
          _buildInputBar(),
        ],
      ),
    );
  }

  // ─── API Key expandable bar ───────────────────────────────────────────────────
  Widget _buildApiKeyBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1628),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.08),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Row(
            children: [
              const Icon(Icons.vpn_key_outlined,
                  size: 14, color: Color(0xFF90CAF9)),
              const SizedBox(width: 6),
              Text(
                'Clé API Gemini',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade200,
                  letterSpacing: 0.4,
                ),
              ),
              const Spacer(),
              // Status chip
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _model != null
                      ? Colors.green.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _model != null
                        ? Colors.greenAccent.withOpacity(0.4)
                        : Colors.red.withOpacity(0.4),
                  ),
                ),
                child: Text(
                  _model != null ? '● Connecté' : '● Non configuré',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _model != null
                        ? Colors.greenAccent.shade400
                        : Colors.red.shade300,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Input row
          Row(
            children: [
              // Text field
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _apiKeyController.text.isNotEmpty
                          ? const Color(0xFF2196F3).withOpacity(0.5)
                          : Colors.white.withOpacity(0.12),
                      width: 1.2,
                    ),
                  ),
                  child: TextField(
                    controller: _apiKeyController,
                    obscureText: _isKeyObscured,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      letterSpacing: 1.1,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'AIza••••••••••••••••••••••••••••••••••',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.2),
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.vpn_key_outlined,
                        color: Color(0xFF90CAF9),
                        size: 18,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isKeyObscured
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.white38,
                          size: 18,
                        ),
                        tooltip: _isKeyObscured
                            ? 'Afficher la clé'
                            : 'Masquer la clé',
                        onPressed: () {
                          setState(() {
                            _isKeyObscured = !_isKeyObscured;
                          });
                        },
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Save button
              ElevatedButton.icon(
                onPressed: _saveAndApplyKey,
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text(
                  'Enregistrer',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),
          // Hint
          Text(
            'Obtenez votre clé sur : aistudio.google.com/apikey',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.25),
            ),
          ),
        ],
      ),
    );
  }

  // ─── File preview ─────────────────────────────────────────────────────────────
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

  // ─── Input bar ────────────────────────────────────────────────────────────────
  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attach_file, color: Colors.white70),
            onPressed: _showMediaOptions,
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              maxLines: null,
              decoration: InputDecoration(
                hintText: "Écrivez votre message ou joignez un fichier...",
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.grey.shade800,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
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

  // ─── Message bubble ───────────────────────────────────────────────────────────
  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['role'] == 'user';
    final text = message['text'] as String;
    final hasMedia = message['hasMedia'] == true;
    final file = message['file'] as File?;

    return Align(
      alignment:
      isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin:
        const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? Colors.blue.shade700
              : Colors.grey.shade700,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser
                ? const Radius.circular(16)
                : const Radius.circular(4),
            bottomRight: isUser
                ? const Radius.circular(4)
                : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasMedia &&
                file != null &&
                message['fileType'] == 'image')
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            if (hasMedia &&
                file != null &&
                message['fileType'] == 'image')
              const SizedBox(height: 8),
            Text(
              text,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}