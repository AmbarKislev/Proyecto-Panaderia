import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/producto_model.dart';
import '../../providers/producto_provider.dart';

class ProductoEditScreen extends StatefulWidget {
  final Producto producto;
  const ProductoEditScreen({super.key, required this.producto});

  @override
  State<ProductoEditScreen> createState() => _ProductoEditScreenState();
}

class _ProductoEditScreenState extends State<ProductoEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _precioController;
  late final TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.producto.nombre);
    _precioController = TextEditingController(text: widget.producto.precio.toString());
    _stockController = TextEditingController(text: widget.producto.stock.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Producto'), backgroundColor: Colors.brown, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nombreController, decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: 10),
              TextFormField(controller: _precioController, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              TextFormField(controller: _stockController, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _actualizar,
                child: const Text('Actualizar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _actualizar() async {
    if (_formKey.currentState!.validate()) {
      final productoActualizado = Producto(
        id: widget.producto.id,
        nombre: _nombreController.text,
        precio: double.parse(_precioController.text),
        stock: int.parse(_stockController.text),
        categoria: widget.producto.categoria,
        fechaRegistro: widget.producto.fechaRegistro,
      );
      await Provider.of<ProductoProvider>(context, listen: false).actualizarProducto(widget.producto.id, productoActualizado);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    super.dispose();
  }
}