import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import '../services/auth_service.dart';
import '../models/teacher.dart';
import '../widgets/common.dart';

class AdminListScreen extends StatefulWidget {
  const AdminListScreen({super.key});

  @override
  State<AdminListScreen> createState() => _AdminListScreenState();
}

class _AdminListScreenState extends State<AdminListScreen> {
  String search = '';
  String? filterAla;
  String? filterEstaca;

  List<Teacher> _applyFilters(List<Teacher> list) {
    return list.where((t) {
      final s = search.trim().toLowerCase();
      final hitSearch = s.isEmpty || t.nomeCompleto.toLowerCase().contains(s) || t.email.toLowerCase().contains(s);
      final hitAla = filterAla == null || filterAla!.isEmpty || t.ala == filterAla;
      final hitEstaca = filterEstaca == null || filterEstaca!.isEmpty || t.estaca == filterEstaca;
      return hitSearch && hitAla && hitEstaca;
    }).toList();
  }

  Future<void> _exportCsv(List<Teacher> teachers) async {
    final headers = ["uid","nomeCompleto","email","telefone","ala","estaca","chamada","aprovado","isAdmin","createdAt","fotoUrl"];
    final rows = <List<String>>[headers];
    for (final t in teachers) {
      rows.add([t.uid, t.nomeCompleto, t.email, t.telefone, t.ala, t.estaca, t.chamada, t.aprovado ? "true" : "false", t.isAdmin ? "true" : "false", t.createdAt ?? "", t.fotoUrl]
        .map((v) => '"${v.replaceAll('"', '""')}"').toList());
    }
    final csv = rows.map((r) => r.join(',')).join('\n');
    final bytes = utf8.encode(csv);
    final xFile = XFile.fromData(bytes, name: 'professores_export.csv', mimeType: 'text/csv');
    await Share.shareXFiles([xFile], text: 'Exportação de professores (Escola Dominical)');
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Gestão de Professores',
      actions: [
        IconButton(
          icon: const Icon(Icons.download),
          tooltip: 'Exportar CSV (lista atual)',
          onPressed: () async {
            final all = await context.read<AuthService>().fetchAllTeachers();
            final filtered = _applyFilters(all);
            await _exportCsv(filtered);
          },
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await context.read<AuthService>().signOut();
            if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
          },
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar por nome ou e-mail...'),
                    onChanged: (v) => setState(() => search = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: _FilterDropdown(label: 'Ala', value: filterAla, onChanged: (v) => setState(() => filterAla = v))),
                const SizedBox(width: 8),
                Expanded(child: _FilterDropdown(label: 'Estaca', value: filterEstaca, onChanged: (v) => setState(() => filterEstaca = v))),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('teachers').orderBy('nomeCompleto').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final all = snap.data!.docs.map((d) => Teacher.fromMap(d.data())).toList();
                final teachers = _applyFilters(all);
                if (teachers.isEmpty) return const EmptyState(title: 'Nada por aqui', subtitle: 'Ajuste os filtros ou aguarde cadastros.', icon: Icons.inbox_outlined);
                return ListView.separated(
                  itemCount: teachers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final t = teachers[i];
                    return ListTile(
                      leading: CircleAvatar(backgroundImage: t.fotoUrl.isNotEmpty ? NetworkImage(t.fotoUrl) : null, child: t.fotoUrl.isEmpty ? const Icon(Icons.person) : null),
                      title: Row(children: [
                        Text(t.nomeCompleto),
                        const SizedBox(width: 6),
                        if (t.aprovado) const Icon(Icons.verified, size: 16),
                        if (t.isAdmin) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.security, size: 16)),
                      ]),
                      subtitle: Text('${t.ala} • ${t.estaca} • ${t.chamada}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'approve') await context.read<AuthService>().setApproval(t.uid, true);
                          if (value == 'revoke') await context.read<AuthService>().setApproval(t.uid, false);
                          if (value == 'make_admin') await context.read<AuthService>().setAdmin(t.uid, true);
                          if (value == 'remove_admin') await context.read<AuthService>().setAdmin(t.uid, false);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(value: t.aprovado ? 'revoke' : 'approve', child: Text(t.aprovado ? 'Revogar aprovação' : 'Aprovar cadastro')),
                          const PopupMenuDivider(),
                          PopupMenuItem(value: t.isAdmin ? 'remove_admin' : 'make_admin', child: Text(t.isAdmin ? 'Remover admin' : 'Tornar admin')),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;
  const _FilterDropdown({required this.label, required this.value, required this.onChanged, super.key});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: const [
        DropdownMenuItem(value: null, child: Text('Todos')),
        DropdownMenuItem(value: 'Ala Centro', child: Text('Ala Centro')),
        DropdownMenuItem(value: 'Ala Oeste', child: Text('Ala Oeste')),
      ],
      onChanged: onChanged,
    );
  }
}
