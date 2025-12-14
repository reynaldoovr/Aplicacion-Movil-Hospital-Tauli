import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/pacient.dart';
import '../models/protocol.dart';
import '../models/intervencio_resum.dart';
import '../models/intervencio_detail.dart';
import '../models/intervencio_create.dart';
import '../models/tancar_intervencio.dart';
import '../models/tractament.dart';
import '../models/event_create.dart';
import '../models/registre_intervencio.dart';
import '../models/pas_protocol.dart';
import '../models/causa_intervencio.dart';

class ApiService {
  final String _baseUrl;

  ApiService({String? baseUrl}) : _baseUrl = baseUrl ?? 'https://backendapptauli-production.up.railway.app/api';

  Future<List<Pacient>> fetchPacients() async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/pacient'));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        return data.map((e) => Pacient.fromJson(e)).toList();
      }
      throw ApiException('Error al cargar los pacientes', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición de pacientes', 500, e.toString());
    }
  }

  Future<List<Protocol>> fetchProtocols() async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/protocols'));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        return data.map((e) => Protocol.fromJson(e)).toList();
      }
      throw ApiException('Error al cargar los protocolos', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición de protocolos', 500, e.toString());
    }
  }

  Future<Protocol> fetchProtocol(int id) async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/protocols/$id'));
      if (res.statusCode == 200) {
        return Protocol.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al cargar el protocolo', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición del protocolo', 500, e.toString());
    }
  }

  Future<List<IntervencioResumDto>> fetchIntervencions() async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/intervencions'));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        return data.map((e) => IntervencioResumDto.fromJson(e)).toList();
      }
      throw ApiException('Error al cargar las intervenciones', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición de intervenciones', 500, e.toString());
    }
  }

  Future<IntervencioDetailDto> fetchIntervencioDetail(int id) async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/intervencions/$id'));
      if (res.statusCode == 200) {
        return IntervencioDetailDto.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al cargar el detalle de la intervención', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición del detalle de la intervención', 500, e.toString());
    }
  }

  Future<Pacient> createPacient(String? nom, String? cognoms) async {
    final endpoint = '/pacient/urgencia';

    try {
      final res = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
      );

      if (res.statusCode == 201) {
        return Pacient.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al crear el paciente', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición de creación de paciente', 500, e.toString());
    }
  }

  Future<IntervencioDetailDto> createIntervencio(Map<String, dynamic> body) async {
    final endpoint = '/intervencions';
    
    try {
      final protocolEndpoint = '/protocols/${body['protocolId']}';
      
      final protocolCheck = await http.get(
        Uri.parse('$_baseUrl$protocolEndpoint'),
      );
      
      final pacient = await createPacient(null, null);

      final requestBody = {
        'pacientId': pacient.id,
        'protocolId': body['protocolId'],
        'edat': body['edat'], 
        'mesos': body['mesos'], 
        'pes': body['pes'], 
        'temperatura': body['temperatura'],
        'ritmeInicial': body['ritmeInicial'],
        'box': body['box'],
      };

     

      final res = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      if (res.statusCode == 201) {
        return IntervencioDetailDto.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al crear la intervención', res.statusCode, res.body);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petición de creación de intervención', 500, e.toString());
    }
  }

  Future<void> registrarEvent(int intervencioId, Map<String, dynamic> body) async {
    final endpoint = '/intervencions/$intervencioId/events';
    
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (res.statusCode != 201) {
        throw ApiException('Error al registrar el evento', res.statusCode, res.body);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petición de registro de evento', 500, e.toString());
    }
  }

  Future<Pacient> updatePacient(int id, String nom, String cognoms) async {
    final endpoint = '/pacient/$id/dades';
    final body = {
      'nom': nom,
      'cognoms': cognoms,
    };

    try {
      final res = await http.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (res.statusCode == 200) {
        return Pacient.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al actualizar el paciente', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición de actualización de paciente', 500, e.toString());
    }
  }

  Future<RegistreIntervencioDto> closeIntervencio(int id, Map<String, dynamic> body) async {
    final endpoint = '/intervencions/$id/tancar';
    
    
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      
      
      if (res.statusCode == 200) {
        return RegistreIntervencioDto.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al cerrar la intervención', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición de cierre de intervención', 500, e.toString());
    }
  }

  Future<RegistreIntervencioDto> fetchRegistreIntervencio(int id) async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/intervencions/$id/registre'));
      if (res.statusCode == 200) {
        return RegistreIntervencioDto.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al cargar el registro de la intervención', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición del registro de intervención', 500, e.toString());
    }
  }

  Future<List<TractamentDto>> fetchTractaments(int intervId) async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/tractaments/intervencio/$intervId'));
      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
        return data.map((e) => TractamentDto.fromJson(e as Map<String, dynamic>)).toList();
      }
      throw ApiException('Error al cargar los tratamientos', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error en la petición de tratamientos', 500, e.toString());
    }
  }

  Future<PasProtocolDto?> getPasActual(int intervencioId) async {
    final endpoint = '/intervencions/$intervencioId/pas-actual';
    
    try {
      final res = await http.get(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        final responseBody = res.body.trim();
        if (responseBody.isEmpty || responseBody == 'null') {
          return null; 
        }
        return PasProtocolDto.fromJson(json.decode(responseBody));
      }
      throw ApiException('Error al obtener el paso actual', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error al obtener el paso actual', 500, e.toString());
    }
  }

  Future<PasProtocolDto?> getSeguenPas(int intervencioId) async {
    final endpoint = '/intervencions/$intervencioId/seguen-pas';
    
    try {
      final res = await http.get(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        final responseBody = res.body.trim();
        if (responseBody.isEmpty || responseBody == 'null') {
          return null; 
        }
        return PasProtocolDto.fromJson(json.decode(responseBody));
      }
      throw ApiException('Error al obtener el siguiente paso', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error al obtener el siguiente paso', 500, e.toString());
    }
  }

  Future<IntervencioDetailDto> canviarProtocol(int intervencioId, int nouProtocolId) async {
    final endpoint = '/intervencions/$intervencioId/canviar-protocol/$nouProtocolId';
    
    try {
      final res = await http.put(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        return IntervencioDetailDto.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al cambiar el protocolo', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error al cambiar el protocolo', 500, e.toString());
    }
  }

  Future<List<CausaIntervencioDto>> fetchCausesIntervencio(int intervencioId) async {
    final endpoint = '/causes-intervencio/intervencio/$intervencioId';
    
    try {
      final res = await http.get(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
        return data.map((e) => CausaIntervencioDto.fromJson(e as Map<String, dynamic>)).toList();
      }
      throw ApiException('Error al obtener las causas de intervención', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error al obtener las causas de intervención', 500, e.toString());
    }
  }

  Future<CausaIntervencioDto> descartarCausa(int intervencioId, String nomCausa) async {
    final endpoint = '/causes-intervencio/intervencio/$intervencioId/causa/${Uri.encodeComponent(nomCausa)}/descartar';
    
    try {
      final res = await http.put(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        return CausaIntervencioDto.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al descartar la causa', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error al descartar la causa', 500, e.toString());
    }
  }

  Future<CausaIntervencioDto> recuperarCausa(int intervencioId, String nomCausa) async {
    final endpoint = '/causes-intervencio/intervencio/$intervencioId/causa/${Uri.encodeComponent(nomCausa)}/recuperar';
    
    try {
      final res = await http.put(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        return CausaIntervencioDto.fromJson(json.decode(res.body));
      }
      throw ApiException('Error al recuperar la causa', res.statusCode, res.body);
    } catch (e) {
      throw ApiException('Error al recuperar la causa', 500, e.toString());
    }
  }

  Future<Map<String, dynamic>> registerUsuari(Map<String, dynamic> body) async {
    final endpoint = '/usuaris';
    
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (res.statusCode == 201) {
        return json.decode(res.body);
      }

      if (res.statusCode == 400) {
        throw ApiException('Error en los datos proporcionados', res.statusCode, res.body);
      }
      
      throw ApiException('Error al registrar el usuario', res.statusCode, res.body);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petición de registro de usuario', 500, e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> fetchUsuarisEquipMedic() async {
    final endpoint = '/usuaris/equip-medic';
    
    try {
      final res = await http.get(Uri.parse('$_baseUrl$endpoint'));

      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
        return data.cast<Map<String, dynamic>>();
      }
      
      throw ApiException('Error al obtener usuarios del equipo médico', res.statusCode, res.body);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petición de usuarios del equipo médico', 500, e.toString());
    }
  }

  Future<void> actualitzarDadesAdicionals(int id, Map<String, dynamic> body) async {
    final endpoint = '/intervencions/$id/dades-adicionals';
    
    try {
      final res = await http.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (res.statusCode == 200) {
        return;
      }
      
      throw ApiException('Error actualitzant les dades addicionals', res.statusCode, res.body);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petició d\'actualització de dades addicionals', 500, e.toString());
    }
  }

  Future<Map<String, dynamic>> loginUsuari(Map<String, dynamic> body) async {
    final endpoint = '/usuaris/login';
    
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (res.statusCode == 200) {
        return json.decode(res.body);
      }
      
      if (res.statusCode == 401) {
        throw ApiException('Credencials incorrectes', res.statusCode, res.body);
      }
      
      throw ApiException('Error al iniciar sesión', res.statusCode, res.body);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petición de login', 500, e.toString());
    }
  }

  Future<List<PasProtocolDto>> fetchProtocolSteps(int protocolId) async {
    final endpoint = '/pasos-protocol/protocol/$protocolId';
    
    try {
      final res = await http.get(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
        return data.map((e) => PasProtocolDto.fromJson(e as Map<String, dynamic>)).toList();
      }
      throw ApiException('Error al cargar los pasos del protocolo', res.statusCode, res.body);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petición de pasos del protocolo', 500, e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> fetchParticipantsDetall(int intervencioId) async {
    final endpoint = '/participants-intervencio/intervencio/$intervencioId/detall';
    
    try {
      final res = await http.get(Uri.parse('$_baseUrl$endpoint'));
      
      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
        return data.cast<Map<String, dynamic>>();
      }
      throw ApiException('Error al cargar los participantes de la intervención', res.statusCode, res.body);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Error en la petición de participantes de la intervención', 500, e.toString());
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final String response;

  ApiException(this.message, this.statusCode, this.response);

  @override
  String toString() => 'Error de API: $message (Código: $statusCode, Respuesta: $response)';
}
