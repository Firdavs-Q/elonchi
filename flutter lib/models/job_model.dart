class Job {
  final int id;
  final String status;
  final String ishTuri;
  final int oylikMin;
  final int oylikMax;
  final String valyuta;
  final String manzil;
  final String telefon;
  final String description;

  Job({
    required this.id,
    required this.status,
    required this.ishTuri,
    required this.oylikMin,
    required this.oylikMax,
    required this.valyuta,
    required this.manzil,
    required this.telefon,
    required this.description,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      status: json['status'],
      ishTuri: json['ish_turi'],
      oylikMin: json['oylik_min'],
      oylikMax: json['oylik_max'],
      valyuta: json['valyuta'],
      manzil: json['manzil'],
      telefon: json['telefon'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'ish_turi': ishTuri,
      'oylik_min': oylikMin,
      'oylik_max': oylikMax,
      'valyuta': valyuta,
      'manzil': manzil,
      'telefon': telefon,
      'description': description,
    };
  }
}