import 'package:flutter/material.dart';
import 'package:popover/popover.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: SpeechToTextPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SpeechToTextPage extends StatefulWidget {
  const SpeechToTextPage({super.key});

  @override
  State<SpeechToTextPage> createState() => _SpeechToTextPageState();
}

class _SpeechToTextPageState extends State<SpeechToTextPage> {
  String _text = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Speech to Text')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _text,
            style: const TextStyle(fontSize: 20),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      floatingActionButton: FBtn()
    );
  }
}

class FBtn extends StatelessWidget {
  const FBtn({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(onPressed: () {
      showPopover(
        context: context,
        bodyBuilder: (context) => Btn(),
        onPop: () => print('Popover was popped!'),
        direction: PopoverDirection.bottom,
        backgroundColor: Colors.white,
        width: 200,
        height: 150,
        arrowHeight: 15,
        arrowWidth: 30,
      );
    },
      child: Icon(Icons.mic),);
  }
}


class Btn extends StatefulWidget {
  const Btn({super.key});

  @override
  State<Btn> createState() => _BtnState();
}

class _BtnState extends State<Btn> {
  @override
  void initState() {
    // TODO: implement initState
    _toggleListening();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 150,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _text,
            style: const TextStyle(fontSize: 20),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  String _text = 'Tap the mic to speak';

  Future<void> _initSpeech() async {
    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
      if (!status.isGranted) {
        setState(() {
          _text = 'Microphone permission denied';
        });
        return;
      }
    }

    await _speech.initialize();
  }

  void _startListening() async {
    await _initSpeech();

    if (!_speech.isAvailable) return;

    setState(() {
      _isListening = true;
      _text = 'Listening...';
    });

    _speech.listen(
      onResult: (result) {
        setState(() {
          _text = result.recognizedWords;
          if(result.finalResult){
            _isListening = false;
            Navigator.pop(context);
          }
        });
      },
      listenMode: ListenMode.confirmation,
      partialResults: true,
    );
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _toggleListening() {
    if (_isListening) {
      _stopListening();
    } else {
      _startListening();
    }
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

}
