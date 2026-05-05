import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  Usuario? _usuarioData;
  bool _isLoading = false;

  User? get user => _user;
  Usuario? get usuarioData => _usuarioData;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      if (user != null) {
        _cargarUsuarioData(user.uid);
      } else {
        _usuarioData = null;
      }
      notifyListeners();
    });
  }

  Future<void> _cargarUsuarioData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('usuarios').doc(uid).get();
      if (doc.exists) {
        _usuarioData = Usuario.fromMap(uid, doc.data() as Map<String, dynamic>);
      }
      notifyListeners();
    } catch (e) {
      print('Error cargando usuario: $e');
    }
  }

  Future<bool> register(String nombre, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Crear usuario en Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Guardar datos adicionales en Firestore
      Usuario nuevoUsuario = Usuario(
        id: userCredential.user!.uid,
        nombre: nombre,
        email: email,
        fechaRegistro: DateTime.now(),
      );

      await _firestore.collection('usuarios').doc(userCredential.user!.uid).set(nuevoUsuario.toMap());

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error en registro: $e');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error en login: $e');
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }
}