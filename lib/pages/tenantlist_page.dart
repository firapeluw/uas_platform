// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/format.dart';

class TenantListPage extends StatefulWidget {
  final int initialTab;
  const TenantListPage({super.key, this.initialTab = 0});

  @override
  State<TenantListPage> createState() => _TenantListPageState();
}

class _TenantListPageState extends State<TenantListPage> {
  final TextEditingController searchC = TextEditingController();
  final TextEditingController paymentSearchC = TextEditingController();
  String _searchQuery = '';
  String _paymentQuery = ''; 

  void editTenant(Tenant t) {
    final nameC = TextEditingController(text: t.name);
    final phoneC = TextEditingController(text: t.phone);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Edit Penghuni'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneC,
              decoration: const InputDecoration(labelText: 'No HP'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final updated = Tenant(
                id: t.id,
                name: nameC.text,
                phone: phoneC.text,
                identityNo: t.identityNo,
                roomId: t.roomId,
              );

              appData.deleteTenant(t.id);
              appData.addTenant(updated);

              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // PAYMENT HANDLERS (moved from PaymentsPage)
  void editPayment(Payment p) {
    final amountC = TextEditingController(text: p.amount.toStringAsFixed(0));
    final noteC = TextEditingController(text: p.note);
    String? selectedTenant = p.tenantId;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: Colors.white,
        title: const Text(
          'Edit Pembayaran',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
        content: StatefulBuilder(
          builder: (ctx, setState) {
            final tenantList = appData.tenants;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedTenant,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[50],
                    labelText: 'Pilih Penghuni',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                  items: tenantList
                      .map(
                        (t) => DropdownMenuItem<String>(
                          value: t.id,
                          child: Text(t.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => selectedTenant = v),
                  hint: const Text('Pilih Penghuni'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountC,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[50],
                    labelText: 'Nominal',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteC,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[50],
                    labelText: 'Catatan (opsional)',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  amountC.dispose();
                  noteC.dispose();
                  Navigator.pop(context);
                },
                child: const Text('Batal'),
              ),
              const SizedBox(width: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  final tId = selectedTenant;
                  final amt = double.tryParse(amountC.text) ?? 0.0;
                  if (tId != null && amt > 0) {
                    final updated = Payment(
                      id: p.id,
                      tenantId: tId,
                      date: p.date,
                      amount: amt,
                      note: noteC.text,
                    );
                    // update by replacing payment
                    appData.deletePayment(p.id);
                    appData.addPayment(updated);
                    amountC.dispose();
                    noteC.dispose();
                    Navigator.pop(context);
                    setState(() {});
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Text('Simpan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void deletePaymentItem(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Pembayaran'),
        content: const Text('Yakin hapus pembayaran ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              appData.deletePayment(id);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void addPayment() {
    // Only show tenants who have NOT paid this month
    final tenantList = appData.tenants
        .where((t) => !_tenantPaidThisMonth(t.id))
        .toList();
    String? selectedTenant;
    final amountC = TextEditingController();
    final noteC = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: Colors.white,
        title: const Text(
          'Tambah Pembayaran',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
        content: StatefulBuilder(
          builder: (ctx, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedTenant,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[50],
                    labelText: 'Pilih Penghuni',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                  items: tenantList.map((t) {
                    // compute readable room label
                    String kamar = '';
                    final m = RegExp(r'K(\d+)-L(\d+)').firstMatch(t.roomId);
                    if (m != null) {
                      final roomNum = int.parse(m.group(1)!);
                      final floor = int.parse(m.group(2)!);
                      kamar =
                          'K${roomNum.toString().padLeft(2, '0')} - L$floor';
                    } else {
                      // try to find room by id
                      for (var k in appData.kosList) {
                        final r = k.rooms.firstWhere(
                          (rr) => rr.id == t.roomId,
                          orElse: () => RoomModel(id: '', name: '', price: 0),
                        );
                        if (r.id.isNotEmpty) {
                          final nm = RegExp(r'\d+').firstMatch(r.name);
                          if (nm != null) {
                            final rn = int.parse(nm.group(0)!);
                            final floor = ((rn - 1) ~/ 14) + 1;
                            kamar =
                                'K${rn.toString().padLeft(2, '0')} - L$floor';
                          } else {
                            kamar = r.name;
                          }
                          break;
                        }
                      }
                    }
                    final label = kamar.isNotEmpty
                        ? '${t.name} ($kamar)'
                        : t.name;
                    return DropdownMenuItem<String>(
                      value: t.id,
                      child: Text(label, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selectedTenant = v),
                  hint: const Text('Pilih Penghuni'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountC,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[50],
                    labelText: 'Nominal',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteC,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[50],
                    labelText: 'Catatan (opsional)',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  amountC.dispose();
                  noteC.dispose();
                  Navigator.pop(context);
                },
                child: const Text('Batal'),
              ),
              const SizedBox(width: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  final tId = selectedTenant;
                  final amt = double.tryParse(amountC.text) ?? 0.0;
                  if (tId != null && amt > 0) {
                    final id = 'p${DateTime.now().millisecondsSinceEpoch}';
                    final p = Payment(
                      id: id,
                      tenantId: tId,
                      date: DateTime.now(),
                      amount: amt,
                      note: noteC.text,
                    );
                    appData.addPayment(p);
                    amountC.dispose();
                    noteC.dispose();
                    Navigator.pop(context);
                    setState(() {});
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Text('Tambah'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper: whether a tenant has paid in the current month
  // ignore: no_leading_underscores_for_local_identifiers
  bool _tenantPaidThisMonth(String tenantId) {
    final now = DateTime.now();
    return appData.payments.any(
      (p) =>
          p.tenantId == tenantId &&
          p.date.year == now.year &&
          p.date.month == now.month,
    );
  }

  void addTenant() {
    final nameC = TextEditingController();
    final phoneC = TextEditingController();
    final idNoC = TextEditingController();

    int? selectedRoom;
    int? selectedFloor;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Tambah Penghuni',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
        content: StatefulBuilder(
          builder: (ctx, setState) {
            // ===== ambil kamar kosong =====
            List<Map<String, dynamic>> availableRooms = [];

            for (var kos in appData.kosList) {
              for (var room in kos.rooms) {
                if (!room.occupied) {
                  final match = RegExp(r'\d+').firstMatch(room.name);
                  final roomNum = match != null
                      ? int.parse(match.group(0)!)
                      : null;

                  final floor = roomNum != null ? ((roomNum - 1) ~/ 14) + 1 : 1;

                  availableRooms.add({
                    'roomId': room.id,
                    'label': '${kos.name} - ${room.name}',
                    'floor': floor,
                  });
                }
              }
            }

            final floors = [1, 2];

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ===== Nama =====
                  TextField(
                    controller: nameC,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[50],
                      labelText: 'Nama Lengkap',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ===== Phone =====
                  TextField(
                    controller: phoneC,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[50],
                      labelText: 'No HP',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ===== Pilih Lantai (DROPDOWN) =====
                  DropdownButtonFormField<int>(
                    value: selectedFloor,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[50],
                      labelText: 'Pilih Lantai',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: floors
                        .map(
                          (f) => DropdownMenuItem<int>(
                            value: f,
                            child: Text('Lantai $f (L$f)'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        selectedFloor = v;
                        selectedRoom = null;
                      });
                    },
                  ),
                  const SizedBox(height: 10),

                  // ===== Pilih Kamar =====
                  DropdownButtonFormField<int>(
                    value: selectedRoom,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[50],
                      labelText: 'Pilih Kamar',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: (() {
                      final count = selectedFloor == 1
                          ? 14
                          : selectedFloor == 2
                          ? 14
                          : 0;
                      final List<DropdownMenuItem<int>> list = [];
                      for (var index = 0; index < count; index++) {
                        final roomNumber = selectedFloor == 1
                            ? index + 1
                            : index + 15;
                        // determine if a room with this number is occupied
                        bool occupied = false;
                        for (var kos in appData.kosList) {
                          final room = kos.rooms.firstWhere(
                            (r) {
                              final m = RegExp(r'\d+').firstMatch(r.name);
                              return m != null &&
                                  int.parse(m.group(0)!) == roomNumber;
                            },
                            orElse: () => RoomModel(id: '', name: '', price: 0),
                          );
                          if (room.id.isNotEmpty && room.occupied) {
                            occupied = true;
                            break;
                          }
                        }
                        if (!occupied) {
                          list.add(
                            DropdownMenuItem<int>(
                              value: roomNumber,
                              child: Text('Kamar $roomNumber'),
                            ),
                          );
                        }
                      }
                      return list;
                    })(),
                    onChanged: (value) {
                      setState(() {
                        selectedRoom = value;
                      });
                    },
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  nameC.dispose();
                  phoneC.dispose();
                  idNoC.dispose();
                  Navigator.pop(context);
                },
                child: const Text('Batal'),
              ),
              const SizedBox(width: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  if (nameC.text.isEmpty ||
                      phoneC.text.isEmpty ||
                      selectedFloor == null ||
                      selectedRoom == null) {
                    return;
                  }

                  final tenant = Tenant(
                    id: 't${DateTime.now().millisecondsSinceEpoch}',
                    name: nameC.text,
                    phone: phoneC.text,
                    identityNo: '',

                    //Simpan Kamar Dalam Format Fix
                    roomId: 'K$selectedRoom-L$selectedFloor',
                  );

                  appData.addTenant(tenant);

                  nameC.dispose();
                  phoneC.dispose();
                  Navigator.pop(context);
                  setState(() {});
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Text('Tambah'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void deleteTenant(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Penghuni'),
        content: const Text('Yakin hapus penghuni ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              appData.deleteTenant(id);
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchC.dispose();
    paymentSearchC.dispose();
    super.dispose();
  }

  String _formatRoomLabel(String roomRef) {
    // If it's in spec K<number>-L<floor>
    final m = RegExp(r'K(\d+)-L(\d+)').firstMatch(roomRef);
    if (m != null) {
      final rn = int.parse(m.group(1)!);
      final floor = int.parse(m.group(2)!);
      final rnStr = rn.toString().padLeft(2, '0');
      return 'K$rnStr - L$floor';
    }
    // Otherwise, try to find the room by id and extract its number from the name
    for (var kos in appData.kosList) {
      final room = kos.rooms.firstWhere(
        (r) => r.id == roomRef,
        orElse: () => RoomModel(id: '', name: '', price: 0),
      );
      if (room.id.isNotEmpty) {
        final match = RegExp(r'\d+').firstMatch(room.name);
        if (match != null) {
          final rn = int.parse(match.group(0)!);
          final floor = ((rn - 1) ~/ 14) + 1;
          final rnStr = rn.toString().padLeft(2, '0');
          return 'K$rnStr - L$floor';
        }
        return room.name; // fallback to room name
      }
    }
    // Fallback: show trimmed id
    return roomRef.length > 12
        ? roomRef.substring(roomRef.length - 12)
        : roomRef;
  }

  @override
  Widget build(BuildContext context) {
    final showTenantsOnly = widget.initialTab == 0;

    Widget tenantList() {
      final list = appData.tenants
          .where(
            (t) =>
                _searchQuery.isEmpty ||
                t.name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
      if (list.isEmpty) return const Center(child: Text('Belum ada penghuni'));
      return ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, i) {
          final t = list[i];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),

            elevation: 1,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(
                  t.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('No Kamar: ${_formatRoomLabel(t.roomId)}'),
                    const SizedBox(height: 4),
                    Text('No Hp: ${t.phone}'),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _tenantPaidThisMonth(t.id)
                            ? Colors.green.withValues(alpha: 0.12)
                            : Colors.orange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _tenantPaidThisMonth(t.id)
                                ? Icons.check_circle
                                : Icons.error_outline,
                            size: 14,
                            color: _tenantPaidThisMonth(t.id)
                                ? Colors.green
                                : Colors.orange,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _tenantPaidThisMonth(t.id)
                                ? 'Lunas'
                                : 'Belum Lunas',
                            style: TextStyle(
                              color: _tenantPaidThisMonth(t.id)
                                  ? Colors.green
                                  : Colors.orange,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') editTenant(t);
                    if (v == 'delete') deleteTenant(t.id);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    Widget paymentList() {
      final q = _paymentQuery.trim().toLowerCase();
      final list = appData.payments.toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      final filtered = list.where((p) {
        if (q.isEmpty) return true;
        final tenant = appData.tenants.firstWhere(
          (t) => t.id == p.tenantId,
          orElse: () =>
              Tenant(id: '', name: '-', phone: '', identityNo: '', roomId: ''),
        );
        final amountStr = p.amount.toString();
        final note = p.note.toLowerCase();
        return tenant.name.toLowerCase().contains(q) ||
            note.contains(q) ||
            amountStr.contains(q) ||
            formatRupiah(p.amount).toLowerCase().contains(q);
      }).toList();

      if (filtered.isEmpty) {
        return const Center(child: Text('Belum ada pembayaran.'));
      }

      return ListView.builder(
        itemCount: filtered.length,
        itemBuilder: (context, i) {
          final p = filtered[i];
          final tenant = appData.tenants.firstWhere(
            (t) => t.id == p.tenantId,
            orElse: () => Tenant(
              id: '',
              name: '-',
              phone: '',
              identityNo: '',
              roomId: '',
            ),
          );
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 1,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text('${tenant.name} • ${formatRupiah(p.amount)}'),
                subtitle: Text(
                  '${p.date.toLocal().toString().split('.')[0]}\n${p.note}',
                  style: TextStyle(color: Colors.grey[700]),
                ),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // status chip for payment (payments are recorded, so mark as Lunas)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.check_circle,
                            size: 14,
                            color: Colors.green,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Lunas',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') editPayment(p);
                        if (v == 'delete') deletePaymentItem(p.id);
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // If you want a header or stats for each page, you can add here
            const SizedBox(height: 8),

            // Penghuni: search by name (or number shown in list)
            if (showTenantsOnly)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: TextField(
                  controller: searchC,
                  onChanged: (v) => setState(() => _searchQuery = v.trim()),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search',
                    suffixIcon: searchC.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() {
                              searchC.clear();
                              _searchQuery = '';
                            }),
                          )
                        : null,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )

            // Pembayaran: search field (unchanged logic)
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: TextField(
                  controller: paymentSearchC,
                  onChanged: (v) => setState(() => _paymentQuery = v),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search',
                    suffixIcon: paymentSearchC.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() {
                              paymentSearchC.clear();
                              _paymentQuery = '';
                            }),
                          )
                        : null,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 8),
            Expanded(child: showTenantsOnly ? tenantList() : paymentList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showTenantsOnly ? addTenant : addPayment,
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 6,
        child: Icon(
          showTenantsOnly ? Icons.person_add : Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}
