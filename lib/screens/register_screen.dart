import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../models/teacher.dart';
import '../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _ala = TextEditingController();
  final _estaca = TextEditingController();
  final _chamada = TextEditingController();
  File? _foto;
  String? _error;
  bool _loading = false;

  final phoneMask = MaskTextInputFormatter(mask: '(##) #####-####', filter: { "#": RegExp(r'[0-9]') });

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
    if (x != null) setState(() => _foto = File(x.path));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Cadastro de Professor',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HeaderCard(
                    title: 'Vamos começar',
                    subtitle: 'Preencha seus dados e envie uma foto de perfil. A liderança irá aprovar seu cadastro.',
                    icon: Icons.badge,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _pickPhoto,
                        child: CircleAvatar(
                          radius: 44,
                          backgroundImage: _foto != null ? FileImage(_foto!) : null,
                          child: _foto == null ? const Icon(Icons.camera_alt, size: 28) : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: Text('Adicione uma foto nítida com o rosto centralizado.', style: Theme.of(context).textTheme.bodyMedium,))
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(controller: _nome, decoration: const InputDecoration(labelText: 'Nome completo', prefixIcon: Icon(Icons.person)), validator: (v) => v!.isEmpty ? 'Obrigatório' : null),
                  const SizedBox(height: 8),
                  TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.email)), validator: (v) => v!.contains('@') ? null : 'E-mail inválido'),
                  const SizedBox(height: 8),
                  TextFormField(controller: _password, decoration: const InputDecoration(labelText: 'Senha (mínimo 6)', prefixIcon: Icon(Icons.lock)), obscureText: true, validator: (v) => v != null && v.length >= 6 ? null : 'Senha curta'),
                  const SizedBox(height: 8),
                  TextFormField(controller: _telefone, inputFormatters: [phoneMask], keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Telefone (WhatsApp)', prefixIcon: Icon(Icons.phone))),
                  const SizedBox(height: 8),
                  TextFormField(controller: _ala, decoration: const InputDecoration(labelText: 'Ala', prefixIcon: Icon(Icons.group))),
                  const SizedBox(height: 8),
                  TextFormField(controller: _estaca, decoration: const InputDecoration(labelText: 'Estaca', prefixIcon: Icon(Icons.location_city))),
                  const SizedBox(height: 8),
                  TextFormField(controller: _chamada, decoration: const InputDecoration(labelText: 'Chamada (ex.: GD Adultos, Jovens...)', prefixIcon: Icon(Icons.school))),
                  const SizedBox(height: 12),
                  if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _loading ? null : () async {
                      if (!_form.currentState!.validate()) return;
                      if (_foto == null) { setState(() => _error = 'Selecione uma foto de perfil'); return; }
                      setState(() { _loading = true; _error = null; });
                      try {
                        final auth = context.read<AuthService>();
                        final cred = await auth.register(
                          email: _email.text.trim(),
                          password: _password.text.trim(),
                          teacher: Teacher(
                            uid: '',
                            nomeCompleto: _nome.text.trim(),
                            email: _email.text.trim(),
                            telefone: _telefone.text.trim(),
                            ala: _ala.text.trim(),
                            estaca: _estaca.text.trim(),
                            chamada: _chamada.text.trim(),
                            fotoUrl: '',
                            aprovado: false,
                            isAdmin: false,
                            createdAt: null,
                          ),
                        );
                        final uid = cred.user!.uid;
                        final url = await StorageService().uploadProfilePhoto(uid, _foto!);
                        await FirebaseFirestore.instance.collection('teachers').doc(uid).update({'fotoUrl': url});
                        if (mounted) Navigator.pushReplacementNamed(context, '/profile');
                      } catch (e) {
                        setState(() => _error = 'Erro ao cadastrar. Tente novamente.');
                      } finally {
                        if (mounted) setState(() => _loading = false);
                      }
                    },
                    icon: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check_circle),
                    label: const Text('Concluir cadastro'),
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
