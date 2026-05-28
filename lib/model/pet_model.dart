class Pet{
  // Atributos
  int? id; // Pode ser nulo inicialmente porque quem vai atribuir o id é o banco de dados
  String nome;
  String raca;
  String nomeDono;
  String telefone;

  Pet({
    this.id,
    required this.nome,
    required this.raca,
    required this.nomeDono,
    required this.telefone
  });

  // Mapeamento de Dados
  // toMap
  Map<String, dynamic> toMap() => {
    "id": id,
    "nome": nome,
    "raca": raca,
    "nomeDono": nomeDono,
    "telefone": telefone
  };

  //fromMap
  factory Pet.fromMap(Map<String, dynamic> map)=>Pet(
    id: map["id"],
    nome: map["nome"],
    raca: map["raca"],
    nomeDono: map["nomeDono"],
    telefone: map["telefone"]
  );

}