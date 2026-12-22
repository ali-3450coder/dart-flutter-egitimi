class Product {
  final String name;
  final int price;

  Product(this.name, this.price);

  bool get affordable => price <= 10;
}

void main() {
  final product = Product('Çay', 8);
  print(product.name);
  print(product.price);
  print(product.affordable);
}
