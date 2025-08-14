import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../models/teacher.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Teacher? teacher;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthService>();
    final uid = auth.user!.uid;
    final doc = await FirebaseFirestore.instance.collection('teachers').doc(uid).get();
    setState(() {
      teacher = Teacher.fromMap(doc.data()!);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Meu Perfil',
      actions: [
        IconButton(icon: const Icon(Icons.logout), onPressed: () async {
          await context.read<AuthService>().signOut();
          if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
        }),
      ],
      body: loading ? const Center(child: CircularProgressIndicator()) : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(radius: 44, backgroundImage: teacher!.fotoUrl.isNotEmpty ? NetworkImage(teacher!.fotoUrl) : null, child: teacher!.fotoUrl.isEmpty ? const Icon(Icons.person, size: 32) : null),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(teacher!.nomeCompleto, style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Wrap(spacing: 8, children: [
                            Chip(label: Text(teacher!.aprovado ? 'Aprovado' : 'Pendente'), avatar: Icon(teacher!.aprovado ? Icons.verified : Icons.pending)),
                            if (teacher!.isAdmin) const Chip(label: Text('Admin'), avatar: Icon(Icons.security)),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [const Icon(Icons.email), const SizedBox(width: 8), Text(teacher!.email)]),
                  const SizedBox(height: 8),
                  Row(children: [const Icon(Icons.phone), const SizedBox(width: 8), Text(teacher!.telefone)]),
                  const SizedBox(height: 8),
                  Row(children: [const Icon(Icons.group), const SizedBox(width: 8), Text('Ala: ${teacher!.ala} | Estaca: ${teacher!.estaca}')]),
                  const SizedBox(height: 8),
                  Row(children: [const Icon(Icons.school), const SizedBox(width: 8), Text('Chamada: ${teacher!.chamada}')]),
                ]),
              ),
            ),
            const Spacer(),
            FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Atualizar')),
          ],
        ),
      ),
    );
  }
}
