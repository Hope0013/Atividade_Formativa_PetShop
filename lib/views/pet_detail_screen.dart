import 'package:flutter/material.dart';
import 'package:sa_formativa_petshop_sqlite/controllers/consulta_controller.dart';
import 'package:sa_formativa_petshop_sqlite/model/consulta_model.dart';
import 'package:sa_formativa_petshop_sqlite/model/pet_model.dart';

class PetDetailScreen extends StatefulWidget {
  final Pet pet;

  const PetDetailScreen({super.key, required this.pet});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  final _controller = ConsultaController();
  late Future<List<Consulta>> _consultasFuture;

  @override
  void initState() {
    super.initState();
    _carregarConsultas();
  }

  void _carregarConsultas() {
    _consultasFuture = _controller.listarConsultas(widget.pet.id!);
  }

  Future<void> _abrirNovaConsulta() async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (c) => AddConsultaScreen(petId: widget.pet.id!),
      ),
    );
    if (salvou == true) {
      setState(() => _carregarConsultas());
    }
  }

  @override
  Widget build(BuildContext context) {
    final pet = widget.pet;
    return Scaffold(
      appBar: AppBar(title: Text(pet.nome)),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Raça: ${pet.raca}"),
                  Text("Dono: ${pet.nomeDono}"),
                  Text("Telefone: ${pet.telefone}"),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Histórico de Consultas",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Consulta>>(
              future: _consultasFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final consultas = snapshot.data!;
                if (consultas.isEmpty) {
                  return const Center(child: Text("Nenhuma consulta registrada."));
                }
                return ListView.builder(
                  itemCount: consultas.length,
                  itemBuilder: (context, i) {
                    final c = consultas[i];
                    return ListTile(
                      leading: const Icon(Icons.medical_services_outlined),
                      title: Text(c.tipoServico),
                      subtitle: Text("${c.dataHora}\n${c.observacoes}"),
                      isThreeLine: true,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirNovaConsulta,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddConsultaScreen extends StatefulWidget {
  final int petId;

  const AddConsultaScreen({super.key, required this.petId});

  @override
  State<AddConsultaScreen> createState() => _AddConsultaScreenState();
}

class _AddConsultaScreenState extends State<AddConsultaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = ConsultaController();

  final _tipoServicoCtrl = TextEditingController();
  final _observacoesCtrl = TextEditingController();
  DateTime _dataHora = DateTime.now();

  bool _salvando = false;

  @override
  void dispose() {
    _tipoServicoCtrl.dispose();
    _observacoesCtrl.dispose();
    super.dispose();
  }

  Future<void> _selecionarDataHora() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _dataHora,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (data == null || !mounted) return;

    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dataHora),
    );
    if (hora == null) return;

    setState(() {
      _dataHora = DateTime(
          data.year, data.month, data.day, hora.hour, hora.minute);
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final consulta = Consulta(
      petId: widget.petId,
      tipoServico: _tipoServicoCtrl.text.trim(),
      dataHora: _dataHora.toIso8601String(), // Conforme R-001 da DRS
      observacoes: _observacoesCtrl.text.trim(),
    );

    try {
      await _controller.salvarConsulta(consulta);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao salvar consulta: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nova Consulta")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _tipoServicoCtrl,
                decoration: const InputDecoration(labelText: "Tipo de Serviço"),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? "Informe o tipo de serviço"
                    : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Data e Hora"),
                subtitle: Text(_dataHora.toString()),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _selecionarDataHora,
              ),
              TextFormField(
                controller: _observacoesCtrl,
                decoration: const InputDecoration(labelText: "Observações"),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _salvando ? null : _salvar,
                child: _salvando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Salvar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}