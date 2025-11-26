import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<bool> _handleErrorResponse(
      BuildContext context, http.Response res, String currentRoute) async {
    if (res.statusCode == 401 || res.statusCode == 403) {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('last_attempted_route', currentRoute);
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/login-required');
      }
      return true;
    }
    return false;
  }

  Future<Map<String, dynamic>> createPaciente(BuildContext context, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/pacientes');
    final headers = await _headers();

    final res = await http.post(url, headers: headers, body: jsonEncode(data));

    final treated = await _handleErrorResponse(context, res, '/patient-form');
    if (treated) return {'success': false, 'message': 'Requisição não autorizada.'};

    if (res.statusCode == 201) {
      return {'success': true, 'message': 'Paciente criado com sucesso.'};
    }

    try {
      final body = jsonDecode(res.body);
      if (body is Map && body.containsKey('errors')) {
        final errs = body['errors'] as Map<String, dynamic>;
        final first = errs.entries.map((e) => (e.value is List ? (e.value as List).join(', ') : e.value.toString())).join(' / ');
        return {'success': false, 'message': first};
      } else if (body is Map && body.containsKey('message')) {
        return {'success': false, 'message': body['message']};
      } else if (body is Map && body.containsKey('error')) {
        return {'success': false, 'message': body['error']};
      } else {
        return {'success': false, 'message': 'Erro ao criar paciente (status ${res.statusCode}).'};
      }
    } catch (_) {
      return {'success': false, 'message': 'Erro ao criar paciente (status ${res.statusCode}).'};
    }
  }

  Future<List<dynamic>> getPacientes(BuildContext context) async {
    final url = Uri.parse('$baseUrl/pacientes');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);
    
    final treated = await _handleErrorResponse(context, res, '/patient-list');
    if (treated) return [];
    
    if (res.statusCode == 200) {
      try {
        return jsonDecode(res.body) as List<dynamic>;
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  Future<bool> deletePaciente(BuildContext context, int id) async {
    final url = Uri.parse('$baseUrl/pacientes/$id');
    final headers = await _headers();
    final res = await http.delete(url, headers: headers);
    
    final treated = await _handleErrorResponse(context, res, '/patient-list');
    if (treated) return false;
    
    return res.statusCode == 200;
  }

  Future<Map<String, dynamic>?> getPacienteById(BuildContext context, int id) async {
    final url = Uri.parse('$baseUrl/pacientes/$id');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);
    
    final treated = await _handleErrorResponse(context, res, '/patient-details');
    if (treated) return null;
    
    if (res.statusCode == 200) {
      try {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> updatePaciente(BuildContext context, int id, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/pacientes/$id');
    final headers = await _headers();

    final res = await http.put(url, headers: headers, body: jsonEncode(data));

    final treated = await _handleErrorResponse(context, res, '/patient-edit');
    if (treated) return {'success': false, 'message': 'Requisição não autorizada.'};

    if (res.statusCode == 200) {
      return {'success': true, 'message': 'Paciente atualizado com sucesso.'};
    }

    try {
      final body = jsonDecode(res.body);
      if (body is Map && body.containsKey('errors')) {
        final errs = body['errors'] as Map<String, dynamic>;
        final first = errs.entries.map((e) => (e.value is List ? (e.value as List).join(', ') : e.value.toString())).join(' / ');
        return {'success': false, 'message': first};
      } else if (body is Map && body.containsKey('message')) {
        return {'success': false, 'message': body['message']};
      } else if (body is Map && body.containsKey('error')) {
        return {'success': false, 'message': body['error']};
      } else {
        return {'success': false, 'message': 'Erro ao atualizar paciente (status ${res.statusCode}).'};
      }
    } catch (_) {
      return {'success': false, 'message': 'Erro ao atualizar paciente (status ${res.statusCode}).'};
    }
  }

  Future<Map<String, dynamic>> calculatePrescription(
      BuildContext context, int patientId, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/pacientes/$patientId/calcular-prescricao');
    final headers = await _headers();

    final res = await http.post(url, headers: headers, body: jsonEncode(data));

    final treated = await _handleErrorResponse(context, res, '/insulin-calculation');
    if (treated) return {'success': false, 'message': 'Requisição não autorizada.'};

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    try {
      final body = jsonDecode(res.body);
      return {
        'success': false, 
        'message': body['message'] ?? body['error'] ?? 'Erro ao calcular prescrição'
      };
    } catch (_) {
      return {'success': false, 'message': 'Erro ao calcular prescrição (status ${res.statusCode}).'};
    }
  }

  Future<List<dynamic>> getPrescriptions(BuildContext context) async {
    final url = Uri.parse('$baseUrl/prescricoes');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);
    
    final treated = await _handleErrorResponse(context, res, '/follow-up');
    if (treated) return [];
    
    if (res.statusCode == 200) {
      try {
        return jsonDecode(res.body) as List<dynamic>;
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  Future<Map<String, dynamic>?> getPatientPrescription(BuildContext context, int patientId) async {
    final url = Uri.parse('$baseUrl/pacientes/$patientId/prescricao');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);
    
    final treated = await _handleErrorResponse(context, res, '/prescription');
    if (treated) return null;
    
    if (res.statusCode == 200) {
      try {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<List<dynamic>> getMyPrescriptions(BuildContext context) async {
    final url = Uri.parse('$baseUrl/prescricoes/minhas');
    final headers = await _headers();
    final res = await http.get(url, headers: headers);
    
    final treated = await _handleErrorResponse(context, res, '/follow-up');
    if (treated) return [];
    
    if (res.statusCode == 200) {
      try {
        return jsonDecode(res.body) as List<dynamic>;
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  Future<bool> deletePrescription(BuildContext context, int prescriptionId) async {
    final url = Uri.parse('$baseUrl/prescricoes/$prescriptionId');
    final headers = await _headers();
    final res = await http.delete(url, headers: headers);
    
    final treated = await _handleErrorResponse(context, res, '/follow-up');
    if (treated) return false;
    
    return res.statusCode == 200;
  }
}