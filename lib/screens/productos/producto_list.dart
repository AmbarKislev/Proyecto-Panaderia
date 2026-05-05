import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/producto_provider.dart';
import 'producto_create.dart';
import 'producto_edit.dart';
import 'producto_detail.dart';

class ProductoListScreen extends StatefulWidget {
  const ProductoListScreen({super.key});

  @override
  State<ProductoListScreen> createState() => _ProductoListScreenState();
}

class _ProductoListScreenState extends State<ProductoListScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar productos al abrir la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductoProvider>(context, listen: false).cargarProductos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Productos'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              provider.cargarProductos();
            },
            tooltip: 'Refrescar',
          ),
        ],
      ),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductoCreateScreen()),
          );
          if (result == true) {
            provider.cargarProductos();
          }
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.brown,
        tooltip: 'Agregar Producto',
      ),
    );
  }

  Widget _buildBody(ProductoProvider provider) {
    // Mostrar indicador de carga
    if (provider.cargando) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.brown),
            ),
            SizedBox(height: 20),
            Text('Cargando productos...'),
          ],
        ),
      );
    }

    // Mostrar error si ocurre
    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 20),
            Text('Error: ${provider.error}'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => provider.cargarProductos(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                foregroundColor: Colors.white,
              ),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    // Mostrar mensaje si no hay productos
    if (provider.productos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 20),
            Text(
              'No hay productos registrados',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 10),
            Text(
              'Presiona el botón + para agregar',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Mostrar lista de productos
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: provider.productos.length,
      itemBuilder: (context, index) {
        final producto = provider.productos[index];
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.brown,
              radius: 25,
              child: Text(
                producto.nombre[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              producto.nombre,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                Text(
                  'Precio: \$${producto.precio.toStringAsFixed(2)} MXN',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'Stock: ${producto.stock} unidades',
                  style: TextStyle(
                    fontSize: 12,
                    color: producto.stock < 5 ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Botón Ver Detalle
                IconButton(
                  icon: const Icon(Icons.visibility, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductoDetailScreen(producto: producto),
                      ),
                    );
                  },
                  tooltip: 'Ver detalle',
                ),
                // Botón Editar
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductoEditScreen(producto: producto),
                      ),
                    );
                    if (result == true) {
                      provider.cargarProductos();
                    }
                  },
                  tooltip: 'Editar',
                ),
                // Botón Eliminar
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    _confirmarEliminacion(context, provider, producto.id, producto.nombre);
                  },
                  tooltip: 'Eliminar',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmarEliminacion(
    BuildContext context,
    ProductoProvider provider,
    String id,
    String nombre,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de eliminar "$nombre"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.eliminarProducto(id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"$nombre" eliminado'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}