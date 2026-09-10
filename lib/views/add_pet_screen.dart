import 'package:flutter/material.dart';
import 'package:sa_formativa_petshop_sqlite/controllers/pet_controller.dart';
import 'package:sa_formativa_petshop_sqlite/model/pet_model.dart';

class AddPetScreen extends StatefulWidget {
  const AddPetScreen({super.key});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = PetController();

  final _nomeCtrl = TextEditingController();
  final _racaCtrl = TextEditingController();
  final _nomeDonoCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();

  bool _salvando = false;

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _racaCtrl.dispose();
    _nomeDonoCtrl.dispose();
    _telefoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final pet = Pet(
      nome: _nomeCtrl.text.trim(),
      raca: _racaCtrl.text.trim(),
      nomeDono: _nomeDonoCtrl.text.trim(),
      telefone: _telefoneCtrl.text.trim(),
    );

    try {
      await _controller.salvarPet(pet);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao salvar pet: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Novo Pet")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomeCtrl,
                decoration: const InputDecoration(labelText: "Nome do Pet"),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Informe o nome" : null,
              ),
              TextFormField(
                controller: _racaCtrl,
                decoration: const InputDecoration(labelText: "Raça"),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Informe a raça" : null,
              ),
              TextFormField(
                controller: _nomeDonoCtrl,
                decoration: const InputDecoration(labelText: "Nome do Dono"),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? "Informe o nome do dono"
                    : null,
              ),
              TextFormField(
                controller: _telefoneCtrl,
                decoration: const InputDecoration(labelText: "Telefone"),
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? "Informe o telefone"
                    : null,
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