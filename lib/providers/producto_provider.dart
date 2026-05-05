import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto_model.dart';

class ProductoProvider extends ChangeNotifier {
  final CollectionReference _productosRef = 
      FirebaseFirestore.instance.collection('productos');

  List<Producto> _productos = [];
  List<Producto> get productos => _productos;

  bool _cargando = false;
  bool get cargando => _cargando;

  String? _error;
  String? get error => _error;

  Future<void> cargarProductos() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      QuerySnapshot snapshot = await _productosRef.get();
      _productos = snapshot.docs.map((doc) => 
          Producto.fromMap(doc.id, doc.data() as Map<String, dynamic>)
      ).toList();
      _cargando = false;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _error = 'Error cargando productos: $e';
      notifyListeners();
    }
  }

  Future<bool> agregarProducto(Producto producto) async {
    _cargando = true;
    notifyListeners();

    try {
      await _productosRef.add(producto.toMap());
      await cargarProductos();
      return true;
    } catch (e) {
      _cargando = false;
      _error = 'Error agregando producto: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarProducto(String id, Producto producto) async {
    _cargando = true;
    notifyListeners();

    try {
      await _productosRef.doc(id).update(producto.toMap());
      await cargarProductos();
      return true;
    } catch (e) {
      _cargando = false;
      _error = 'Error actualizando producto: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarProducto(String id) async {
    _cargando = true;
    notifyListeners();

    try {
      await _productosRef.doc(id).delete();
      await cargarProductos();
      return true;
    } catch (e) {
      _cargando = false;
      _error = 'Error eliminando producto: $e';
      notifyListeners();
      return false;
    }
  }
}