import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/intervencio_create.dart';
import '../../providers/api_providers.dart';
import 'intervention_screen.dart';

class CrearIntervencioScreen extends ConsumerStatefulWidget {
  const CrearIntervencioScreen({Key? key}) : super(key: key);
  static const routeName = '/crear';

  @override
  CrearIntervencioScreenState createState() => CrearIntervencioScreenState();
}

class CrearIntervencioScreenState extends ConsumerState<CrearIntervencioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _edat = TextEditingController();
  final _mesos = TextEditingController();
  final _pes = TextEditingController();
  final _temperatura = TextEditingController();
  final _box = TextEditingController();

  bool _desfibrilable = false;
  bool _carregant = false;
  bool _mostrarCampMesos = false;

  @override
  void dispose() {
    _edat.dispose();
    _mesos.dispose();
    _pes.dispose();
    _temperatura.dispose();
    _box.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _carregant = true;
    });

    try {
      final idProtocol = _desfibrilable ? 1 : 2;
      final ritmeInicial = _desfibrilable ? 'Desfibril·lable' : 'No desfibril·lable';

      final dto = IntervencioCreateDto(
        pacientId: 0, 
        protocolId: idProtocol,
        edat: _edat.text.isNotEmpty ? int.tryParse(_edat.text) : null,
        mesos: _mesos.text.isNotEmpty ? int.tryParse(_mesos.text) : null,
        pes: _pes.text.isNotEmpty ? double.tryParse(_pes.text) : null,
        temperatura: _temperatura.text.isNotEmpty ? double.tryParse(_temperatura.text) : null,
        ritmeInicial: ritmeInicial,
        box: _box.text.isNotEmpty ? _box.text : null,
      );

      final detall = await ref.read(createIntervencioProvider(dto).future);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => InterventionScreen(intervention: detall, edat: dto.edat),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error en crear la intervenció: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Tancar',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('NOVA INTERVENCIÓ'),
        centerTitle: true,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        actions: [
          Image.asset(
            'img/menu_tauli.png',
            height: 28,
            width: 28,
          ),
          const SizedBox(width: 16), 
        ],
      ),
      body: SafeArea(
        child: Container(
          color: Colors.white,
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8EAEA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'INTRODUEIX LES DADES',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _edat,
                              decoration: const InputDecoration(
                                labelText: 'EDAT (anys)',
                                border: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                setState(() {
                                  _mostrarCampMesos = value == '0';
                                  if (value != '0') {
                                    _mesos.clear();
                                  }
                                });
                              },
                              validator: (v) {
                                if (_pes.text.isEmpty && _mesos.text.isEmpty && (v == null || v.isEmpty)) {
                                  return 'Indica l\'edat si us plau';
                                }
                                
                                if (v != null && v.isNotEmpty) {
                                  int? edat = int.tryParse(v);
                                  if (edat == null || edat < 0 || edat > 15) {
                                    return 'Edat ha de ser entre 0 i 15 anys';
                                  }
                                }
                                return null;
                              },
                            ),
                            if (_mostrarCampMesos) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _mesos,
                                decoration: const InputDecoration(
                                  labelText: 'MESOS (1-11)',
                                  border: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (_mostrarCampMesos) {
                                    if (v == null || v.isEmpty) {
                                      return 'Indica els mesos del pacient';
                                    }
                                    int? mesos = int.tryParse(v);
                                    if (mesos == null || mesos < 1 || mesos > 11) {
                                      return 'Mesos ha de ser entre 1 i 11';
                                    }
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _pes,
                              decoration: const InputDecoration(
                                labelText: 'PES (kg)',
                                border: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                
                                if (_edat.text.isEmpty && (v == null || v.isEmpty)) {
                                  return 'Indica el pes del pacient';
                                }
                                
                                if (v != null && v.isNotEmpty) {
                                  double? pes = double.tryParse(v);
                                  if (pes == null || pes <= 0) {
                                    return 'El pes ha de ser un número positiu';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _box,
                              decoration: const InputDecoration(
                                labelText: 'BOX',
                                border: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v != null && v.isNotEmpty) {
                                  int? box = int.tryParse(v);
                                  if (box == null || box <= 0) {
                                    return 'El BOX ha de ser un número positiu';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _temperatura,
                              decoration: const InputDecoration(
                                labelText: 'TEMPERATURA',
                                border: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v != null && v.isNotEmpty) {
                                  double? temperatura = double.tryParse(v);
                                  if (temperatura == null || temperatura <= 0) {
                                    return 'La temperatura ha de ser un número positiu';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 320),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _desfibrilable = false;
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: !_desfibrilable ? Colors.grey[700] : Colors.grey[400],
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(8),
                                              bottomLeft: Radius.circular(8),
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          alignment: Alignment.center,
                                          child: Text(
                                            'NO DESFIBRIL·LABLE',
                                            style: TextStyle(
                                              color: !_desfibrilable ? Colors.white : Colors.black,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _desfibrilable = true;
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: _desfibrilable ? Colors.grey[700] : Colors.grey[400],
                                            borderRadius: const BorderRadius.only(
                                              topRight: Radius.circular(8),
                                              bottomRight: Radius.circular(8),
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          alignment: Alignment.center,
                                          child: Text(
                                            'DESFIBRIL·LABLE',
                                            style: TextStyle(
                                              color: _desfibrilable ? Colors.white : Colors.black,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _carregant ? null : _onSubmit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[700],
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _carregant
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const Text(
                                      'CREAR INTERVENCIÓ',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_carregant)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
} 