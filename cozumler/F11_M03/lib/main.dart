import 'package:flutter/material.dart';

String? validateName(String? input) {
  if ((input ?? '').trim().isEmpty) return 'Adınızı yazın.';
  return null;
}

String? validateAccessCode(String? input) {
  final value = (input ?? '').trim();
  if (value.isEmpty) return 'Kayıt kodunu yazın.';
  if (!RegExp(r'^LAB-[0-9]{3}$').hasMatch(value)) {
    return 'LAB- ve üç rakam kullanın: LAB-204.';
  }
  return null;
}

void main() => runApp(const FormApp());

class FormApp extends StatelessWidget {
  const FormApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: Scaffold(body: SafeArea(child: RegistrationForm())),
  );
}

class RegistrationForm extends StatefulWidget {
  const RegistrationForm({super.key});

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final codeController = TextEditingController();
  final nameFocus = FocusNode(debugLabel: 'ad');
  final codeFocus = FocusNode(debugLabel: 'kayıt kodu');
  bool attempted = false;
  String status = 'Henüz gönderilmedi.';

  void markEditing() => setState(() => status = 'Düzenleniyor.');

  void submitForm() {
    final form = formKey.currentState;
    if (form == null) return;
    final valid = form.validate();
    setState(() {
      attempted = true;
      status = valid
          ? 'Yerel kabul: ${nameController.text.trim()} / ${codeController.text.trim()}'
          : 'Alanları düzeltin; ilk hatalı alan odakta.';
    });
    if (!valid) {
      if (validateName(nameController.text) != null) {
        nameFocus.requestFocus();
      } else {
        codeFocus.requestFocus();
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    nameFocus.dispose();
    codeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Form(
      key: formKey,
      autovalidateMode: attempted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      onChanged: markEditing,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Atölye kaydı', style: TextStyle(fontSize: 24)),
          const Text(
            'Bu deney yalnız yerel biçim kontrolüdür; kayıt göndermez.',
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('name'),
            controller: nameController,
            focusNode: nameFocus,
            decoration: const InputDecoration(labelText: 'Adınız'),
            validator: validateName,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('code'),
            controller: codeController,
            focusNode: codeFocus,
            decoration: const InputDecoration(
              labelText: 'Kayıt kodu',
              helperText: 'Örnek: LAB-204',
              errorMaxLines: 3,
            ),
            validator: validateAccessCode,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('submit'),
            onPressed: submitForm,
            child: const Text('Kontrol et'),
          ),
          const SizedBox(height: 16),
          Semantics(liveRegion: true, child: Text(status)),
        ],
      ),
    ),
  );
}
