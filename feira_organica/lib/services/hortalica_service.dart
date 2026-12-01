import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HortalicaService {

  static String get baseUrl {
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    return 'http://$host:3000/hortalicas';
  }

  static Future<http.Response> excluirHortalica(String id) async {
    final url = Uri.parse('$baseUrl/$id');
    return await http.delete(url);
  }


  static Future<http.Response> atualizarHortalica(
      String id, Map<String, dynamic> hortalica) async {
    final url = Uri.parse('$baseUrl/$id');
    return await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(hortalica),
    );
  }


  static Future<http.Response> cadastrarHortalica(
      Map<String, dynamic> hortalica) async {
    final url = Uri.parse(baseUrl);
    return await http.post(
      url,
      headers: {'Content-Type' : 'application/json'},
      body: jsonEncode(hortalica),
    );
  }

  static Future<http.Response> listarHortalicas() async {
    final url = Uri.parse(baseUrl);
    final response = await http.get(url);
    return response;
  }

}