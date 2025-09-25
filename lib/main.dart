
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SaeedDoorApp());

class SaeedDoorApp extends StatelessWidget {
  const SaeedDoorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saeed Door',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        primaryColor: Colors.blueAccent,
        elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontSize: 18),
        )),
      ),
      home: const ControlPage(),
      localizationsDelegates: const [],
      supportedLocales: const [Locale('fa', '')],
    );
  }
}

class ControlPage extends StatefulWidget {
  const ControlPage({Key? key}) : super(key: key);

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  String ip = '192.168.4.1';
  String port = '';
  String lampTimerDefault = '60';
  bool busy = false;
  String lastResponse = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      ip = prefs.getString('serverIP') ?? ip;
      port = prefs.getString('serverPort') ?? port;
      lampTimerDefault = prefs.getString('lampTimer') ?? lampTimerDefault;
    });
  }

  String _baseUrl() {
    if (port.trim().isEmpty) return 'http://$ip';
    return 'http://$ip:$port';
  }

  Future<void> sendCommand(String endpoint) async {
    final url = Uri.parse('${_baseUrl()}/$endpoint');
    setState(() { busy = true; lastResponse = ''; });
    try {
      final res = await http.get(url).timeout(const Duration(seconds: 6));
      setState(() { lastResponse = 'وضعیت: ${res.statusCode} - ${res.body}'; });
    } catch (e) {
      setState(() { lastResponse = 'خطا: $e'; });
    } finally {
      setState(() { busy = false; });
    }
  }

  Future<void> onLampPressed() async {
    final t = lampTimerDefault;
    await sendCommand('lamp?time=$t');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(
        title: const Text('Saeed Door — کنترل درب و چراغ'),
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()));
            await _loadSettings();
          })
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.asset('assets/door_icon.png', width: 96, height: 96),
            const SizedBox(height: 12),
            Text('آی‌پی سرور: ${_baseUrl()}', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.door_front_door),
              label: const Text('بازکردن درب ۱'),
              onPressed: busy ? null : () => sendCommand('door1/open'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.door_back),
              label: const Text('بازکردن درب ۲'),
              onPressed: busy ? null : () => sendCommand('door2/open'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'تایمر چراغ (ثانیه)', hintText: lampTimerDefault),
                onChanged: (v) { lampTimerDefault = v; },
              )),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.lightbulb),
                label: const Text('چراغ'),
                onPressed: busy ? null : onLampPressed,
              )
            ]),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.list),
              label: const Text('نمایش کارت‌ها (UIDs)'),
              onPressed: busy ? null : () => sendCommand('uids'),
            ),
            const SizedBox(height: 12),
            if (busy) const CircularProgressIndicator(),
            const SizedBox(height: 8),
            Text(lastResponse, style: const TextStyle(fontSize: 13, color: Colors.black87)),
          ],
        ),
      ),
    ));
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  final _timerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _ipController.text = prefs.getString('serverIP') ?? '192.168.4.1';
    _portController.text = prefs.getString('serverPort') ?? '';
    _timerController.text = prefs.getString('lampTimer') ?? '60';
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('serverIP', _ipController.text.trim());
    await prefs.setString('serverPort', _portController.text.trim());
    await prefs.setString('lampTimer', _timerController.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تنظیمات ذخیره شد')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: Padding(padding: const EdgeInsets.all(12.0), child: Column(children: [
        TextField(controller: _ipController, decoration: const InputDecoration(labelText: 'IP سرور')),
        const SizedBox(height: 8),
        TextField(controller: _portController, decoration: const InputDecoration(labelText: 'پورت (اختیاری)'), keyboardType: TextInputType.number),
        const SizedBox(height: 8),
        TextField(controller: _timerController, decoration: const InputDecoration(labelText: 'تایمر چراغ پیش‌فرض (ثانیه)'), keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _save, child: const Text('ذخیره')),
      ])),
    ));
  }
}
