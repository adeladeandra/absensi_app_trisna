import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Absensi',
      debugShowCheckedModeBanner: false,
      home: const AbsensiPage(),
    );
  }
}

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _kelasController = TextEditingController();
  final TextEditingController _deviceController = TextEditingController();

  String? _jenisKelamin;
  String _resultText = '';

  final int _nimMin = 2301010063;
  final int _nimMax = 2301010087;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _resultText = 'Absensi gagal';
      });
      return;
    }

    final uri = Uri.parse(
        'https://absensi-mobile.primakarauniversity.ac.id/api/absensi');

    final body = {
      "nama": _namaController.text.trim(),
      "kelas": _kelasController.text.trim(),
      "nim": _nimController.text.trim(),
      "jenis_kelamin": _jenisKelamin ?? '',
      "device": _deviceController.text.trim(),
    };

    final curlData = jsonEncode(body);

    final curlCommand = '''
curl -X POST https://absensi-mobile.primakarauniversity.ac.id/api/absensi \\
-H "Content-Type: application/json" \\
-d '$curlData'
''';

    print("========= CURL REQUEST =========");
    print(curlCommand);
    print("================================");

    try {
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      print('======== API RESPONSE ========');
      print('STATUS CODE : ${response.statusCode}');
      print('RESPONSE BODY : ${response.body}');
      print('================================');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'success') {
          setState(() {
            _resultText = 'Absensi berhasil';
          });
        } else {
          setState(() {
            _resultText = 'Absensi gagal';
          });
        }
      } else {
        setState(() {
          _resultText = 'Absensi gagal';
        });
      }
    } catch (e) {
      print('======== ERROR SAAT KIRIM ========');
      print('Error: $e');
      print('==================================');

      setState(() {
        _resultText = 'Absensi gagal';
      });
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kelasController.dispose();
    _deviceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD9ECFF),  // 💙 biru muda soft
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5FF),  // 💙 biru lebih terang
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 6,
                  offset: Offset(0, 3),
                  color: Colors.black26,
                )
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'FORM ABSENSI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama*',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _nimController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'NIM*',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'NIM wajib diisi';
                      }
                      final parsed = int.tryParse(value.trim());
                      if (parsed == null) {
                        return 'NIM harus berupa angka';
                      }
                      if (parsed < _nimMin || parsed > _nimMax) {
                        return 'NIM harus antara $_nimMin dan $_nimMax';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _kelasController,
                    decoration: const InputDecoration(
                      labelText: 'Kelas*',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Kelas wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _jenisKelamin,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Kelamin*',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Laki-Laki',
                        child: Text('Laki-Laki'),
                      ),
                      DropdownMenuItem(
                        value: 'Perempuan',
                        child: Text('Perempuan'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _jenisKelamin = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Jenis kelamin wajib dipilih';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _deviceController,
                    decoration: const InputDecoration(
                      labelText: 'Device*',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Device wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9900),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Submit',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (_resultText.isNotEmpty)
                    Text(
                      _resultText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _resultText == 'Absensi berhasil'
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
