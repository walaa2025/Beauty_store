import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String? category;
  final bool isFavorite;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.category,
    this.isFavorite = false,
  });

  @override
  List<Object?> get props => [id, name, description, price, imageUrl, category, isFavorite];
}
