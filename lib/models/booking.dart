class Booking {
  int? id;
  String name;
  String specialty;
  String patient;
  String symptoms;
  String date;
  String time;

  Booking({
    this.id,
    required this.name,
    required this.specialty,
    required this.patient,
    required this.symptoms,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'patient': patient,
      'symptoms': symptoms,
      'date': date,
      'time': time,
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      name: map['name'],
      specialty: map['specialty'],
      patient: map['patient'],
      symptoms: map['symptoms'],
      date: map['date'],
      time: map['time'],
    );
  }
}
