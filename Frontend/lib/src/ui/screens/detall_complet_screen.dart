import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/intervencio_detail.dart';
import '../../models/causa_intervencio.dart';
import '../../providers/api_providers.dart';
import '../../services/api_service.dart';
import '../../utils/edat_format.dart';

class DetallCompletScreen extends ConsumerWidget {
  const DetallCompletScreen({Key? key}) : super(key: key);

  String _formatDateTime(DateTime dateTime) {
    final hora = dateTime.hour.toString().padLeft(2, '0');
    final minuts = dateTime.minute.toString().padLeft(2, '0');
    final segons = dateTime.second.toString().padLeft(2, '0');
    return '$hora:$minuts:$segons';
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(flex: 3, child: Text(value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title, 
          style: const TextStyle(
            fontWeight: FontWeight.w600, 
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8EAEA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: content,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildEventItem(String time, String rhythm, String description, {bool esCanviProtocol = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              time,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              rhythm,
              style: TextStyle(
                fontSize: 13,
                fontWeight: esCanviProtocol ? FontWeight.w600 : FontWeight.normal,
                color: esCanviProtocol ? Colors.orange : Colors.black87,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              description,
              style: TextStyle(
                fontSize: 13,
                fontWeight: esCanviProtocol ? FontWeight.w600 : FontWeight.normal,
                color: esCanviProtocol ? Colors.orange : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildEventList(List<dynamic> tractaments, String ritmeInicial) {
    List<Widget> esdeveniments = [];
    String ritmeActual = ritmeInicial;
    
    var tractamentsOrdenats = [...tractaments];
    tractamentsOrdenats.sort((a, b) => a.horaEsdeveniment.compareTo(b.horaEsdeveniment));
    
    for (var tractament in tractamentsOrdenats) {
      bool esCanviProtocol = tractament.tipusEsdeveniment == 'CANVI_PROTOCOL';
      
      if (esCanviProtocol) {
        esdeveniments.add(_buildEventItem(
          _formatDateTime(tractament.horaEsdeveniment),
          ritmeActual,
          tractament.registre ?? 'Canvi de protocol',
          esCanviProtocol: true,
        ));
        
        String nouRitme = _extractRhythmFromChange(tractament.registre ?? '');
        if (nouRitme.isNotEmpty) {
          ritmeActual = nouRitme;
        }
      } else {
        esdeveniments.add(_buildEventItem(
          _formatDateTime(tractament.horaEsdeveniment),
          ritmeActual,
          tractament.registre ?? '${tractament.tipusEsdeveniment}: ${tractament.medicament}',
        ));
      }
    }
    
    return esdeveniments;
  }
  
  String _extractRhythmFromChange(String missatgeCanvi) {
    if (missatgeCanvi.contains('Ritme desfibril·lable')) {
      return 'Desfibril·lable';
    }
    
    if (missatgeCanvi.contains('Ritme no desfibril·lable')) {
      return 'No desfibril·lable';
    }
    
    final missatgeMinuscula = missatgeCanvi.toLowerCase();
    if (missatgeMinuscula.contains('desfibril') && !missatgeMinuscula.contains('no desfibril')) {
      return 'Desfibril·lable';
    }
    
    if (missatgeMinuscula.contains('no desfibril')) {
      return 'No desfibril·lable';
    }
    
    return '';
  }
    
  Future<List<CausaIntervencioDto>> _fetchCausesDisponibles(int intervencioId) async {
    try {
        final apiService = ApiService();
        final causes = await apiService.fetchCausesIntervencio(intervencioId);
        return causes.where((causa) => causa.estat == 'disponible').toList();
    } catch (e) {
        return [];
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idIntervencio = ModalRoute.of(context)!.settings.arguments as int;
    final detallAsync = ref.watch(intervDetailProvider(idIntervencio));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('ID PACIENT: $idIntervencio', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Image.asset(
            'img/menu_tauli.png',
            height: 28,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF5F5F5)],
          ),
        ),
        child: detallAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Error en carregar les dades',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.red),
                ),
              ],
            ),
          ),
          data: (detall) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'INFORMACIÓ COMPLETA',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                
                _buildSection(
                  "Resum de la intervenció",
                  Column(
                    children: [
                      _buildInfoRow('Hora d\'inici', _formatDateTime(detall.dataHoraInici)),
                      _buildInfoRow('Hora de finalització', detall.dataHoraFi != null ? _formatDateTime(detall.dataHoraFi!) : 'En curs'),
                      _buildInfoRow('Ritme inicial', detall.ritmeInicial),
                      _buildInfoRow('Ritme final', detall.ritmeFinal?.isNotEmpty == true ? detall.ritmeFinal! : detall.ritmeInicial),
                    ],
                  ),
                ),

                _buildSection(
                  "Recompte de tractaments administrats",
                  Column(
                    children: [
                      _buildInfoRow('Adrenalina administrada', '${detall.totalAdrenalina ?? 0} vegades'),
                      _buildInfoRow('Amiodarona administrada', '${detall.totalAmiodarona ?? 0} vegades'),
                      _buildInfoRow('Descàrregues administrades', '${detall.totalDescarregues ?? 0} vegades'),
                    ],
                  ),
                ),

                _buildSection(
                  "Informació del pacient",
                  Column(
                    children: [
                      _buildInfoRow('Edat', EdatFormat.formatEdat(edat: detall.edat, mesos: detall.mesos)),
                      _buildInfoRow('Pes', detall.pes != null ? '${detall.pes!.round()} kg' : '-'),
                      if (detall.temperatura != null)
                        _buildInfoRow('Temperatura', '${detall.temperatura!.round()}°C'),
                      _buildInfoRow('Box', detall.box ?? 'No especificat'),
                    ],
                  ),
                ),

                _buildSection(
                  "Causes reversibles no descartades",
                  FutureBuilder<List<CausaIntervencioDto>>(
                    future: _fetchCausesDisponibles(idIntervencio),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      if (snapshot.hasError) {
                        return Text(
                          'Error en carregar les causes: ${snapshot.error}',
                          style: const TextStyle(
                            color: Colors.red,
                            fontStyle: FontStyle.italic,
                          ),
                        );
                      }
                      
                      final causesDisponibles = snapshot.data ?? [];
                      
                      if (causesDisponibles.isEmpty) {
                        return const Text(
                          'Totes les causes han estat descartades',
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        );
                      }
                      
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: causesDisponibles.map((causa) {
                          final nomCausa = causa.nomCausa ?? '';
                          if (nomCausa.isEmpty) return const SizedBox.shrink();
                          
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.green, width: 1),
                            ),
                            child: Text(
                              nomCausa,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.green,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),

                _buildSection(
                  "Registre d'esdeveniments",
                  detall.tractaments != null && detall.tractaments!.isNotEmpty
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    'HORA',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    'RITME',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 4,
                                  child: Text(
                                    'ESDEVENIMENT',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1, color: Colors.grey),
                            const SizedBox(height: 8),
                            ..._buildEventList(detall.tractaments!, detall.ritmeInicial),
                          ],
                        )
                      : const Text(
                          'No hi ha esdeveniments registrats',
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 