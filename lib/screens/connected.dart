import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'settings.dart';
import 'edit_profile.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

// Import for speech recognition

const String baseUrl = 'http://172.27.160.1:5000';

class Connected extends StatefulWidget {
  const Connected({super.key});

  @override
  _ConnectedState createState() => _ConnectedState();
}

class _ConnectedState extends State<Connected> {
  int _currentQuestionIndex = 0;
  String _generatedText = "";
  List<Map<String, String>> _questions = [];
  bool _isFirstSend = true; // Track first NAO message
  final TextEditingController _textController = TextEditingController();

  // Speech recognition properties
  stt.SpeechToText? _speech;
  bool _isListening = false;
  String _recognizedText = "Press the button and start speaking";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _checkConnection();
    _loadQuestions();
  }

  // Safe question access (prevents crashes)
  Map<String, String>? get currentQuestion {
    if (_questions.isEmpty) return null;
    if (_currentQuestionIndex >= _questions.length) return null;
    return _questions[_currentQuestionIndex];
  }

  // Start listening to speech
  void _startListening() async {
    bool available = await _speech!.initialize(
      onStatus: (status) => print('Speech status: $status'),
      onError: (error) => print('Speech error: $error'),
    );

    if (available) {
      setState(() => _isListening = true);

      _speech!.listen(
        onResult: (result) {
          setState(() {
            _recognizedText = result.recognizedWords;

            if (_recognizedText.isNotEmpty &&
            result.finalResult &&
            currentQuestion != null) {
              _registerAnswer(_recognizedText);
            }
          });
        },
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 5),
        localeId: 'en_US',

        //NEW WAY (replaces partialResults)
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.confirmation,
        ),
      );
    } else {
      setState(() => _isListening = false);
    }
  }

  void _stopListening() {
    setState(() => _isListening = false);
    _speech!.stop();
  }

  // Check NAO connection
  Future<void> _checkConnection() async {
    try {
      await http.get(Uri.parse('$baseUrl/check_connection'));
    } catch (e) {
      _showErrorDialog('Connection error: $e');
    }
  }

  // Load questions from JSON
  Future<void> _loadQuestions() async {
    try {
      String data = await rootBundle.loadString('assets/questions.json');
      final jsonResult = json.decode(data);

      setState(() {
        if (jsonResult['questions'] != null) {
          _questions = (jsonResult['questions'] as List)
              .map((q) => {
                    "question": q['question'].toString(),
                    "answer": q['answer'].toString(),
                  })
              .toList();
        }

        if (_questions.isNotEmpty) {
          _generatedText =
              "1. Question:\n${_questions[0]['question']}\n\nRéponse:\n${_questions[0]['answer']}";
        }
      });
    } catch (e) {
      _showErrorDialog("Failed to load questions.");
    }
  }

  // Register spoken answer
  void _registerAnswer(String userAnswer) {
    final correctAnswer = currentQuestion?['answer'];
    if (correctAnswer == null) return;

    if (userAnswer.toLowerCase().trim() ==
        correctAnswer.toLowerCase().trim()) {
      print("Correct answer");
    } else {
      print("Incorrect answer");
    }
  }

  // Send questions to NAO
  Future<void> _sendQuestionsToNao() async {
    try {
      if (_isFirstSend) {
        await http.post(
          Uri.parse('$baseUrl/send_text'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "text": "Temps de faire un petit quiz. Jouer avec moi, les amis"
          }),
        );

        _isFirstSend = false;
        await Future.delayed(const Duration(seconds: 3));
      }

      if (currentQuestion == null) return;

      await http.post(
        Uri.parse('$baseUrl/send_text'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": currentQuestion!['question']}),
      );
    } catch (e) {
      _showErrorDialog('Connection error: $e');
    }
  }

  // Send custom text to NAO
  Future<void> _sendTextToNao() async {
    try {
      await http.post(
        Uri.parse('$baseUrl/send_text'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": _textController.text}),
      );
    } catch (e) {
      _showErrorDialog('Connection error: $e');
    }
  }

  // Error popup
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                const SizedBox(height: 74),

                // Header buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: SvgPicture.asset(
                        'assets/vectors/user_square_1_x2.svg',
                        width: 40,
                        height: 40,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const EditProfile()),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white),
                      iconSize: 40,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const Settings()),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // NAO card
                ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 305,
                    height: 313,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFE9CEDB), Color(0xFFE6F7FF)],
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          "Bonjour. Je suis NAO!",
                          style: GoogleFonts.alatsi(fontSize: 20),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: Image.asset(
                            'assets/images/nao_turned_on_1.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Text input
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "Entrez votre texte...",
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _sendTextToNao,
                  child: const Text("ENVOI"),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed:
                      _isListening ? _stopListening : _startListening,
                  child: Text(
                      _isListening ? "Stop Listening" : "Start Listening"),
                ),

                const SizedBox(height: 30),

                // Questions section
                Text(
                  "Questions",
                  style: GoogleFonts.alatsi(fontSize: 20),
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _generatedText.isNotEmpty
                        ? _generatedText
                        : "Aucune questions.",
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _currentQuestionIndex > 0
                            ? () {
                                setState(() => _currentQuestionIndex--);
                              }
                            : null,
                        child: const Text("Avant"),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentQuestionIndex <
                              _questions.length - 1) {
                            setState(() => _currentQuestionIndex++);
                          }
                        },
                        child: const Text("Prochain"),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _sendQuestionsToNao,
                  child: const Text("ENVOI"),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}