import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Global messenger key for showing SnackBars from non-UI classes
final GlobalKey<ScaffoldMessengerState> appScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

// ===== BRAND COLORS =====
// === BRAND COLOR PALETTE ===
const Color brandPrimary = Color(0xFF0D2A5C); // Biru Tua
const Color brandPrimaryDark = Color(0xFF081B3A); // Biru Tua Lebih Gelap
const Color brandAccent = Color(0xFF4DA3FF); // Biru Muda
const Color brandWhite = Colors.white;

// Additional brand helpers used across pages
const Color brandButtonLight = Color(
  0xFFF3F9FF,
); // Light button/background tint
const Color brandCardBg = Color(0xFFFFFFFF); // Card background

// ===== SPLASH (WELCOME) COLORS =====
const Color splashBlueDark = Color(0xFF0B3D91); // deep blue
const Color splashBlueLight = Color(0xFF5AC8FA); // lighter blue
const Color splashBg = Color(0xFFFFFFFF);

// A reusable splash gradient matching Welcome screen
const LinearGradient splashGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [splashBlueDark, splashBlueLight, splashBg],
);

// ============ MODELS ============

class KosOwner {
  String name;
  String email;
  String password;
  String phone;
  DateTime dateOfBirth;
  String kosName;
  String kosAddress;
  String kosDescription;
  int roomCount;
  String profilePhoto;
  String bio;

  KosOwner({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.dateOfBirth,
    required this.kosName,
    required this.kosAddress,
    required this.kosDescription,
    required this.roomCount,
    this.profilePhoto = '',
    this.bio = '',
  });
}

class RoomModel {
  String id;
  String name;
  double price;
  bool occupied;
  String? tenantId;

  RoomModel({
    required this.id,
    required this.name,
    required this.price,
    this.occupied = false,
    this.tenantId,
  });
}

class KosModel {
  String id;
  String name;
  String address;
  String description;
  List<String> imagePaths;
  List<RoomModel> rooms;

  KosModel({
    required this.id,
    required this.name,
    required this.address,
    required this.description,
    this.imagePaths = const [],
    this.rooms = const [],
  });
}

class Tenant {
  String id;
  String name;
  String phone;
  String identityNo;
  String roomId;

  Tenant({
    required this.id,
    required this.name,
    required this.phone,
    required this.identityNo,
    required this.roomId,
  });
}

class Payment {
  String id;
  String tenantId;
  DateTime date;
  double amount;
  String note;

  Payment({
    required this.id,
    required this.tenantId,
    required this.date,
    required this.amount,
    required this.note,
  });
}

// ============ APP DATA SINGLETON ============

class AppData {
  static final AppData _instance = AppData._internal();

  factory AppData() {
    return _instance;
  }

  AppData._internal();

  KosOwner? currentUser;
  KosOwner? registeredOwner;
  List<KosModel> kosList = [];
  List<Tenant> tenants = [];
  List<Payment> payments = [];

  // Register new kos owner
  void registerKosOwner(KosOwner owner) {
    // Store the registered owner but do not set them as the current logged-in user.
    registeredOwner = owner;
    // Create kos for the owner
    final kosId = DateTime.now().millisecondsSinceEpoch.toString();
    final kos = KosModel(
      id: kosId,
      name: owner.kosName,
      address: owner.kosAddress,
      description: owner.kosDescription,
      rooms: List.generate(
        owner.roomCount,
        (i) => RoomModel(
          id: '${kosId}_room_${i + 1}',
          name: 'Kamar ${i + 1}',
          price: 0,
        ),
      ),
    );
    addKos(kos);
  }

  // Login kos owner (simple email match for demo)
  bool loginKosOwner(String email, String password) {
    // Check against the registered owner and set `currentUser` when login succeeds.
    if (registeredOwner == null) return false;
    if (registeredOwner!.email == email &&
        registeredOwner!.password == password) {
      currentUser = registeredOwner;
      return true;
    }
    return false;
  }

  // Logout
  void logout() {
    currentUser = null;
    FirebaseAuth.instance.signOut();
  }

  Future<bool> loadOwnerFromUid(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('owners')
          .doc(uid)
          .get();
      if (!doc.exists) return false;
      final data = doc.data()!;
      currentUser = KosOwner(
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        password: data['password'] ?? '',
        phone: data['phone'] ?? '',
        dateOfBirth:
            (data['dateOfBirth'] as Timestamp?)?.toDate() ?? DateTime.now(),
        kosName: data['kosName'] ?? '',
        kosAddress: data['kosAddress'] ?? '',
        kosDescription: data['kosDescription'] ?? '',
        roomCount: (data['roomCount'] ?? 3) as int,
      );

      // Load kos for owner
      final kosSnap = await FirebaseFirestore.instance
          .collection('kos')
          .where('ownerId', isEqualTo: uid)
          .get();
      final loadedKos = kosSnap.docs.map((d) {
        final kd = d.data();
        final roomsData = List<Map<String, dynamic>>.from(kd['rooms'] ?? []);
        final rooms = roomsData
            .map(
              (r) => RoomModel(
                id: r['id'] ?? '',
                name: r['name'] ?? '',
                price: (r['price'] ?? 0).toDouble(),
                occupied: r['occupied'] ?? false,
                tenantId: r['tenantId'],
              ),
            )
            .toList();
        return KosModel(
          id: d.id,
          name: kd['name'] ?? '',
          address: kd['address'] ?? '',
          description: kd['description'] ?? '',
          rooms: rooms,
        );
      }).toList();

      // Deduplicate obvious duplicate kos docs (e.g., double-created during registration)
      final Map<String, KosModel> dedup = {};
      for (var k in loadedKos) {
        final key = '${k.name.toLowerCase().trim()}|${k.rooms.length}';
        if (!dedup.containsKey(key)) dedup[key] = k;
      }
      if (dedup.length != loadedKos.length) {
        // Found duplicates and removed them locally
        appScaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text('Duplikat kos ditemukan dan dihapus dari tampilan'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      kosList = dedup.values.toList();

      // Load tenants
      final tenantsSnap = await FirebaseFirestore.instance
          .collection('tenants')
          .where('ownerId', isEqualTo: uid)
          .get();
      tenants = tenantsSnap.docs.map((d) {
        final t = d.data();
        return Tenant(
          id: d.id,
          name: t['name'] ?? '',
          phone: t['phone'] ?? '',
          identityNo: t['identityNo'] ?? '',
          roomId: t['roomId'] ?? '',
        );
      }).toList();

      // Ensure room occupancy matches tenants (resolve room spec to real room id when needed)
      for (var tenant in tenants) {
        final resolved = _resolveRoomIdIfNeeded(tenant.roomId);
        tenant.roomId = resolved; // normalize tenant data to use room id
        for (var kos in kosList) {
          final room = kos.rooms.firstWhere(
            (r) => r.id == resolved,
            orElse: () => RoomModel(id: '', name: '', price: 0),
          );
          if (room.id.isNotEmpty) {
            room.occupied = true;
            room.tenantId = tenant.id;
            break;
          }
        }
      }

      // Load payments
      final paymentsSnap = await FirebaseFirestore.instance
          .collection('payments')
          .where('ownerId', isEqualTo: uid)
          .get();
      payments = paymentsSnap.docs.map((d) {
        final p = d.data();
        return Payment(
          id: d.id,
          tenantId: p['tenantId'] ?? '',
          date: (p['date'] as Timestamp).toDate(),
          amount: (p['amount'] ?? 0).toDouble(),
          note: p['note'] ?? '',
        );
      }).toList();

      return true;
    } catch (e) {
      return false;
    }
  }

  // Helper: resolve UI room spec (e.g., 'K3-L1') into actual RoomModel.id if possible
  String _resolveRoomIdIfNeeded(String roomSpecifier) {
    final match = RegExp(r'K(\d+)-L(\d+)').firstMatch(roomSpecifier);
    if (match != null) {
      final roomNum = int.parse(match.group(1)!);
      for (var kos in kosList) {
        for (var room in kos.rooms) {
          final nameMatch = RegExp(r'\d+').firstMatch(room.name);
          if (nameMatch != null && int.parse(nameMatch.group(0)!) == roomNum) {
            return room.id;
          }
        }
      }
    }
    return roomSpecifier;
  }

  // Add Kos
  void addKos(KosModel kos) {
    kosList.add(kos);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final roomsData = kos.rooms
          .map(
            (r) => {
              'id': r.id,
              'name': r.name,
              'price': r.price,
              'occupied': r.occupied,
              'tenantId': r.tenantId,
            },
          )
          .toList();
      FirebaseFirestore.instance
          .collection('kos')
          .doc(kos.id)
          .set({
            'ownerId': uid,
            'name': kos.name,
            'address': kos.address,
            'description': kos.description,
            'rooms': roomsData,
          })
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal menyimpan kos: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });
    }
  }

  // Update Kos
  void updateKos(String kosId, KosModel updatedKos) {
    final index = kosList.indexWhere((k) => k.id == kosId);
    if (index != -1) {
      kosList[index] = updatedKos;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final roomsData = updatedKos.rooms
          .map(
            (r) => {
              'id': r.id,
              'name': r.name,
              'price': r.price,
              'occupied': r.occupied,
              'tenantId': r.tenantId,
            },
          )
          .toList();
      FirebaseFirestore.instance
          .collection('kos')
          .doc(kosId)
          .set({
            'ownerId': uid,
            'name': updatedKos.name,
            'address': updatedKos.address,
            'description': updatedKos.description,
            'rooms': roomsData,
          }, SetOptions(merge: true))
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal memperbarui kos: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });
    }
  }

  // Delete Kos
  void deleteKos(String kosId) {
    kosList.removeWhere((k) => k.id == kosId);
    // Also delete tenants and payments related to this kos
    final kosRoomIds = kosList
        .firstWhere(
          (k) => k.id == kosId,
          orElse: () =>
              KosModel(id: '', name: '', address: '', description: ''),
        )
        .rooms
        .map((r) => r.id);
    tenants.removeWhere((t) => kosRoomIds.contains(t.roomId));

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance
          .collection('kos')
          .doc(kosId)
          .delete()
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal menghapus kos: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });

      // Optionally remove tenants/payments for that kos in Firestore
      FirebaseFirestore.instance
          .collection('tenants')
          .where('ownerId', isEqualTo: uid)
          .get()
          .then((snap) {
            for (var d in snap.docs) {
              final data = d.data();
              if (data['roomId'] != null &&
                  kosRoomIds.contains(data['roomId'])) {
                d.reference.delete();
              }
            }
          })
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal membersihkan data penghuni: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });
    }
  }

  // Add Tenant
  void addTenant(Tenant tenant) {
    // Allow UI to pass room as 'K3-L1' or actual room.id — resolve to room.id
    tenant.roomId = _resolveRoomIdIfNeeded(tenant.roomId);

    tenants.add(tenant);
    // Mark room as occupied
    for (var kos in kosList) {
      for (var room in kos.rooms) {
        if (room.id == tenant.roomId) {
          room.occupied = true;
          room.tenantId = tenant.id;
        }
      }
    }

    // Persist tenant to Firestore (non-blocking)
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance
          .collection('tenants')
          .doc(tenant.id)
          .set({
            'ownerId': uid,
            'name': tenant.name,
            'phone': tenant.phone,
            'identityNo': tenant.identityNo,
            'roomId': tenant.roomId,
          })
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal menyimpan penghuni: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });

      // Update kos document rooms data to reflect occupancy
      for (var kos in kosList) {
        final hasRoom = kos.rooms.any((r) => r.id == tenant.roomId);
        if (hasRoom) {
          final roomsData = kos.rooms
              .map(
                (r) => {
                  'id': r.id,
                  'name': r.name,
                  'price': r.price,
                  'occupied': r.occupied,
                  'tenantId': r.tenantId,
                },
              )
              .toList();
          FirebaseFirestore.instance
              .collection('kos')
              .doc(kos.id)
              .set({
                'ownerId': uid,
                'name': kos.name,
                'address': kos.address,
                'description': kos.description,
                'rooms': roomsData,
              }, SetOptions(merge: true))
              .catchError((e) {
                appScaffoldMessengerKey.currentState?.showSnackBar(
                  SnackBar(
                    content: Text('Gagal memperbarui data kamar kos: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              });
          break;
        }
      }
    }
  }

  // Update Tenant
  void updateTenant(String tenantId, Tenant updatedTenant) {
    final index = tenants.indexWhere((t) => t.id == tenantId);
    if (index != -1) {
      final oldRoomId = tenants[index].roomId;

      // Allow UI to pass room as 'K3-L1' or actual room.id — resolve to room.id
      updatedTenant.roomId = _resolveRoomIdIfNeeded(updatedTenant.roomId);

      tenants[index] = updatedTenant;
      // Update room occupancy
      for (var kos in kosList) {
        for (var room in kos.rooms) {
          if (room.id == oldRoomId) {
            room.occupied = false;
            room.tenantId = null;
          }
          if (room.id == updatedTenant.roomId) {
            room.occupied = true;
            room.tenantId = updatedTenant.id;
          }
        }
      }

      // Persist update to Firestore (non-blocking)
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        FirebaseFirestore.instance
            .collection('tenants')
            .doc(tenantId)
            .update({
              'name': updatedTenant.name,
              'phone': updatedTenant.phone,
              'identityNo': updatedTenant.identityNo,
              'roomId': updatedTenant.roomId,
            })
            .catchError((e) {
              appScaffoldMessengerKey.currentState?.showSnackBar(
                SnackBar(
                  content: Text('Gagal memperbarui penghuni: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            });

        // Sync kos rooms data for affected kos
        for (var kos in kosList) {
          final containsOld = kos.rooms.any((r) => r.id == oldRoomId);
          final containsNew = kos.rooms.any(
            (r) => r.id == updatedTenant.roomId,
          );
          if (containsOld || containsNew) {
            final roomsData = kos.rooms
                .map(
                  (r) => {
                    'id': r.id,
                    'name': r.name,
                    'price': r.price,
                    'occupied': r.occupied,
                    'tenantId': r.tenantId,
                  },
                )
                .toList();
            FirebaseFirestore.instance
                .collection('kos')
                .doc(kos.id)
                .set({
                  'ownerId': uid,
                  'name': kos.name,
                  'address': kos.address,
                  'description': kos.description,
                  'rooms': roomsData,
                }, SetOptions(merge: true))
                .catchError((e) {
                  appScaffoldMessengerKey.currentState?.showSnackBar(
                    SnackBar(
                      content: Text('Gagal menyinkronkan kamar kos: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                });
          }
        }
      }
    }
  }

  // Delete Tenant
  void deleteTenant(String tenantId) {
    final tenant = tenants.firstWhere((t) => t.id == tenantId);
    for (var kos in kosList) {
      for (var room in kos.rooms) {
        if (room.id == tenant.roomId) {
          room.occupied = false;
          room.tenantId = null;
        }
      }
    }
    tenants.removeWhere((t) => t.id == tenantId);
    // Keep payment history even if tenant is deleted. Payments are preserved so income totals remain accurate.

    // Persist deletion to Firestore (non-blocking)
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance
          .collection('tenants')
          .doc(tenantId)
          .delete()
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal menghapus penghuni: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });

      // Keep payment documents in Firestore as historical transactions; do not delete them when a tenant is removed.
      // This preserves financial history and keeps income calculation stable.

      // Sync any kos documents affected
      for (var kos in kosList) {
        if (kos.rooms.any(
          (r) => r.id == tenant.roomId || r.occupied == false,
        )) {
          final roomsData = kos.rooms
              .map(
                (r) => {
                  'id': r.id,
                  'name': r.name,
                  'price': r.price,
                  'occupied': r.occupied,
                  'tenantId': r.tenantId,
                },
              )
              .toList();
          FirebaseFirestore.instance
              .collection('kos')
              .doc(kos.id)
              .set({
                'ownerId': uid,
                'name': kos.name,
                'address': kos.address,
                'description': kos.description,
                'rooms': roomsData,
              }, SetOptions(merge: true))
              .catchError((e) {
                appScaffoldMessengerKey.currentState?.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Gagal menyinkronkan kos setelah hapus penghuni: $e',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              });
        }
      }
    }
  }

  // Add Payment
  void addPayment(Payment payment) {
    payments.add(payment);

    // Persist to Firestore (non-blocking)
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance
          .collection('payments')
          .doc(payment.id)
          .set({
            'ownerId': uid,
            'tenantId': payment.tenantId,
            'date': Timestamp.fromDate(payment.date),
            'amount': payment.amount,
            'note': payment.note,
          })
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal menyimpan pembayaran: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });
    }
  }

  // Delete Payment
  void deletePayment(String paymentId) {
    payments.removeWhere((p) => p.id == paymentId);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance
          .collection('payments')
          .doc(paymentId)
          .delete()
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal menghapus pembayaran: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });
    }
  }

  // Update Payment
  void updatePayment(String paymentId, Payment updatedPayment) {
    final index = payments.indexWhere((p) => p.id == paymentId);
    if (index != -1) {
      payments[index] = updatedPayment;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance
          .collection('payments')
          .doc(paymentId)
          .update({
            'tenantId': updatedPayment.tenantId,
            'date': Timestamp.fromDate(updatedPayment.date),
            'amount': updatedPayment.amount,
            'note': updatedPayment.note,
          })
          .catchError((e) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('Gagal memperbarui pembayaran: $e'),
                backgroundColor: Colors.red,
              ),
            );
          });
    }
  }

  // Add Room
  void addRoom(String kosId, RoomModel room) {
    final kosIndex = kosList.indexWhere((k) => k.id == kosId);
    if (kosIndex != -1) {
      kosList[kosIndex].rooms.add(room);

      // Persist rooms to Firestore for this kos
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final roomsData = kosList[kosIndex].rooms
            .map(
              (r) => {
                'id': r.id,
                'name': r.name,
                'price': r.price,
                'occupied': r.occupied,
                'tenantId': r.tenantId,
              },
            )
            .toList();
        FirebaseFirestore.instance
            .collection('kos')
            .doc(kosId)
            .set({'ownerId': uid, 'rooms': roomsData}, SetOptions(merge: true))
            .catchError((e) {
              appScaffoldMessengerKey.currentState?.showSnackBar(
                SnackBar(
                  content: Text('Gagal menyimpan daftar kamar kos: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            });
      }
    }
  }

  // Update Room
  void updateRoom(String kosId, String roomId, RoomModel updatedRoom) {
    final kosIndex = kosList.indexWhere((k) => k.id == kosId);
    if (kosIndex != -1) {
      final roomIndex = kosList[kosIndex].rooms.indexWhere(
        (r) => r.id == roomId,
      );
      if (roomIndex != -1) {
        kosList[kosIndex].rooms[roomIndex] = updatedRoom;

        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) {
          final roomsData = kosList[kosIndex].rooms
              .map(
                (r) => {
                  'id': r.id,
                  'name': r.name,
                  'price': r.price,
                  'occupied': r.occupied,
                  'tenantId': r.tenantId,
                },
              )
              .toList();
          FirebaseFirestore.instance
              .collection('kos')
              .doc(kosId)
              .set({
                'ownerId': uid,
                'rooms': roomsData,
              }, SetOptions(merge: true))
              .catchError((e) {
                appScaffoldMessengerKey.currentState?.showSnackBar(
                  SnackBar(
                    content: Text('Gagal menyimpan perubahan kamar: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              });
        }
      }
    }
  }

  // Delete Room
  void deleteRoom(String kosId, String roomId) {
    final kosIndex = kosList.indexWhere((k) => k.id == kosId);
    if (kosIndex != -1) {
      kosList[kosIndex].rooms.removeWhere((r) => r.id == roomId);
      // Also delete tenants in this room
      final tenantInRoom = tenants.firstWhere(
        (t) => t.roomId == roomId,
        orElse: () =>
            Tenant(id: '', name: '-', phone: '', identityNo: '', roomId: ''),
      );
      if (tenantInRoom.id.isNotEmpty) {
        deleteTenant(tenantInRoom.id);
      }

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final roomsData = kosList[kosIndex].rooms
            .map(
              (r) => {
                'id': r.id,
                'name': r.name,
                'price': r.price,
                'occupied': r.occupied,
                'tenantId': r.tenantId,
              },
            )
            .toList();
        FirebaseFirestore.instance
            .collection('kos')
            .doc(kosId)
            .set({'ownerId': uid, 'rooms': roomsData}, SetOptions(merge: true))
            .catchError((e) {
              appScaffoldMessengerKey.currentState?.showSnackBar(
                SnackBar(
                  content: Text('Gagal menyimpan penghapusan kamar: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            });
      }
    }
  }
}

// ============ GLOBAL SINGLETON ============
final appData = AppData();

// ============ MAIN APP ============

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KosOwnerApp());
}

class KosOwnerApp extends StatelessWidget {
  const KosOwnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: appScaffoldMessengerKey,
      title: 'Kos Owner App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: brandPrimary),
        primaryColor: brandPrimary,
        scaffoldBackgroundColor: const Color(0xFFF6F8FB),
        textTheme: GoogleFonts.poppinsTextTheme().apply(
          bodyColor: Colors.black87,
          displayColor: Colors.black87,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: brandPrimary,
          centerTitle: false,
        ),
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: brandCardBg,
        ),
        cardTheme: CardThemeData(
          color: brandCardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 1,
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: brandPrimary,
          elevation: 6,
        ),
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: brandPrimary, width: 2),
          ),
          labelStyle: const TextStyle(color: brandPrimaryDark),
        ),
        textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(
            overlayColor: WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            overlayColor: WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            overlayColor: WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: brandPrimary,
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const WelcomePage(),
    );
  }
}
