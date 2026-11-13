import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// --- DEFINISI TABEL ---

// 1. Tabel Denah Meja
class TablesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get areaName => text().withDefault(const Constant('Lantai 1'))(); // Lantai 1, Outdoor, VVIP
  TextColumn get status => text().withDefault(const Constant('empty'))(); // empty, occupied, waitingFood, readyToPay
  IntColumn get capacity => integer().withDefault(const Constant(4))();

  @override
  Set<Column> get primaryKey => {id};
}

// 2. Tabel Kategori Menu
class CategoriesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// 3. Tabel Katalog Menu
class MenusTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get price => real()();
  TextColumn get categoryId => text().references(CategoriesTable, #id)();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  TextColumn get imageUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 4. Tabel Varian / Modifier Menu (Level Pedas, Topping, dll)
class MenuVariantsTable extends Table {
  TextColumn get id => text()();
  TextColumn get menuId => text().references(MenusTable, #id)();
  TextColumn get name => text()();
  RealColumn get extraPrice => real().withDefault(const Constant(0.0))();

  @override
  Set<Column> get primaryKey => {id};
}

// 5. Tabel Pesanan (Orders)
// 1. Pada definisi OrdersTable:
class OrdersTable extends Table {
  TextColumn get id => text()();
  TextColumn get orderNo => text()();
  TextColumn get tableId => text()();

  // PERBAIKAN: Gunakan tableDisplayName agar tidak bentrok dengan getter tableName bawaan Drift
  TextColumn get tableDisplayName => text().named('table_name')();

  TextColumn get orderType => text().withDefault(const Constant('DINE_IN'))();
  TextColumn get status => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// 6. Tabel Item Pesanan (Order Items)
class OrderItemsTable extends Table {
  TextColumn get id => text()();
  TextColumn get orderId => text().references(OrdersTable, #id)();
  TextColumn get menuId => text()();
  TextColumn get menuName => text()();
  IntColumn get quantity => integer()();
  RealColumn get price => real()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isCooked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// 7. Tabel Transaksi Pembayaran (Payments)
class PaymentsTable extends Table {
  TextColumn get id => text()();
  TextColumn get orderId => text().references(OrdersTable, #id)();
  TextColumn get method => text()(); // CASH, QRIS, EDC
  RealColumn get subtotal => real()();
  RealColumn get discount => real().withDefault(const Constant(0.0))();
  RealColumn get tax => real()();
  RealColumn get serviceFee => real()();
  RealColumn get grandTotal => real()();
  RealColumn get amountPaid => real()();
  RealColumn get changeAmount => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// 8. Tabel Buka/Tutup Shift Kasir
class CashierShiftsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get userName => text()();
  RealColumn get startCash => real()();
  RealColumn get endCash => real().nullable()();
  RealColumn get expectedCash => real().nullable()();
  DateTimeColumn get openedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('OPEN'))(); // OPEN, CLOSED

  @override
  Set<Column> get primaryKey => {id};
}

// --- DATABASE CLASS ---

@DriftDatabase(tables: [
  TablesTable,
  CategoriesTable,
  MenusTable,
  MenuVariantsTable,
  OrdersTable,
  OrderItemsTable,
  PaymentsTable,
  CashierShiftsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Seeding data awal secara otomatis saat database pertama kali dibuat
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();

        // Seed Meja Awal
        await batch((b) {
          b.insertAll(tablesTable, [
            TablesTableCompanion.insert(id: 't1', name: 'Meja 01', areaName: const Value('Lantai 1')),
            TablesTableCompanion.insert(id: 't2', name: 'Meja 02', areaName: const Value('Lantai 1')),
            TablesTableCompanion.insert(id: 't3', name: 'Meja 03', areaName: const Value('Outdoor')),
            TablesTableCompanion.insert(id: 't4', name: 'Meja 04', areaName: const Value('Outdoor')),
          ]);

          // Seed Kategori Awal
          b.insertAll(categoriesTable, [
            CategoriesTableCompanion.insert(id: 'cat1', name: 'Makanan Utama'),
            CategoriesTableCompanion.insert(id: 'cat2', name: 'Minuman'),
          ]);

          // Seed Menu Awal
          b.insertAll(menusTable, [
            MenusTableCompanion.insert(id: 'm1', name: 'Nasi Goreng Spesial', price: 35000, categoryId: 'cat1'),
            MenusTableCompanion.insert(id: 'm2', name: 'Ayam Bakar Madu', price: 42000, categoryId: 'cat1'),
            MenusTableCompanion.insert(id: 'm3', name: 'Es Teh Manis', price: 5000, categoryId: 'cat2'),
            MenusTableCompanion.insert(id: 'm4', name: 'Jus Alpukat', price: 15000, categoryId: 'cat2'),
          ]);
        });
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'restohub.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}