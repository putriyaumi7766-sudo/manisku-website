
import 'package:flutter/material.dart';

void main() {
  runApp(const ManisKuApp());
}

// =======================
// MODEL
// =======================

class CartItem {
  final Map<String, String> product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  int get price => int.parse(
        product['price']!.replaceAll('Rp', '').replaceAll('.', ''),
      );

  int get total => price * quantity;
}

class OrderInfo {
  final String orderNumber;
  final String name;
  final String phone;
  final String address;
  final String note;
  final String payment;
  final int total;
  final List<CartItem> items;
  final DateTime date;

  int statusIndex;

  OrderInfo({
    required this.orderNumber,
    required this.name,
    required this.phone,
    required this.address,
    required this.note,
    required this.payment,
    required this.total,
    required this.items,
    required this.date,
    this.statusIndex = 0,
  });
}

// =======================
// APLIKASI
// =======================

class ManisKuApp extends StatelessWidget {
  const ManisKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ManisKu',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F0E7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA27146),
        ),
        fontFamily: 'Arial',
      ),
      home: const ManisKuHome(),
    );
  }
}

// =======================
// HALAMAN UTAMA
// =======================

class ManisKuHome extends StatefulWidget {
  const ManisKuHome({super.key});

  @override
  State<ManisKuHome> createState() => _ManisKuHomeState();
}

class _ManisKuHomeState extends State<ManisKuHome> {
  final Color caramel = const Color(0xFFA27146);
  final Color darkBrown = const Color(0xFF4B3025);
  final Color cream = const Color(0xFFF8F0E7);
  final Color beige = const Color(0xFFE8D2BC);
  final Color whiteCream = const Color(0xFFFFFDF9);
  final Color softBrown = const Color(0xFF806B5A);

  String currentPage = 'home';

  Map<String, String>? selectedProduct;
  String paymentMethod = 'Transfer Bank';

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final noteController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  final List<Map<String, String>> products = [
    {
      'name': 'Red Velvet Dessert Box',
      'price': 'Rp35.000',
      'image': 'assets/images/redvelvet.jpg',
      'description':
          'Dessert box red velvet dengan tekstur lembut dan cream yang lezat.',
    },
    {
      'name': 'Chocolate Dessert Box',
      'price': 'Rp32.000',
      'image': 'assets/images/chocolate.jpg',
      'description':
          'Dessert box cokelat dengan rasa manis dan cokelat yang nikmat.',
    },
    {
      'name': 'Strawberry Cake',
      'price': 'Rp38.000',
      'image': 'assets/images/strawberry.jpg',
      'description':
          'Kue strawberry dengan rasa segar dan tampilan menarik.',
    },
    {
      'name': 'Tiramisu Dessert Box',
      'price': 'Rp40.000',
      'image': 'assets/images/tiramisu.jpg',
      'description':
          'Dessert box tiramisu dengan perpaduan rasa kopi dan cream.',
    },
    {
      'name': 'Lotus Dessert Box',
      'price': 'Rp30.000',
      'image': 'assets/images/lotus.jpg',
      'description':
          'Dessert box lotus dengan rasa lembut dan manis.',
    },
    {
      'name': 'Oreo Dessert Box',
      'price': 'Rp35.000',
      'image': 'assets/images/oreo.jpg',
      'description':
          'Dessert box dengan perpaduan cream dan biskuit Oreo.',
    },
  ];

  final List<CartItem> cart = [];
  final List<OrderInfo> orderHistory = [];

  OrderInfo? activeOrder;

  static const int shippingCost = 10000;

  int get subtotal =>
      cart.fold(0, (sum, item) => sum + item.total);

  int get total => subtotal + shippingCost;

  String formatRupiah(int value) {
    final text = value.toString();
    final result = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      result.write(text[i]);
      final remaining = text.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp$result';
  }

  void changePage(String page) {
    setState(() {
      currentPage = page;
      selectedProduct = null;
    });
  }

  void addToCart(Map<String, String> product) {
    setState(() {
      final index = cart.indexWhere(
        (item) => item.product['name'] == product['name'],
      );

      if (index >= 0) {
        cart[index].quantity++;
      } else {
        cart.add(CartItem(product: product));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product['name']} ditambahkan ke keranjang'),
        backgroundColor: caramel,
      ),
    );
  }

  void increaseQuantity(int index) {
    setState(() {
      cart[index].quantity++;
    });
  }

  void decreaseQuantity(int index) {
    setState(() {
      if (cart[index].quantity > 1) {
        cart[index].quantity--;
      } else {
        cart.removeAt(index);
      }
    });
  }

  void removeItem(int index) {
    setState(() {
      cart.removeAt(index);
    });
  }

  void checkout() {
    if (cart.isEmpty) return;
    changePage('checkout');
  }

  void createOrder() {
    if (!formKey.currentState!.validate()) return;

    final order = OrderInfo(
      orderNumber:
          'MK${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
      note: noteController.text.trim().isEmpty
          ? '-'
          : noteController.text.trim(),
      payment: paymentMethod,
      total: total,
      items: cart.map((item) {
        return CartItem(
          product: item.product,
          quantity: item.quantity,
        );
      }).toList(),
      date: DateTime.now(),
    );

    setState(() {
      activeOrder = order;
      orderHistory.insert(0, order);
      cart.clear();
      currentPage = 'success';
    });
  }

  void advanceTracking() {
    if (activeOrder == null) return;

    setState(() {
      if (activeOrder!.statusIndex < 3) {
        activeOrder!.statusIndex++;
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    noteController.dispose();
    super.dispose();
  }

  // =======================
  // LOGO MANISKU
  // =======================

  Widget maniskuLogo({bool large = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: large ? 65 : 43,
          height: large ? 65 : 43,
          decoration: BoxDecoration(
            color: caramel,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: caramel.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.cake_rounded,
            color: whiteCream,
            size: large ? 37 : 26,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ManisKu.',
              style: TextStyle(
                color: darkBrown,
                fontSize: large ? 29 : 23,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
            ),
            Text(
              'SWEET MOMENTS',
              style: TextStyle(
                color: caramel,
                fontSize: large ? 10 : 8,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget productImage(String path, {double? height}) {
    return Image.asset(
      path,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          color: beige,
          child: Center(
            child: Icon(
              Icons.cake_outlined,
              size: 55,
              color: caramel,
            ),
          ),
        );
      },
    );
  }

  // =======================
  // BUILD
  // =======================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          header(),
          Expanded(
            child: selectedProduct != null
                ? detailPage(selectedProduct!)
                : pageContent(),
          ),
        ],
      ),
    );
  }

  // =======================
  // NAVBAR
  // =======================

  Widget header() {
    final menu = [
      {'label': 'Beranda', 'page': 'home'},
      {'label': 'Katalog', 'page': 'catalog'},
      {'label': 'Tentang Kami', 'page': 'about'},
      {'label': 'Kontak', 'page': 'contact'},
      {'label': 'Keranjang', 'page': 'cart'},
      {'label': 'Pesanan', 'page': 'orders'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 14,
      ),
      color: whiteCream,
      child: Row(
        children: [
          maniskuLogo(),
          const Spacer(),
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: menu.map((item) {
                  final active = currentPage == item['page'];

                  return TextButton(
                    onPressed: () => changePage(item['page']!),
                    child: Text(
                      item['label']!,
                      style: TextStyle(
                        color: active ? caramel : darkBrown,
                        fontWeight:
                            active ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () => changePage('cart'),
                icon: Icon(
                  Icons.shopping_bag_outlined,
                  color: caramel,
                  size: 27,
                ),
              ),
              if (cart.isNotEmpty)
                Positioned(
                  right: 3,
                  top: 2,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: darkBrown,
                    child: Text(
                      '${cart.fold(0, (sum, item) => sum + item.quantity)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // =======================
  // NAVIGASI
  // =======================

  Widget pageContent() {
    switch (currentPage) {
      case 'home':
        return homePage();
      case 'catalog':
        return catalogPage();
      case 'about':
        return aboutPage();
      case 'contact':
        return contactPage();
      case 'cart':
        return cartPage();
      case 'checkout':
        return checkoutPage();
      case 'success':
        return successPage();
      case 'tracking':
        return trackingPage();
      case 'orders':
        return ordersPage();
      default:
        return homePage();
    }
  }

  // =======================
  // BERANDA
  // =======================

  Widget homePage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 45,
              vertical: 55,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE8D2BC),
                  Color(0xFFF8F0E7),
                  Color(0xFFFFFDF9),
                ],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 650;

                final content = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MANIS, LEMBUT, DAN ISTIMEWA',
                      style: TextStyle(
                        color: caramel,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Nikmati Manisnya\nSetiap Gigitan!',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                        color: darkBrown,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Dessert box lezat untuk segala momen.\n'
                      'Temukan rasa favoritmu bersama ManisKu.',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.7,
                        color: softBrown,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: caramel,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 18,
                        ),
                      ),
                      onPressed: () => changePage('catalog'),
                      child: const Text('Lihat Katalog'),
                    ),
                  ],
                );

                final banner = ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: productImage(
                    'assets/images/banner.png',
                    height: 340,
                  ),
                );

                if (narrow) {
                  return Column(
                    children: [
                      content,
                      const SizedBox(height: 30),
                      banner,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: content),
                    const SizedBox(width: 35),
                    Expanded(child: banner),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 45),
          Text(
            'Produk Favorit Kami',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: darkBrown,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Pilihan dessert box yang siap menemani harimu',
            style: TextStyle(color: softBrown),
          ),
          const SizedBox(height: 30),
          productGrid(),
          const SizedBox(height: 50),
          footer(),
        ],
      ),
    );
  }

  // =======================
  // KATALOG
  // =======================

  Widget catalogPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(35),
      child: Column(
        children: [
          Text(
            'Katalog Produk',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: darkBrown,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Temukan dessert favoritmu di ManisKu.',
            style: TextStyle(color: softBrown),
          ),
          const SizedBox(height: 35),
          productGrid(),
          const SizedBox(height: 40),
          footer(),
        ],
      ),
    );
  }

  Widget productGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          int columns = constraints.maxWidth > 900
              ? 3
              : constraints.maxWidth > 550
                  ? 2
                  : 1;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 22,
              mainAxisSpacing: 22,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              final product = products[index];

              return Card(
                color: whiteCream,
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        child: productImage(product['image']!),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['name']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: darkBrown,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            product['price']!,
                            style: TextStyle(
                              color: caramel,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: caramel,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      selectedProduct = product;
                                    });
                                  },
                                  child: const Text('Detail'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => addToCart(product),
                                icon: Icon(
                                  Icons.add_shopping_cart,
                                  color: caramel,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // =======================
  // DETAIL PRODUK
  // =======================

  Widget detailPage(Map<String, String> product) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(35),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 950),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => setState(() {
                  selectedProduct = null;
                }),
                icon: Icon(Icons.arrow_back, color: caramel),
                label: Text(
                  'Kembali ke katalog',
                  style: TextStyle(color: caramel),
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final image = ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: productImage(
                      product['image']!,
                      height: 350,
                    ),
                  );

                  final details = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['name']!,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: darkBrown,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        product['price']!,
                        style: TextStyle(
                          color: caramel,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        product['description']!,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.7,
                          color: softBrown,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: caramel,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(18),
                        ),
                        onPressed: () => addToCart(product),
                        icon: const Icon(Icons.shopping_cart),
                        label: const Text('Tambah ke Keranjang'),
                      ),
                    ],
                  );

                  if (constraints.maxWidth < 650) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        image,
                        const SizedBox(height: 25),
                        details,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: image),
                      const SizedBox(width: 35),
                      Expanded(child: details),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =======================
  // KERANJANG
  // =======================

  Widget cartPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(35),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 950),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Keranjang Belanja',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Periksa kembali produk pilihanmu sebelum checkout.',
                style: TextStyle(color: softBrown),
              ),
              const SizedBox(height: 25),
              if (cart.isEmpty)
                emptyCart()
              else ...[
                ...List.generate(cart.length, (index) {
                  final item = cart[index];

                  return Card(
                    color: whiteCream,
                    margin: const EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 85,
                              height: 85,
                              child: productImage(item.product['image']!),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product['name']!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: darkBrown,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formatRupiah(item.price),
                                  style: TextStyle(
                                    color: caramel,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    quantityButton(
                                      Icons.remove,
                                      () => decreaseQuantity(index),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text('${item.quantity}'),
                                    ),
                                    quantityButton(
                                      Icons.add,
                                      () => increaseQuantity(index),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              IconButton(
                                onPressed: () => removeItem(index),
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: caramel,
                                ),
                              ),
                              Text(
                                formatRupiah(item.total),
                                style: TextStyle(
                                  color: darkBrown,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                summaryBox(),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(18),
                    ),
                    onPressed: checkout,
                    child: const Text('Lanjut ke Checkout'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget quantityButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: beige,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: darkBrown),
      ),
    );
  }

  Widget emptyCart() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(45),
      decoration: BoxDecoration(
        color: whiteCream,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 75,
            color: caramel,
          ),
          const SizedBox(height: 15),
          Text(
            'Keranjang kamu masih kosong',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkBrown,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yuk, pilih dessert favoritmu!',
            style: TextStyle(color: softBrown),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: caramel,
              foregroundColor: Colors.white,
            ),
            onPressed: () => changePage('catalog'),
            child: const Text('Mulai Belanja'),
          ),
        ],
      ),
    );
  }

  Widget summaryBox() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: whiteCream,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          priceRow('Subtotal', formatRupiah(subtotal)),
          const SizedBox(height: 12),
          priceRow('Ongkos kirim', formatRupiah(shippingCost)),
          const Divider(height: 25),
          priceRow(
            'Total pembayaran',
            formatRupiah(total),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget priceRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: darkBrown,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: bold ? caramel : darkBrown,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 18 : 15,
            ),
          ),
        ),
      ],
    );
  }

  // =======================
  // CHECKOUT
  // =======================

  Widget checkoutPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Checkout',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: darkBrown,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lengkapi informasi pengiriman dan pembayaran.',
                  style: TextStyle(color: softBrown),
                ),
                const SizedBox(height: 25),
                sectionCard(
                  title: 'Alamat Pengiriman',
                  icon: Icons.location_on_outlined,
                  child: Column(
                    children: [
                      formField(
                        controller: nameController,
                        label: 'Nama penerima',
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 15),
                      formField(
                        controller: phoneController,
                        label: 'Nomor HP',
                        hint: 'Contoh: 081234567890',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 15),
                      formField(
                        controller: addressController,
                        label: 'Alamat lengkap',
                        hint: 'Nama jalan, nomor rumah, kecamatan, kota',
                        icon: Icons.home_outlined,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 15),
                      formField(
                        controller: noteController,
                        label: 'Catatan untuk penjual (opsional)',
                        hint: 'Contoh: Rumah pagar cokelat',
                        icon: Icons.edit_note,
                        requiredField: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                sectionCard(
                  title: 'Metode Pembayaran',
                  icon: Icons.payment,
                  child: Column(
                    children: [
                      paymentOption(
                        'Transfer Bank',
                        'Pembayaran simulasi melalui transfer bank',
                        Icons.account_balance,
                      ),
                      paymentOption(
                        'E-Wallet',
                        'Pembayaran simulasi melalui dompet digital',
                        Icons.account_balance_wallet_outlined,
                      ),
                      paymentOption(
                        'COD',
                        'Bayar saat pesanan diterima',
                        Icons.local_shipping_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                sectionCard(
                  title: 'Ringkasan Pesanan',
                  icon: Icons.receipt_long_outlined,
                  child: Column(
                    children: [
                      ...cart.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.product['name']} x ${item.quantity}',
                                  style: TextStyle(color: darkBrown),
                                ),
                              ),
                              Text(
                                formatRupiah(item.total),
                                style: TextStyle(
                                  color: darkBrown,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(),
                      priceRow('Subtotal', formatRupiah(subtotal)),
                      const SizedBox(height: 10),
                      priceRow(
                        'Ongkos kirim',
                        formatRupiah(shippingCost),
                      ),
                      const Divider(height: 25),
                      priceRow(
                        'Total pembayaran',
                        formatRupiah(total),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(19),
                    ),
                    onPressed: createOrder,
                    icon: const Icon(Icons.lock_outline),
                    label: const Text(
                      'Bayar Sekarang',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Simulasi pembayaran ManisKu. Tidak ada uang sungguhan yang ditransfer.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: softBrown,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: whiteCream,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: caramel),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget formField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool requiredField = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: darkBrown),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: caramel),
        filled: true,
        fillColor: cream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: caramel, width: 1.5),
        ),
      ),
      validator: (value) {
        if (requiredField &&
            (value == null || value.trim().isEmpty)) {
          return '$label wajib diisi';
        }

        if (keyboardType == TextInputType.phone &&
            value != null &&
            value.trim().length < 10) {
          return 'Nomor HP belum valid';
        }

        return null;
      },
    );
  }

  Widget paymentOption(
    String title,
    String description,
    IconData icon,
  ) {
    final selected = paymentMethod == title;

    return InkWell(
      onTap: () {
        setState(() {
          paymentMethod = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? beige : cream,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? caramel : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: caramel, size: 27),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: darkBrown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: softBrown,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: title,
              groupValue: paymentMethod,
              activeColor: caramel,
              onChanged: (value) {
                setState(() {
                  paymentMethod = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // =======================
  // PESANAN BERHASIL
  // =======================

  Widget successPage() {
    if (activeOrder == null) return emptyCart();

    final order = activeOrder!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: whiteCream,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.check_circle,
                  color: caramel,
                  size: 85,
                ),
                const SizedBox(height: 20),
                Text(
                  'Pesanan Berhasil!',
                  style: TextStyle(
                    color: darkBrown,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Terima kasih sudah berbelanja di ManisKu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: softBrown),
                ),
                const SizedBox(height: 25),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cream,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'NOMOR PESANAN',
                        style: TextStyle(
                          color: softBrown,
                          letterSpacing: 1.5,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        order.orderNumber,
                        style: TextStyle(
                          color: caramel,
                          fontWeight: FontWeight.bold,
                          fontSize: 23,
                        ),
                      ),
                      const Divider(height: 30),
                      priceRow('Nama penerima', order.name),
                      const SizedBox(height: 10),
                      priceRow('Metode pembayaran', order.payment),
                      const SizedBox(height: 10),
                      priceRow(
                        'Total pembayaran',
                        formatRupiah(order.total),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(17),
                    ),
                    onPressed: () => changePage('tracking'),
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: const Text('Lacak Pesanan'),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => changePage('home'),
                  child: Text(
                    'Kembali ke Beranda',
                    style: TextStyle(color: caramel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =======================
  // LACAK PESANAN
  // =======================

  Widget trackingPage() {
    if (activeOrder == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_shipping_outlined,
              size: 70,
              color: caramel,
            ),
            const SizedBox(height: 15),
            Text(
              'Belum ada pesanan untuk dilacak.',
              style: TextStyle(color: darkBrown),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () => changePage('catalog'),
              child: const Text('Mulai Belanja'),
            ),
          ],
        ),
      );
    }

    final order = activeOrder!;

    final statuses = [
      'Pesanan diterima',
      'Pesanan diproses',
      'Sedang dikirim',
      'Pesanan selesai',
    ];

    final descriptions = [
      'Pesanan berhasil dibuat di ManisKu.',
      'Pesanan sedang disiapkan oleh penjual.',
      'Kurir sedang mengantarkan pesananmu.',
      'Pesanan telah sampai. Terima kasih!',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lacak Pesanan',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 20),
              sectionCard(
                title: 'Informasi Pesanan',
                icon: Icons.receipt_long_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    priceRow('Nomor pesanan', order.orderNumber),
                    const SizedBox(height: 12),
                    priceRow('Penerima', order.name),
                    const SizedBox(height: 12),
                    priceRow(
                      'Total',
                      formatRupiah(order.total),
                      bold: true,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Alamat pengiriman',
                      style: TextStyle(
                        color: softBrown,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      order.address,
                      style: TextStyle(color: darkBrown),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              sectionCard(
                title: 'Status Pengiriman',
                icon: Icons.local_shipping_outlined,
                child: Column(
                  children: List.generate(statuses.length, (index) {
                    final completed = index <= order.statusIndex;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor:
                                  completed ? caramel : beige,
                              child: Icon(
                                completed
                                    ? Icons.check
                                    : Icons.circle_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            if (index != statuses.length - 1)
                              Container(
                                width: 2,
                                height: 55,
                                color: completed ? caramel : beige,
                              ),
                          ],
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  statuses[index],
                                  style: TextStyle(
                                    color: completed
                                        ? darkBrown
                                        : softBrown,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  descriptions[index],
                                  style: TextStyle(
                                    color: softBrown,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
              if (order.statusIndex < 3)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(17),
                    ),
                    onPressed: advanceTracking,
                    child: const Text(
                      'Simulasikan Status Berikutnya',
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: beige,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Pesanan telah selesai. Terima kasih telah berbelanja di ManisKu!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: darkBrown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(height: 15),
              Center(
                child: TextButton(
                  onPressed: () => changePage('orders'),
                  child: Text(
                    'Lihat Riwayat Pesanan',
                    style: TextStyle(color: caramel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =======================
  // RIWAYAT PESANAN
  // =======================

  Widget ordersPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riwayat Pesanan',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 20),
              if (orderHistory.isEmpty)
                emptyCart()
              else
                ...orderHistory.map((order) {
                  final status = [
                    'Pesanan diterima',
                    'Pesanan diproses',
                    'Sedang dikirim',
                    'Pesanan selesai',
                  ][order.statusIndex];

                  return Card(
                    color: whiteCream,
                    margin: const EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.orderNumber,
                            style: TextStyle(
                              color: caramel,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${order.items.length} jenis produk',
                            style: TextStyle(color: softBrown),
                          ),
                          const SizedBox(height: 8),
                          priceRow(
                            'Total',
                            formatRupiah(order.total),
                            bold: true,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 10,
                                color: caramel,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                status,
                                style: TextStyle(
                                  color: darkBrown,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  activeOrder = order;
                                  currentPage = 'tracking';
                                });
                              },
                              child: Text(
                                'Lacak Pesanan',
                                style: TextStyle(color: caramel),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 25),
              footer(),
            ],
          ),
        ),
      ),
    );
  }

  // =======================
  // TENTANG MANISKU
  // =======================

  Widget aboutPage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // HERO TENTANG KAMI
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 35,
              vertical: 55,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE8D2BC),
                  Color(0xFFFFFDF9),
                ],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 650;

                final intro = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    maniskuLogo(large: true),
                    const SizedBox(height: 30),
                    Text(
                      'OUR STORY',
                      style: TextStyle(
                        color: caramel,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tentang ManisKu',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'ManisKu hadir untuk memberikan pengalaman '
                      'menikmati dessert yang lezat, lembut, dan '
                      'menyenangkan. Kami percaya bahwa makanan manis '
                      'dapat menjadi bagian kecil yang membuat hari '
                      'seseorang menjadi lebih istimewa.',
                      style: TextStyle(
                        color: softBrown,
                        fontSize: 16,
                        height: 1.9,
                      ),
                    ),
                  ],
                );

                final image = ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: productImage(
                    'assets/images/banner.png',
                    height: 320,
                  ),
                );

                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      intro,
                      const SizedBox(height: 30),
                      image,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: intro),
                    const SizedBox(width: 35),
                    Expanded(child: image),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 55),

          // CERITA BRAND
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 950),
              child: Column(
                children: [
                  Text(
                    'Kenali Lebih Dekat ManisKu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: darkBrown,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'ManisKu merupakan usaha dessert box yang '
                    'menawarkan berbagai pilihan rasa untuk menemani '
                    'waktu santai, berkumpul bersama keluarga, maupun '
                    'momen spesial. Setiap produk dirancang dengan '
                    'memperhatikan rasa, tampilan, dan kemasan agar '
                    'memberikan pengalaman yang menyenangkan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: softBrown,
                      height: 1.9,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 45),

          // VISI DAN MISI
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 45,
            ),
            color: const Color(0xFFEFE1D2),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 950),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cards = [
                      aboutInfoCard(
                        Icons.favorite_rounded,
                        'Visi Kami',
                        'Menjadi brand dessert pilihan yang dikenal '
                            'melalui cita rasa, kualitas, dan pelayanan '
                            'yang menyenangkan.',
                      ),
                      aboutInfoCard(
                        Icons.star_rounded,
                        'Misi Kami',
                        'Menghadirkan variasi dessert yang menarik, '
                            'menjaga kualitas produk, serta memberikan '
                            'pelayanan terbaik kepada pelanggan.',
                      ),
                    ];

                    if (constraints.maxWidth < 600) {
                      return Column(
                        children: [
                          cards[0],
                          const SizedBox(height: 20),
                          cards[1],
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 20),
                        Expanded(child: cards[1]),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 50),

          Text(
            'Mengapa Memilih ManisKu?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: darkBrown,
            ),
          ),
          const SizedBox(height: 30),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                featureCard(
                  Icons.cake_outlined,
                  'Pilihan Rasa',
                  'Beragam pilihan dessert dengan rasa menarik.',
                ),
                featureCard(
                  Icons.verified_outlined,
                  'Kualitas Produk',
                  'Mengutamakan kualitas dan tampilan produk.',
                ),
                featureCard(
                  Icons.card_giftcard_outlined,
                  'Kemasan Menarik',
                  'Dikemas dengan rapi dan cocok untuk berbagai momen.',
                ),
                featureCard(
                  Icons.shopping_bag_outlined,
                  'Mudah Dipesan',
                  'Pemesanan produk melalui website ManisKu.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 45),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(35),
            color: darkBrown,
            child: Column(
              children: [
                Text(
                  'Setiap Gigitan Punya Cerita',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: whiteCream,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Temukan dessert favoritmu dan nikmati momen manis '
                  'bersama ManisKu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFE8D2BC),
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: caramel,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 17,
                    ),
                  ),
                  onPressed: () => changePage('catalog'),
                  child: const Text('Jelajahi Produk'),
                ),
              ],
            ),
          ),

          footer(),
        ],
      ),
    );
  }

  Widget aboutInfoCard(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: whiteCream,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 38, color: caramel),
          const SizedBox(height: 15),
          Text(
            title,
            style: TextStyle(
              color: darkBrown,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: TextStyle(
              color: softBrown,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget featureCard(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      width: 205,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: whiteCream,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: darkBrown.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: beige,
            child: Icon(icon, color: caramel, size: 28),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkBrown,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: softBrown,
              height: 1.5,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // =======================
  // KONTAK
  // =======================

  Widget contactPage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // HEADER KONTAK
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 50,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE8D2BC),
                  Color(0xFFFFFDF9),
                ],
              ),
            ),
            child: Column(
              children: [
                maniskuLogo(large: true),
                const SizedBox(height: 25),
                Text(
                  'Hubungi Kami',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: darkBrown,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Ada pertanyaan atau ingin memesan dessert favoritmu? '
                  'Kami siap membantu!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: softBrown,
                    fontSize: 15,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 45),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                children: [
                  Text(
                    'Informasi Kontak',
                    style: TextStyle(
                      color: darkBrown,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Temukan informasi dan cara menghubungi ManisKu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: softBrown),
                  ),
                  const SizedBox(height: 30),

                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      contactCard(
                        Icons.phone_rounded,
                        'WhatsApp',
                        '0895374190401.',
                      ),
                      contactCard(
                        Icons.camera_alt_rounded,
                        'Instagram',
                        '@manisku.dessertbox',
                      ),
                      contactCard(
                        Icons.email_rounded,
                        'Email',
                        'manisku dessertbox@gmail.com',
                      ),
                      contactCard(
                        Icons.location_on_rounded,
                        'Lokasi',
                        'JL. Melati No 12 Medan Sunggal, Sumatera Utara',
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // JAM OPERASIONAL
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: darkBrown,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.access_time_filled_rounded,
                          color: beige,
                          size: 40,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Jam Operasional',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Senin – Sabtu',
                          style: TextStyle(
                            color: Color(0xFFE8D2BC),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          '09.00 – 17.00 WIB',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Kami siap membantu kebutuhan dessert kamu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFE8D2BC),
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 35),

                  Text(
                    'Terima Kasih Telah Mengunjungi ManisKu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: darkBrown,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Kami senang menjadi bagian dari momen manis kamu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: softBrown,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 25),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 17,
                      ),
                    ),
                    onPressed: () => changePage('catalog'),
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('Lihat Produk Kami'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 50),
          footer(),
        ],
      ),
    );
  }

  Widget contactCard(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      width: 215,
      height: 180,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: whiteCream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: beige,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: beige,
            child: Icon(
              icon,
              color: caramel,
              size: 27,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              color: darkBrown,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: softBrown,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // =======================
  // FOOTER
  // =======================

  Widget footer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 30,
        vertical: 40,
      ),
      color: darkBrown,
      child: Column(
        children: [
          maniskuLogo(large: true),
          const SizedBox(height: 18),
          const Text(
            'Temukan kebahagiaan dalam setiap gigitan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE8D2BC),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 25),
          Wrap(
            spacing: 18,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              footerLink('Beranda', 'home'),
              footerLink('Katalog', 'catalog'),
              footerLink('Tentang Kami', 'about'),
              footerLink('Kontak', 'contact'),
            ],
          ),
          const SizedBox(height: 25),
          Container(
            width: 100,
            height: 1,
            color: const Color(0xFF806B5A),
          ),
          const SizedBox(height: 20),
          const Text(
            '© 2026 ManisKu. All Rights Reserved.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFBDA58F),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget footerLink(String label, String page) {
    return TextButton(
      onPressed: () => changePage(page),
      child: const Text(
        '',
        style: TextStyle(color: Color(0xFFE8D2BC)),
      ),
    );
  }
}
