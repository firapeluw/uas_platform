class User {
  String name;
  String email;
  String password;
  String phone;
  DateTime? dateOfBirth;
  String profilePhoto;
  String bio;
  String address;
  User({
    required this.name,
    required this.email,
    required this.password,
    this.phone = '',
    this.dateOfBirth,
    this.profilePhoto = '',
    this.bio = '',
    this.address = '',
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
    this.note = '',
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
  List<RoomModel> rooms;
  KosModel({
    required this.id,
    required this.name,
    required this.address,
    this.description = '',
    List<RoomModel>? rooms,
  }) : rooms = rooms ?? [];
}

// --------------------------
// Sample in-memory datastore (singleton-like)
// --------------------------
class AppData {
  static final AppData _instance = AppData._internal();
  factory AppData() => _instance;
  AppData._internal() {
    // seed sample
    users.add(
      User(name: 'Admin', email: 'admin@kos.com', password: 'admin123'),
    );
    var k1 = KosModel(
      id: 'kos1',
      name: 'Kos Putri',
      address: 'Jl. Ir. M. Putuhena Wailela, Rumah Tiga, Kota Ambon ',
      description: 'Kos nyaman dekat kampus unpatti',
      rooms: [
        RoomModel(
          id: 'r1',
          name: 'Kamar 1',
          price: 700000,
          occupied: true,
          tenantId: 't1',
        ),
        RoomModel(id: 'r2', name: 'Kamar 2', price: 700000),
        RoomModel(id: 'r3', name: 'Kamar 3', price: 700000),
        RoomModel(id: 'r4', name: 'Kamar 4', price: 700000),
        RoomModel(id: 'r5', name: 'Kamar 5', price: 700000),
        RoomModel(id: 'r6', name: 'Kamar 6', price: 700000),
        RoomModel(id: 'r7', name: 'Kamar 7', price: 700000),
        RoomModel(id: 'r8', name: 'Kamar 8', price: 700000),
        RoomModel(id: 'r9', name: 'Kamar 9', price: 700000),
        RoomModel(id: 'r10', name: 'Kamar 10', price: 700000),
        RoomModel(id: 'r11', name: 'Kamar 11', price: 700000),
        RoomModel(id: 'r12', name: 'Kamar 12', price: 700000),
        RoomModel(id: 'r13', name: 'Kamar 13', price: 700000),
      ],
    );
    kosList.addAll([k1]);
    tenants.add(
      Tenant(
        id: 't1',
        name: 'Anjani',
        phone: '08123456789',
        identityNo: '321001',
        roomId: 'r1',
      ),
    );
    payments.add(
      Payment(
        id: 'p1',
        tenantId: 't1',
        date: DateTime.now().subtract(const Duration(days: 20)),
        amount: 450000,
        note: 'Bayar bulan Mei',
      ),
    );
  }

  List<User> users = [];
  List<KosModel> kosList = [];
  List<Tenant> tenants = [];
  List<Payment> payments = [];

  // helpers
  KosModel? getKosById(String id) => kosList.firstWhere(
    (k) => k.id == id,
    orElse: () => KosModel(id: '', name: '', address: ''),
  );
  Tenant? getTenantById(String id) => tenants.firstWhere(
    (t) => t.id == id,
    orElse: () =>
        Tenant(id: '', name: '', phone: '', identityNo: '', roomId: ''),
  );
}

final appData = AppData();
