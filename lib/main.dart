
import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const FitFlexApp());

const Color lime = Color(0xFFC6FF00);
const Color dark = Color(0xFF121212);
const Color panel = Color(0xFF202020);

final List<Map<String, dynamic>> products = [
  {
    'id': 1,
    'name': 'Men Training T-Shirt',
    'price': 799,
    'category': 'Men',
    'image': 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600',
    'description': 'Comfortable and breathable gym training T-shirt.',
    'rating': 4.5,
    'reviews': 2,
  },
  {
    'id': 2,
    'name': 'Women Gym Leggings',
    'price': 999,
    'category': 'Women',
    'image': 'https://images.unsplash.com/photo-1506629905607-d9c297d2f5c5?w=600',
    'description': 'Stretchable leggings for daily workouts.',
    'rating': 4.0,
    'reviews': 1,
  },
  {
    'id': 3,
    'name': 'Sports Hoodie',
    'price': 1299,
    'category': 'Hoodies',
    'image': 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600',
    'description': 'Premium hoodie for training and casual wear.',
    'rating': 4.5,
    'reviews': 2,
  },
  {
    'id': 4,
    'name': 'Fitness T-Shirt',
    'price': 699,
    'category': 'T-shirts',
    'image': 'https://images.unsplash.com/photo-1581655353564-df123a1eb820?w=600',
    'description': 'Lightweight T-shirt for everyday fitness.',
    'rating': 4.0,
    'reviews': 1,
  },
  {
    'id': 5,
    'name': 'Women Sports Wear',
    'price': 1199,
    'category': 'Women',
    'image': 'https://images.unsplash.com/photo-1549060279-7e168fcee0c2?w=600',
    'description': 'Flexible sportswear for active lifestyles.',
    'rating': 4.5,
    'reviews': 2,
  },
  {
    'id': 6,
    'name': 'Men Workout Hoodie',
    'price': 1499,
    'category': 'Men',
    'image': 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600',
    'description': 'Comfortable workout hoodie.',
    'rating': 4.0,
    'reviews': 1,
  },
];

const trackingStages = [
  'Order Confirmed',
  'Processing',
  'Shipped',
  'Out for Delivery',
  'Delivered',
];

Widget productImage(String url) {
  return Image.network(
    url,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) =>
        const Center(child: Icon(Icons.checkroom, size: 55)),
  );
}

class FitFlexApp extends StatefulWidget {
  const FitFlexApp({super.key});

  @override
  State<FitFlexApp> createState() => _FitFlexAppState();
}

class _FitFlexAppState extends State<FitFlexApp> {
  bool splash = true;
  bool loggedIn = false;

  String customerName = '';
  String customerEmail = '';
  String customerPhone = '';

  final List<Map<String, dynamic>> cartItems = [];
  final List<Map<String, dynamic>> orders = [];
  final Set<int> wishlist = {};

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => splash = false);
    });
  }

  void login(String name, String email) {
    setState(() {
      customerName = name;
      customerEmail = email;
      loggedIn = true;
    });
  }

  void logout() {
    setState(() {
      loggedIn = false;
      cartItems.clear();
    });
  }

  void updateProfile(String name, String email, String phone) {
    setState(() {
      customerName = name;
      customerEmail = email;
      customerPhone = phone;
    });
  }

  void toggleWishlist(int id) {
    setState(() {
      if (wishlist.contains(id)) {
        wishlist.remove(id);
      } else {
        wishlist.add(id);
      }
    });
  }

  void addToCart(Map<String, dynamic> product, String size) {
    setState(() {
      final index = cartItems.indexWhere(
        (item) => item['id'] == product['id'] && item['size'] == size,
      );

      if (index >= 0) {
        cartItems[index]['quantity']++;
      } else {
        cartItems.add({
          ...product,
          'size': size,
          'quantity': 1,
        });
      }
    });
  }

  void updateQuantity(int index, int change) {
    setState(() {
      cartItems[index]['quantity'] += change;
      if (cartItems[index]['quantity'] <= 0) {
        cartItems.removeAt(index);
      }
    });
  }

  void removeItem(int index) {
    setState(() => cartItems.removeAt(index));
  }

  int get totalPrice => cartItems.fold(
        0,
        (sum, item) =>
            sum + (item['price'] as int) * (item['quantity'] as int),
      );

  void placeOrder(String name, String phone, String address) {
    final orderId =
        'FF${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final order = {
      'orderId': orderId,
      'name': name,
      'phone': phone,
      'address': address,
      'items': cartItems.map((e) => Map<String, dynamic>.from(e)).toList(),
      'total': totalPrice,
      'status': 0,
      'cancelled': false,
      'date': DateTime.now(),
    };

    setState(() {
      orders.insert(0, order);
      cartItems.clear();
    });
  }

  void cancelOrder(Map<String, dynamic> order) {
    setState(() => order['cancelled'] = true);
  }

  void updateOrderStatus(Map<String, dynamic> order) {
    setState(() {
      if (order['status'] < 4 && order['cancelled'] != true) {
        order['status']++;
      }
    });
  }

  void updateRating(int productId, double rating) {
    setState(() {
      final product = products.firstWhere((p) => p['id'] == productId);
      final oldRating = product['rating'] as double;
      final oldCount = product['reviews'] as int;

      product['rating'] =
          ((oldRating * oldCount) + rating) / (oldCount + 1);
      product['reviews'] = oldCount + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FITFLEX',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        colorScheme: const ColorScheme.dark(
          primary: lime,
          secondary: lime,
          surface: panel,
        ),
        useMaterial3: true,
      ),
      home: splash
          ? const SplashPage()
          : loggedIn
              ? HomePage(
                  customerName: customerName,
                  customerEmail: customerEmail,
                  customerPhone: customerPhone,
                  cartItems: cartItems,
                  orders: orders,
                  wishlist: wishlist,
                  addToCart: addToCart,
                  updateQuantity: updateQuantity,
                  removeItem: removeItem,
                  totalPrice: totalPrice,
                  logout: logout,
                  toggleWishlist: toggleWishlist,
                  updateProfile: updateProfile,
                  placeOrder: placeOrder,
                  cancelOrder: cancelOrder,
                  updateOrderStatus: updateOrderStatus,
                  updateRating: updateRating,
                )
              : AuthPage(onLogin: login),
    );
  }
}

// SPLASH SCREEN

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: dark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, color: lime, size: 85),
            SizedBox(height: 18),
            Text(
              'FITFLEX',
              style: TextStyle(
                color: lime,
                fontSize: 38,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'TRAIN HARD. LOOK STRONG.',
              style: TextStyle(letterSpacing: 2, color: Colors.white),
            ),
            SizedBox(height: 35),
            CircularProgressIndicator(color: lime),
          ],
        ),
      ),
    );
  }
}

// LOGIN AND SIGNUP

class AuthPage extends StatefulWidget {
  final Function(String, String) onLogin;

  const AuthPage({super.key, required this.onLogin});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isSignup = false;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void message(String value) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(value)));
  }

  void submit() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (isSignup && name.isEmpty) {
      message('Please enter your name');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      message('Enter a valid email');
      return;
    }

    if (password.length < 6) {
      message('Password must contain at least 6 characters');
      return;
    }

    widget.onLogin(
      isSignup ? name : (name.isEmpty ? 'FITFLEX User' : name),
      email,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(Icons.fitness_center, color: lime, size: 70),
              const SizedBox(height: 12),
              const Text(
                'FITFLEX',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const Text(
                'TRAIN HARD. LOOK STRONG.',
                style: TextStyle(color: lime),
              ),
              const SizedBox(height: 35),
              Text(
                isSignup ? 'CREATE ACCOUNT' : 'WELCOME BACK',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              if (isSignup) ...[
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
              ],
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: lime,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: submit,
                  child: Text(isSignup ? 'SIGN UP' : 'LOGIN'),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => isSignup = !isSignup),
                child: Text(
                  isSignup
                      ? 'Already have an account? Login'
                      : 'New user? Create an account',
                  style: const TextStyle(color: lime),
                ),
              ),
              const Text(
                'Demo authentication - no real account is created.',
                style: TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HOME PAGE

class HomePage extends StatefulWidget {
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final List<Map<String, dynamic>> cartItems;
  final List<Map<String, dynamic>> orders;
  final Set<int> wishlist;
  final Function(Map<String, dynamic>, String) addToCart;
  final Function(int, int) updateQuantity;
  final Function(int) removeItem;
  final int totalPrice;
  final VoidCallback logout;
  final Function(int) toggleWishlist;
  final Function(String, String, String) updateProfile;
  final Function(String, String, String) placeOrder;
  final Function(Map<String, dynamic>) cancelOrder;
  final Function(Map<String, dynamic>) updateOrderStatus;
  final Function(int, double) updateRating;

  const HomePage({
    super.key,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.cartItems,
    required this.orders,
    required this.wishlist,
    required this.addToCart,
    required this.updateQuantity,
    required this.removeItem,
    required this.totalPrice,
    required this.logout,
    required this.toggleWishlist,
    required this.updateProfile,
    required this.placeOrder,
    required this.cancelOrder,
    required this.updateOrderStatus,
    required this.updateRating,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final searchController = TextEditingController();
  String selectedCategory = 'All';

  final categories = [
    'All',
    'Men',
    'Women',
    'T-shirts',
    'Leggings',
    'Hoodies',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = products.where((product) {
      final search = searchController.text.toLowerCase();
      final matchesSearch =
          product['name'].toString().toLowerCase().contains(search);
      final matchesCategory = selectedCategory == 'All' ||
          product['category'] == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FITFLEX',
          style: TextStyle(color: lime, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WishlistPage(
                    wishlist: widget.wishlist,
                    toggleWishlist: widget.toggleWishlist,
                    addToCart: widget.addToCart,
                    updateRating: widget.updateRating,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.local_shipping_outlined),
            onPressed: openOrders,
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: openCart,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: openProfile,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${widget.customerName}!',
                  style: const TextStyle(color: lime, fontSize: 17),
                ),
                const SizedBox(height: 8),
                const Text(
                  'TRAIN HARD.\nLOOK STRONG.',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search gym wear...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        setState(() {});
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    selectedColor: lime,
                    onSelected: (_) {
                      setState(() => selectedCategory = category);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'OUR COLLECTION',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(child: Text('No products found'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      final isFavourite =
                          widget.wishlist.contains(product['id']);

                      return GestureDetector(
                        onTap: () => openProduct(product),
                        child: Card(
                          color: panel,
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    productImage(product['image']),
                                    Positioned(
                                      right: 5,
                                      top: 5,
                                      child: IconButton(
                                        onPressed: () {
                                          widget.toggleWishlist(product['id']);
                                          setState(() {});
                                        },
                                        icon: Icon(
                                          isFavourite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFavourite
                                              ? Colors.red
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(9),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product['name'],
                                      maxLines: 2,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '₹${product['price']}',
                                      style: const TextStyle(
                                        color: lime,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 16,
                                        ),
                                        Text(
                                          '${product['rating'].toStringAsFixed(1)} (${product['reviews']})',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void openProduct(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          isFavourite: widget.wishlist.contains(product['id']),
          addToCart: widget.addToCart,
          toggleWishlist: widget.toggleWishlist,
          updateRating: widget.updateRating,
        ),
      ),
    );
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          cartItems: widget.cartItems,
          totalPrice: widget.totalPrice,
          updateQuantity: widget.updateQuantity,
          removeItem: widget.removeItem,
          placeOrder: widget.placeOrder,
        ),
      ),
    );
  }

  void openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrdersPage(
          orders: widget.orders,
          cancelOrder: widget.cancelOrder,
          updateOrderStatus: widget.updateOrderStatus,
        ),
      ),
    );
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          name: widget.customerName,
          email: widget.customerEmail,
          phone: widget.customerPhone,
          updateProfile: widget.updateProfile,
          logout: widget.logout,
        ),
      ),
    );
  }
}

// PRODUCT DETAILS AND RATINGS

class ProductDetailsPage extends StatefulWidget {
  final Map<String, dynamic> product;
  final bool isFavourite;
  final Function(Map<String, dynamic>, String) addToCart;
  final Function(int) toggleWishlist;
  final Function(int, double) updateRating;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.isFavourite,
    required this.addToCart,
    required this.toggleWishlist,
    required this.updateRating,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  String selectedSize = 'M';
  late bool favourite;

  @override
  void initState() {
    super.initState();
    favourite = widget.isFavourite;
  }

  void rateProduct() {
    double selectedRating = 5;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Rate this product'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Select your rating'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        onPressed: () {
                          updateDialog(() => selectedRating = index + 1.0);
                        },
                        icon: Icon(
                          Icons.star,
                          color: index < selectedRating
                              ? Colors.amber
                              : Colors.grey,
                        ),
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: () {
                    widget.updateRating(
                      widget.product['id'],
                      selectedRating,
                    );
                    Navigator.pop(dialogContext);
                    setState(() {});
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Thank you for rating!'),
                      ),
                    );
                  },
                  child: const Text('SUBMIT'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => favourite = !favourite);
              widget.toggleWishlist(product['id']);
            },
            icon: Icon(
              favourite ? Icons.favorite : Icons.favorite_border,
              color: favourite ? Colors.red : Colors.white,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SizedBox(
            height: 300,
            child: productImage(product['image']),
          ),
          const SizedBox(height: 20),
          Text(
            product['name'],
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '₹${product['price']}',
            style: const TextStyle(
              color: lime,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber),
              Text(
                '${(product['rating'] as num).toStringAsFixed(1)} / 5 (${product['reviews']} reviews)',
              ),
            ],
          ),
          TextButton.icon(
            onPressed: rateProduct,
            icon: const Icon(Icons.rate_review, color: lime),
            label: const Text('WRITE A REVIEW'),
          ),
          const SizedBox(height: 12),
          Text(product['description']),
          const SizedBox(height: 25),
          const Text('SELECT SIZE'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: ['S', 'M', 'L', 'XL'].map((size) {
              return ChoiceChip(
                label: Text(size),
                selected: selectedSize == size,
                selectedColor: lime,
                onSelected: (_) => setState(() => selectedSize = size),
              );
            }).toList(),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: lime,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () {
              widget.addToCart(product, selectedSize);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to Cart!')),
              );
            },
            child: const Text('ADD TO CART'),
          ),
        ],
      ),
    );
  }
}

// WISHLIST

class WishlistPage extends StatelessWidget {
  final Set<int> wishlist;
  final Function(int) toggleWishlist;
  final Function(Map<String, dynamic>, String) addToCart;
  final Function(int, double) updateRating;

  const WishlistPage({
    super.key,
    required this.wishlist,
    required this.toggleWishlist,
    required this.addToCart,
    required this.updateRating,
  });

  @override
  Widget build(BuildContext context) {
    final favourites =
        products.where((p) => wishlist.contains(p['id'])).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist')),
      body: favourites.isEmpty
          ? const Center(child: Text('Your wishlist is empty'))
          : ListView.builder(
              itemCount: favourites.length,
              itemBuilder: (context, index) {
                final product = favourites[index];

                return Card(
                  color: panel,
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: SizedBox(
                      width: 60,
                      child: productImage(product['image']),
                    ),
                    title: Text(product['name']),
                    subtitle: Text('₹${product['price']}'),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        toggleWishlist(product['id']);
                        Navigator.pop(context);
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsPage(
                            product: product,
                            isFavourite: true,
                            addToCart: addToCart,
                            toggleWishlist: toggleWishlist,
                            updateRating: updateRating,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

// PROFILE

class ProfilePage extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final Function(String, String, String) updateProfile;
  final VoidCallback logout;

  const ProfilePage({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.updateProfile,
    required this.logout,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
    phoneController = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void saveProfile() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid name and email')),
      );
      return;
    }

    if (phone.isNotEmpty &&
        !RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid 10 digit mobile number'),
        ),
      );
      return;
    }

    widget.updateProfile(name, email, phone);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: lime,
              child: Icon(
                Icons.person,
                size: 55,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Text('FULL NAME'),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 18),
          const Text('EMAIL'),
          const SizedBox(height: 8),
          TextField(
            controller: emailController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email),
            ),
          ),
          const SizedBox(height: 18),
          const Text('MOBILE NUMBER'),
          const SizedBox(height: 8),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.phone),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: lime,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: saveProfile,
            child: const Text('SAVE PROFILE'),
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: widget.logout,
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text('LOGOUT'),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'FITFLEX | TRAIN HARD. LOOK STRONG.',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

// CART

class CartPage extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;
  final int totalPrice;
  final Function(int, int) updateQuantity;
  final Function(int) removeItem;
  final Function(String, String, String) placeOrder;

  const CartPage({
    super.key,
    required this.cartItems,
    required this.totalPrice,
    required this.updateQuantity,
    required this.removeItem,
    required this.placeOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cartItems.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];

                      return Card(
                        color: panel,
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text(item['name']),
                          subtitle: Text(
                            'Size: ${item['size']} | ₹${item['price']}',
                          ),
                          trailing: SizedBox(
                            width: 145,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      updateQuantity(index, -1),
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                  ),
                                ),
                                Text('${item['quantity']}'),
                                IconButton(
                                  onPressed: () =>
                                      updateQuantity(index, 1),
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => removeItem(index),
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Total: ₹$totalPrice',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: lime,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CheckoutPage(
                                  cartItems: cartItems,
                                  totalPrice: totalPrice,
                                  placeOrder: placeOrder,
                                ),
                              ),
                            );
                          },
                          child: const Text('PROCEED TO CHECKOUT'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// CHECKOUT - CORRECTED

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final int totalPrice;
  final Function(String, String, String) placeOrder;

  const CheckoutPage({
    super.key,
    required this.cartItems,
    required this.totalPrice,
    required this.placeOrder,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void submitOrder() {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();

    if (name.isEmpty) {
      showMessage('Please enter your name');
      return;
    }

    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone)) {
      showMessage('Enter valid 10-digit mobile number');
      return;
    }

    if (address.isEmpty) {
      showMessage('Please enter delivery address');
      return;
    }

    widget.placeOrder(name, phone, address);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const OrderPlacedPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'DELIVERY DETAILS',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Delivery Address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          const ListTile(
            leading: Icon(Icons.money, color: lime),
            title: Text('Cash on Delivery'),
            subtitle: Text('Demo payment'),
          ),
          const Divider(),
          Text(
            'Total Amount: ₹${widget.totalPrice}',
            style: const TextStyle(
              color: lime,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: lime,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: submitOrder,
            child: const Text('PLACE ORDER'),
          ),
        ],
      ),
    );
  }
}

// ORDER PLACED

class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                color: lime,
                size: 90,
              ),
              const SizedBox(height: 20),
              const Text(
                'ORDER PLACED!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text('Thank you for shopping with FITFLEX.'),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: lime,
                  foregroundColor: Colors.black,
                ),
                onPressed: () {
                  Navigator.of(context).popUntil(
                    (route) => route.isFirst,
                  );
                },
                child: const Text('CONTINUE SHOPPING'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ORDER HISTORY AND CANCELLATION

class OrdersPage extends StatelessWidget {
  final List<Map<String, dynamic>> orders;
  final Function(Map<String, dynamic>) cancelOrder;
  final Function(Map<String, dynamic>) updateOrderStatus;

  const OrdersPage({
    super.key,
    required this.orders,
    required this.cancelOrder,
    required this.updateOrderStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? const Center(child: Text('No orders yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                final cancelled = order['cancelled'] == true;
                final status = order['status'] as int;

                return Card(
                  color: panel,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order['orderId']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Total: ₹${order['total']}'),
                        const SizedBox(height: 6),
                        Text(
                          cancelled
                              ? 'Cancelled'
                              : trackingStages[status],
                          style: TextStyle(
                            color: cancelled ? Colors.red : lime,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TrackingPage(
                                        order: order,
                                        updateOrderStatus:
                                            updateOrderStatus,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('TRACK ORDER'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!cancelled && status < 2)
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (dialogContext) =>
                                          AlertDialog(
                                        title: const Text('Cancel Order?'),
                                        content: const Text(
                                          'Are you sure you want to cancel this order?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dialogContext),
                                            child: const Text('NO'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              cancelOrder(order);
                                              Navigator.pop(dialogContext);
                                            },
                                            child: const Text(
                                              'YES, CANCEL',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'CANCEL ORDER',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ),
                          ],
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

// ORDER TRACKING

class TrackingPage extends StatefulWidget {
  final Map<String, dynamic> order;
  final Function(Map<String, dynamic>) updateOrderStatus;

  const TrackingPage({
    super.key,
    required this.order,
    required this.updateOrderStatus,
  });

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final status = order['status'] as int;
    final cancelled = order['cancelled'] == true;
    final items = order['items'] as List;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Tracking')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'YOUR ORDER',
            style: TextStyle(
              color: lime,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text('Order ID: ${order['orderId']}'),
          const SizedBox(height: 10),
          Text(
            cancelled ? 'Order Cancelled' : trackingStages[status],
            style: TextStyle(
              color: cancelled ? Colors.red : lime,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'TRACKING TIMELINE',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          if (cancelled)
            const ListTile(
              leading: Icon(Icons.cancel, color: Colors.red),
              title: Text('Order Cancelled'),
            )
          else
            ...List.generate(trackingStages.length, (index) {
              final completed = index <= status;
              final icons = [
                Icons.receipt_long,
                Icons.inventory_2,
                Icons.local_shipping,
                Icons.delivery_dining,
                Icons.check_circle,
              ];

              return Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Row(
                  children: [
                    Icon(
                      icons[index],
                      color: completed ? lime : Colors.grey,
                      size: 28,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        trackingStages[index],
                        style: TextStyle(
                          color: completed ? Colors.white : Colors.grey,
                          fontWeight: completed
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (completed)
                      const Icon(Icons.check_circle, color: lime),
                  ],
                ),
              );
            }),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'DELIVERY DETAILS',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text('Customer: ${order['name']}'),
          Text('Mobile: ${order['phone']}'),
          Text('Address: ${order['address']}'),
          const SizedBox(height: 15),
          const Text(
            'ORDER ITEMS',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                '${item['name']} | Size ${item['size']} | Qty ${item['quantity']}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Total: ₹${order['total']}',
            style: const TextStyle(
              color: lime,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),
          if (!cancelled && status < 4)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: lime,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                widget.updateOrderStatus(order);
                setState(() {});
              },
              child: const Text('UPDATE DEMO TRACKING STATUS'),
            ),
          const SizedBox(height: 10),
          const Text(
            'Demo tracking only. Status updates are simulated, not connected to a courier.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
