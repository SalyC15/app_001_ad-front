import 'dart:convert';

import 'package:app_001_ad/models/products.dart';

import 'package:http/http.dart' as http;

class ProductService {
  // CONFIGURACIÓN DEL SERVIDOR: Modifica esta IP y puerto para conectarte al servidor de tu red local.
  // Evita usar 'localhost' en el dispositivo móvil/emulador para que pueda comunicarse con otros equipos de la red.
  static const String baseUrl = "http://192.168.100.185:5050/api";
  final String url = "$baseUrl/Product";

  Future<List<Products>> getProducts() async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        List datos = jsonDecode(response.body);
        return datos.map((e) => Products.fromJson(e)).toList();
      } else {
        throw Exception('Error del servidor (${response.statusCode}): No se pudo cargar la lista de productos.');
      }
    } catch (e) {
      if (e is http.ClientException || e.toString().contains('SocketException')) {
        throw Exception('Error de red: No se pudo conectar al servidor. Verifique que la dirección IP/puerto de la API sea correcta y que el servidor esté activo.');
      }
      rethrow;
    }
  }

  Future<void> createProduct(Products product) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Error del servidor (${response.statusCode}): No se pudo crear el producto.');
      }
    } catch (e) {
      if (e is http.ClientException || e.toString().contains('SocketException')) {
        throw Exception('Error de red: No se pudo conectar al servidor al intentar guardar el producto.');
      }
      rethrow;
    }
  }

  Future<void> updateProduct(Products product) async {
    try {
      final response = await http.put(
        Uri.parse('$url/${product.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );
      if (response.statusCode != 200 && response.statusCode != 201 && response.statusCode != 204) {
        throw Exception('Error del servidor (${response.statusCode}): No se pudo actualizar el producto.');
      }
    } catch (e) {
      if (e is http.ClientException || e.toString().contains('SocketException')) {
        throw Exception('Error de red: No se pudo conectar al servidor al intentar actualizar el producto.');
      }
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      final response = await http.delete(Uri.parse('$url/$id'));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Error del servidor (${response.statusCode}): No se pudo eliminar el producto.');
      }
    } catch (e) {
      if (e is http.ClientException || e.toString().contains('SocketException')) {
        throw Exception('Error de red: No se pudo conectar al servidor al intentar eliminar el producto.');
      }
      rethrow;
    }
  }
}