import 'package:flutter/material.dart';
import '../../models/producto_model.dart';

class ProductoDetailScreen extends StatelessWidget {
  final Producto producto;
  const ProductoDetailScreen({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(producto.nombre), backgroundColor: Colors.brown, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Nombre: ${producto.nombre}', style: const TextStyle(fontSize: 18)),
            Text('Precio: \$${producto.precio}', style: const TextStyle(fontSize: 18)),
            Text('Stock: ${producto.stock}', style: const TextStyle(fontSize: 18)),
            Text('Categoría: ${producto.categoria}', style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}