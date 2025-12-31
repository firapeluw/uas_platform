import 'package:flutter/material.dart';
import '../main.dart';

class KosListPage extends StatefulWidget {
  const KosListPage({super.key});

  @override
  State<KosListPage> createState() => _KosListPageState();
}

class _KosListPageState extends State<KosListPage> {
  void deleteKos(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text(
          'Hapus kos ini? Semua kamar, penghuni, pembayaran akan tetap ada (manual cleanup).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                appData.kosList.removeWhere((k) => k.id == id);
                // Note: For simplicity we don't auto-delete related tenants/payments here.
              });
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // create, read, update, delete kos
  @override
  Widget build(BuildContext context) {
    final list = appData.kosList;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: list.isEmpty
          ? const Center(
              child: Text('Belum ada data kos. Tekan tombol + untuk menambah.'),
            )
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final k = list[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        (k.name.isNotEmpty
                            ? k.name.trim()[0].toUpperCase()
                            : '?'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(k.name),
                    subtitle: Text('${k.address}\n${k.rooms.length} kamar'),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => KosFormPage(editKos: k),
                            ),
                          ).then((_) => setState(() {}));
                        } else if (v == 'delete') {
                          deleteKos(k.id);
                        }
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class KosFormPage extends StatefulWidget {
  final KosModel? editKos;
  const KosFormPage({super.key, this.editKos});

  @override
  State<KosFormPage> createState() => _KosFormPageState();
}

class _KosFormPageState extends State<KosFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nameC;
  late final TextEditingController addressC;
  late final TextEditingController descC;

  @override
  void initState() {
    super.initState();
    nameC = TextEditingController(text: widget.editKos?.name ?? '');
    addressC = TextEditingController(text: widget.editKos?.address ?? '');
    descC = TextEditingController(text: widget.editKos?.description ?? '');
  }

  @override
  void dispose() {
    nameC.dispose();
    addressC.dispose();
    descC.dispose();
    super.dispose();
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;
    final name = nameC.text.trim();
    final addr = addressC.text.trim();
    final desc = descC.text.trim();
    if (widget.editKos != null) {
      // update
      setState(() {
        widget.editKos!.name = name;
        widget.editKos!.address = addr;
        widget.editKos!.description = desc;
      });
    } else {
      final id = 'kos${DateTime.now().millisecondsSinceEpoch}';
      appData.kosList.add(
        KosModel(id: id, name: name, address: addr, description: desc),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editKos != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit Kos' : 'Tambah Kos')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameC,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: addressC,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Alamat wajib diisi' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: descC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: save,
                      child: Text(editing ? 'Simpan' : 'Tambah'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
