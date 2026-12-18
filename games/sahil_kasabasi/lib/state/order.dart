class Order {
  const Order({
    required this.customer,
    required this.items,
    required this.coins,
    required this.stars,
  });

  final String customer;
  final List<String> items;
  final int coins;
  final int stars;

  Map<String, dynamic> toJson() => {
    'customer': customer,
    'items': items,
    'coins': coins,
    'stars': stars,
  };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    customer: j['customer'] as String,
    items: (j['items'] as List).cast<String>(),
    coins: j['coins'] as int,
    stars: j['stars'] as int,
  );
}
