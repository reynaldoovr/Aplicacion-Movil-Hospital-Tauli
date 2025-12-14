import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/intervencio_detail.dart';
import '../../models/tancar_intervencio.dart';
import '../../models/participant.dart';
import '../../providers/api_providers.dart';
import '../../services/api_service.dart';

class DetallIntervencioScreen extends ConsumerStatefulWidget {
  const DetallIntervencioScreen({Key? key}) : super(key: key);
  static const routeName = '/detall';

  @override
  ConsumerState<DetallIntervencioScreen> createState() => _DetallIntervencioScreenState();
}

class _DetallIntervencioScreenState extends ConsumerState<DetallIntervencioScreen> {
  final _nomController = TextEditingController();
  final _cognomsController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  List<Map<String, dynamic>> _usuarisDisponibles = [];
  List<Map<String, dynamic>> _equipSeleccionat = [];
  bool _carregant = false;
  bool _usuarisCarregats = false;

  @override
  void dispose() {
    _nomController.dispose();
    _cognomsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _carregarUsuaris();
  }

  Future<void> _carregarUsuaris() async {
    try {
      final apiService = ApiService();
      final usuaris = await apiService.fetchUsuarisEquipMedic();
      if (mounted) {
        setState(() {
          _usuarisDisponibles = usuaris;
          _usuarisCarregats = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error carregant usuaris: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _usuarisCarregats = true;
        });
      }
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final hora = dateTime.hour.toString().padLeft(2, '0');
    final minuts = dateTime.minute.toString().padLeft(2, '0');
    final segons = dateTime.second.toString().padLeft(2, '0');
    return '$hora:$minuts:$segons';
  }

  Widget _buildSectionContainer({required Widget fill}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8EAEA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: fill,
    );
  }

  Widget _buildInfoRow(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              etiqueta,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              valor,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipMedicField() {
    return GestureDetector(
      onTap: _mostrarSelectorEquip,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('EQUIP MÈDIC', style: TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                const Icon(Icons.add_circle_outline),
              ],
            ),
            const SizedBox(height: 8),
            if (_equipSeleccionat.isEmpty)
              const Text(
                'Toca per seleccionar l\'equip mèdic',
                style: TextStyle(color: Colors.grey),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _equipSeleccionat.map((usuari) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${usuari['nom']} ${usuari['cognoms']} (${usuari['rol']})'),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _eliminarUsuariEquip(usuari),
                          child: const Icon(Icons.close, size: 16),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  void _mostrarSelectorEquip() {
    if (!_usuarisCarregats) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Carregant usuaris...')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        maxChildSize: 0.8,
        initialChildSize: 0.6,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: const Text(
                'Selecciona l\'equip mèdic',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _usuarisDisponibles.length,
                itemBuilder: (context, index) {
                  final usuari = _usuarisDisponibles[index];
                  final estaSeleccionat = _equipSeleccionat.any(
                    (selected) => selected['usuariId'] == usuari['usuariId'],
                  );
                  
                  return ListTile(
                    title: Text('${usuari['nom']} ${usuari['cognoms']}'),
                    subtitle: Text(usuari['rol']),
                    trailing: estaSeleccionat 
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.add_circle_outline),
                    onTap: () => _toggleUsuariEquip(usuari),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Tancar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleUsuariEquip(Map<String, dynamic> usuari) {
    setState(() {
      final estaSeleccionat = _equipSeleccionat.any(
        (selected) => selected['usuariId'] == usuari['usuariId'],
      );
      
      if (estaSeleccionat) {
        _equipSeleccionat.removeWhere(
          (selected) => selected['usuariId'] == usuari['usuariId'],
        );
      } else {
        _equipSeleccionat.add(usuari);
      }
    });
  }

  void _eliminarUsuariEquip(Map<String, dynamic> usuari) {
    setState(() {
      _equipSeleccionat.removeWhere(
        (selected) => selected['usuariId'] == usuari['usuariId'],
      );
    });
  }

  Future<void> _finalitzarIntervencio(IntervencioDetailDto detall) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _carregant = true;
    });

    try {
      
      final participantsEquip = _equipSeleccionat.map((usuari) => ParticipantDto(
        usuariId: usuari['usuariId'] as int,
        rolDurantIntervencio: usuari['rol'] as String,
      )).toList();

      final dadesPerTancar = TancarIntervencioDto(
        participants: participantsEquip,
        observacions: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        nomPacient: _nomController.text.trim().isEmpty ? null : _nomController.text.trim(),
        cognomsPacient: _cognomsController.text.trim().isEmpty ? null : _cognomsController.text.trim(),
      );

      final apiService = ApiService();
      await apiService.actualitzarDadesAdicionals(detall.intervencioId, dadesPerTancar.toJson());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Intervenció finalitzada correctament'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        String missatgeError = 'Error actualitzant les dades: $e';
        
        if (e.toString().contains('409') || e.toString().contains('Conflict')) {
          missatgeError = 'Aquesta intervenció ja ha estat finalitzada anteriorment.';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(missatgeError),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _carregant = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final idIntervencio = ModalRoute.of(context)!.settings.arguments as int;
    final detallAsync = ref.watch(intervDetailProvider(idIntervencio));

    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text('ID PACIENT: $idIntervencio', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Container(
            color: const Color(0xFFFFF7FA),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FINALITZACIÓ DE LA INTERVENCIÓ',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),

                      const Text("Dades del pacient", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _buildSectionContainer(
                        fill: Column(
                          children: [
                            TextFormField(
                              controller: _nomController,
                              decoration: const InputDecoration(
                                labelText: 'Nom del pacient',
                                border: OutlineInputBorder(),
                                helperText: 'Introdueix el nom del pacient',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'El nom del pacient és obligatori';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _cognomsController,
                              decoration: const InputDecoration(
                                labelText: 'Cognoms del pacient',
                                border: OutlineInputBorder(),
                                helperText: 'Introdueix els cognoms del pacient',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Els cognoms del pacient són obligatoris';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      const Text("Equip mèdic", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _buildSectionContainer(
                        fill: _buildEquipMedicField(),
                      ),
                      const SizedBox(height: 24),

                      const Text("Notes finals", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _buildSectionContainer(
                        fill: TextFormField(
                          controller: _notesController,
                          decoration: const InputDecoration(
                            labelText: 'Notes de l\'intervenció',
                            border: OutlineInputBorder(),
                            helperText: 'Màxim 300 caràcters',
                          ),
                          maxLines: 4,
                          maxLength: 300,
                          textInputAction: TextInputAction.done,
                        ),
                      ),
                      const SizedBox(height: 24),

                      const Text("Resum de l'intervenció", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 8),
                      _buildSectionContainer(
                        fill: Column(
                          children: [
                            _buildInfoRow('Hora d\'inici', _formatDateTime(detall.dataHoraInici)),
                            _buildInfoRow('Hora de finalització', detall.dataHoraFi != null ? _formatDateTime(detall.dataHoraFi!) : 'En curs'),
                            _buildInfoRow('Ritme inicial', detall.ritmeInicial),
                            if (detall.ritmeFinal?.isNotEmpty ?? false)
                              _buildInfoRow('Ritme final', detall.ritmeFinal ?? ''),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2A5BFF),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/detallComplet',
                                    arguments: detall.intervencioId,
                                  );
                                },
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('INFORMACIÓ COMPLETA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    SizedBox(width: 8),
                                    Icon(Icons.info_outline, color: Colors.white),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _carregant ? null : () => _finalitzarIntervencio(detall),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF28A745),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          child: _carregant
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('FINALITZANT...', style: TextStyle(color: Colors.white)),
                                ],
                              )
                            : const Text('CONTINUACIÓ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
} 