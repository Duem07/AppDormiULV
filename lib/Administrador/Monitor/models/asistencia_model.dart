class Asistencia {
  final String matricula;
  final String nombreCompleto; 

  Asistencia({
    required this.matricula,
    required this.nombreCompleto,
  });

  factory Asistencia.fromJson(Map<String, dynamic> json) {
    return Asistencia(
      matricula: json['MatriculaEstudiante'] ?? '',
      nombreCompleto: json['NombreCompleto'] ?? 'Nombre no disponible', 
    );
  }
}