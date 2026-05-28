import 'package:sa_formativa_petshop_sqlite/model/pet_model.dart';
import 'package:sa_formativa_petshop_sqlite/service/database_helper.dart';

class PetController {
  // Atributo para estabelecer conexão com o banco
  final _dbHelper = DatabaseHelper();

  // Métodos dos controllers

  // Salva Pet
  Future<int> salvarPet(Pet pet) async => _dbHelper.insertPet(pet);

  // Lista todos os Pets
  Future <List<Pet>> listarTodos() async => _dbHelper.getPets();
}