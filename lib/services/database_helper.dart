import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/anker_assets.dart';
import '../models/cart_order_models.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'anker_store_v3.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createExtraTables(db);
        }
      },
    );
  }

  // جداول الميزات الإضافية: المفضلة والتقييمات
  Future<void> _createExtraTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email TEXT NOT NULL,
        product_id INTEGER NOT NULL,
        UNIQUE(user_email, product_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        user_name TEXT NOT NULL,
        user_email TEXT NOT NULL,
        rating INTEGER NOT NULL,
        comment TEXT DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createExtraTables(db);

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'customer'
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 0,
        price REAL NOT NULL DEFAULT 0.0,
        discount_percent INTEGER NOT NULL DEFAULT 0,
        description TEXT DEFAULT '',
        image_path TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'chargers'
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        customer_email TEXT NOT NULL,
        items_summary TEXT NOT NULL,
        total_amount REAL NOT NULL DEFAULT 0.0,
        delivery_method TEXT NOT NULL,
        payment_method TEXT NOT NULL,
        delivery_address TEXT DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.insert('users', {
      'name': 'مدير متجر أنكر',
      'email': 'admin@anker.com',
      'password': '123',
      'role': 'admin',
    });

    await db.insert('users', {
      'name': 'زبون أنكر',
      'email': 'user@anker.com',
      'password': '123',
      'role': 'customer',
    });

    final initialProducts = [
      {
        'name': 'Anker 140W GaN Charger',
        'quantity': 14,
        'price': 89.0,
        'discount_percent': 10,
        'description': 'شاحن جداري ذكي بشاشة رقمية و4 منافذ PowerIQ 3.0 فائق السرعة',
        'image_path': AnkerAssets.charger140W,
        'category': 'chargers',
      },
      {
        'name': 'Anker 165W Smart Power Bank',
        'quantity': 9,
        'price': 110.0,
        'discount_percent': 0,
        'description': 'باور بانك عالي السعة مع كيبل USB-C مدمج وشاشة LCD',
        'image_path': AnkerAssets.powerBank165W,
        'category': 'chargers',
      },
      {
        'name': 'Soundcore P30i Earbuds',
        'quantity': 22,
        'price': 49.0,
        'discount_percent': 15,
        'description': 'سماعات لاسلكية بعزل ضوضاء نشط وتقنية BassUp',
        'image_path': AnkerAssets.earbudsP30i,
        'category': 'audio',
      },
      {
        'name': 'Soundcore Space Headphones',
        'quantity': 11,
        'price': 79.0,
        'discount_percent': 0,
        'description': 'سماعات رأس لاسلكية بصوت عميق وراحة فائقة للاستخدام الطويل',
        'image_path': AnkerAssets.headphonesSpace,
        'category': 'audio',
      },
      {
        'name': 'Anker Soundcore Speaker',
        'quantity': 16,
        'price': 45.0,
        'discount_percent': 0,
        'description': 'مكبر صوت بلوتوث محمول مقاوم للماء بصوت ستيريو نقي',
        'image_path': AnkerAssets.speakerSoundcore,
        'category': 'audio',
      },
      {
        'name': 'Anker SOLIX Power Station',
        'quantity': 4,
        'price': 899.0,
        'discount_percent': 5,
        'description': 'محطة طاقة محمولة للخدمة الشاقة بمخارج AC و USB-C متعددة',
        'image_path': AnkerAssets.solixStation,
        'category': 'chargers',
      },
      {
        'name': 'Anker MagGo Wireless Bank',
        'quantity': 18,
        'price': 55.0,
        'discount_percent': 0,
        'description': 'بطارية مغناطيسية نحيفة للشحن اللاسلكي السريع',
        'image_path': AnkerAssets.magGoBank,
        'category': 'chargers',
      },
      {
        'name': 'Anker Nano USB-C Charger',
        'quantity': 30,
        'price': 25.0,
        'discount_percent': 0,
        'description': 'شاحن جداري مدمج بتقنية PowerIQ 3.0 مع كيبل USB-C',
        'image_path': AnkerAssets.nanoCharger,
        'category': 'chargers',
      },
      {
        'name': 'Anker PowerIQ 3.0 Adapter',
        'quantity': 20,
        'price': 35.0,
        'discount_percent': 0,
        'description': 'محول طاقة مدمج عالي السرعة للهواتف وأجهزة اللابتوب',
        'image_path': AnkerAssets.adapterPowerIQ,
        'category': 'chargers',
      },
      {
        'name': 'Anker 3-Port Car Charger',
        'quantity': 25,
        'price': 29.0,
        'discount_percent': 0,
        'description': 'شاحن سيارة بمنفذي USB-C ومنفذ USB-A مع إضاءة LED',
        'image_path': AnkerAssets.carCharger,
        'category': 'chargers',
      },
      {
        'name': 'Anker Braided USB Cables',
        'quantity': 40,
        'price': 19.0,
        'discount_percent': 0,
        'description': 'كيبلات شحن سريع مضفرة من النايلون فائق المتانة',
        'image_path': AnkerAssets.braidedCables,
        'category': 'cables',
      },
      {
        'name': 'Anker 7-in-1 USB-C Hub',
        'quantity': 12,
        'price': 49.0,
        'discount_percent': 0,
        'description': 'موزع 7 في 1 يدعم 4K HDMI وقارئ بطاقات SD/MicroSD وشحن PD',
        'image_path': AnkerAssets.usbHub,
        'category': 'cables',
      },
    ];

    for (final item in initialProducts) {
      await db.insert('products', item);
    }
  }

  Future<int> registerUser(UserModel user) async {
    final db = await database;
    return await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final db = await database;
    final cleanEmail = email.trim().toLowerCase();

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [cleanEmail, password],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<List<ProductModel>> getProducts({ProductCategory category = ProductCategory.all}) async {
    final db = await database;
    final List<Map<String, dynamic>> result;
    if (category == ProductCategory.all) {
      result = await db.query('products', orderBy: 'id DESC');
    } else {
      result = await db.query(
        'products',
        where: 'category = ?',
        whereArgs: [category.value],
        orderBy: 'id DESC',
      );
    }
    return result.map((row) => ProductModel.fromMap(row)).toList();
  }

  Future<int> insertProduct(ProductModel product) async {
    final db = await database;
    return await db.insert('products', product.toMap());
  }

  Future<int> updateProduct(ProductModel product) async {
    if (product.id == null) return 0;
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    await db.delete('favorites', where: 'product_id = ?', whereArgs: [id]);
    await db.delete('reviews', where: 'product_id = ?', whereArgs: [id]);
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------- المفضلة ----------------
  Future<Set<int>> getFavoriteIds(String email) async {
    final db = await database;
    final rows = await db.query(
      'favorites',
      columns: ['product_id'],
      where: 'user_email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    return rows.map((r) => (r['product_id'] as num).toInt()).toSet();
  }

  /// يضيف المنتج للمفضلة أو يحذفه منها، ويرجع الحالة الجديدة.
  Future<bool> toggleFavorite(String email, int productId) async {
    final db = await database;
    final cleanEmail = email.trim().toLowerCase();
    final existing = await db.query(
      'favorites',
      where: 'user_email = ? AND product_id = ?',
      whereArgs: [cleanEmail, productId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await db.delete(
        'favorites',
        where: 'user_email = ? AND product_id = ?',
        whereArgs: [cleanEmail, productId],
      );
      return false;
    }
    await db.insert('favorites', {'user_email': cleanEmail, 'product_id': productId});
    return true;
  }

  // ---------------- التقييمات ----------------
  Future<Map<int, ProductRating>> getRatingsSummary() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT product_id, AVG(rating) AS avg_rating, COUNT(*) AS cnt '
      'FROM reviews GROUP BY product_id',
    );
    final result = <int, ProductRating>{};
    for (final r in rows) {
      result[(r['product_id'] as num).toInt()] = ProductRating(
        (r['avg_rating'] as num).toDouble(),
        (r['cnt'] as num).toInt(),
      );
    }
    return result;
  }

  Future<List<ReviewModel>> getReviews(int productId) async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'id DESC',
    );
    return rows.map((r) => ReviewModel.fromMap(r)).toList();
  }

  /// لكل زبون تقييم واحد لكل منتج: التقييم الجديد يحل محل القديم.
  Future<void> saveReview(ReviewModel review) async {
    final db = await database;
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    await db.transaction((txn) async {
      await txn.delete(
        'reviews',
        where: 'product_id = ? AND user_email = ?',
        whereArgs: [review.productId, review.userEmail],
      );
      final map = review.toMap();
      map.remove('id');
      map['created_at'] = date;
      await txn.insert('reviews', map);
    });
  }

  // ---------------- إحصائيات المدير ----------------
  Future<StoreStats> getStoreStats() async {
    final db = await database;
    final products = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM products')) ?? 0;
    final orders = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM orders')) ?? 0;
    final low = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM products WHERE quantity <= 5'),
        ) ??
        0;
    final reviews = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM reviews')) ?? 0;
    final revenueRows = await db.rawQuery('SELECT COALESCE(SUM(total_amount), 0) AS total FROM orders');
    final revenue = (revenueRows.first['total'] as num?)?.toDouble() ?? 0.0;

    return StoreStats(
      productsCount: products,
      ordersCount: orders,
      lowStockCount: low,
      reviewsCount: reviews,
      totalRevenue: revenue,
    );
  }

  Future<int> checkoutCart({
    required UserModel customer,
    required List<CartItemModel> cartItems,
    required DeliveryMethod deliveryMethod,
    required PaymentMethod paymentMethod,
    String deliveryAddress = '',
  }) async {
    if (cartItems.isEmpty) return 0;
    final db = await database;

    return await db.transaction((txn) async {
      double total = 0.0;
      final summaryParts = <String>[];

      for (final item in cartItems) {
        final prod = item.product;
        if (prod.id == null) continue;

        final rows = await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [prod.id],
          limit: 1,
        );
        if (rows.isEmpty) {
          throw Exception('المنتج "${prod.name}" غير موجود في المخزن');
        }

        final currentQty = (rows.first['quantity'] as num?)?.toInt() ?? 0;
        if (currentQty < item.selectedQuantity) {
          throw Exception('الكمية المطلوبة من "${prod.name}" تتجاوز المتوفر ($currentQty)');
        }

        final newQty = currentQty - item.selectedQuantity;
        await txn.update(
          'products',
          {'quantity': newQty},
          where: 'id = ?',
          whereArgs: [prod.id],
        );

        total += item.subtotal;
        summaryParts.add('${prod.name} (x${item.selectedQuantity})');
      }

      final now = DateTime.now();
      final formattedDate =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      return await txn.insert('orders', {
        'customer_name': customer.name,
        'customer_email': customer.email,
        'items_summary': summaryParts.join('، '),
        'total_amount': total,
        'delivery_method': deliveryMethod.apiValue,
        'payment_method': paymentMethod.apiValue,
        'delivery_address': deliveryAddress.trim(),
        'created_at': formattedDate,
      });
    });
  }

  Future<List<OrderRecordModel>> getOrders({String? customerEmail}) async {
    final db = await database;
    final List<Map<String, dynamic>> rows;
    if (customerEmail != null && customerEmail.trim().isNotEmpty) {
      rows = await db.query(
        'orders',
        where: 'customer_email = ?',
        whereArgs: [customerEmail.trim().toLowerCase()],
        orderBy: 'id DESC',
      );
    } else {
      rows = await db.query('orders', orderBy: 'id DESC');
    }
    return rows.map((r) => OrderRecordModel.fromMap(r)).toList();
  }
}
