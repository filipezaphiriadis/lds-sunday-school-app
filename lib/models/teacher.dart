class Teacher {
  final String uid;
  final String nomeCompleto;
  final String email;
  final String telefone;
  final String ala;
  final String estaca;
  final String chamada;
  final String fotoUrl;
  final bool aprovado;
  final bool isAdmin;
  final String? createdAt;

  Teacher({
    required this.uid,
    required this.nomeCompleto,
    required this.email,
    required this.telefone,
    required this.ala,
    required this.estaca,
    required this.chamada,
    required this.fotoUrl,
    required this.aprovado,
    required this.isAdmin,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'nomeCompleto': nomeCompleto,
    'email': email,
    'telefone': telefone,
    'ala': ala,
    'estaca': estaca,
    'chamada': chamada,
    'fotoUrl': fotoUrl,
    'aprovado': aprovado,
    'isAdmin': isAdmin,
    'createdAt': createdAt,
  };

  factory Teacher.fromMap(Map<String, dynamic> map) => Teacher(
    uid: map['uid'] ?? '',
    nomeCompleto: map['nomeCompleto'] ?? '',
    email: map['email'] ?? '',
    telefone: map['telefone'] ?? '',
    ala: map['ala'] ?? '',
    estaca: map['estaca'] ?? '',
    chamada: map['chamada'] ?? '',
    fotoUrl: map['fotoUrl'] ?? '',
    aprovado: (map['aprovado'] ?? false) as bool,
    isAdmin: (map['isAdmin'] ?? false) as bool,
    createdAt: map['createdAt']?.toString(),
  );
}
