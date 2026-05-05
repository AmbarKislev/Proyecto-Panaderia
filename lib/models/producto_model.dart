import 'package:cloud_firestore/cloud_firestore.dart';

class Producto {
  String id;
  String nombre;
  double precio;
  int stock;
  String categoria;
  DateTime fechaRegistro;

  Producto({
    this.id = '',
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.categoria,
    required this.fechaRegistro,
  });

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'fechaRegistro': Timestamp.fromDate(fechaRegistro),
    };
  }

  factory Producto.fromMap(String id, Map<String, dynamic> map) {
    return Producto(
      id: id,
      nombre: map['nombre'] ?? '',
      precio: (map['precio'] ?? 0).toDouble(),
      stock: map['stock'] ?? 0,
      categoria: map['categoria'] ?? '',
      fechaRegistro: (map['fechaRegistro'] as Timestamp).toDate(),
    );
  }
}