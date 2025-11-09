import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'helpers/db_interface.dart';
import 'models/booking.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBInterface.instance.init(); // Works for mobile + web
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Doctor Appointment",
      routes: {
        '/': (context) => const DoctorListScreen(),
        '/bookedDoctors': (context) => const BookedDoctorsScreen(),
      },
    );
  }
}

// -------------------- Doctor List Screen --------------------
class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  final List<Map<String, String>> doctors = [
    {"name": "Dr. John Smith", "specialty": "Cardiologist", "phone": "9944291181", "image": "assets/images/doctor1.jpg"},
    {"name": "Dr. Suresh Kumar", "specialty": "Dermatologist", "phone": "8944291181", "image": "assets/images/doctor2.jpg"},
    {"name": "Dr. Anish Varma", "specialty": "Pediatrician", "phone": "9922291181", "image": "assets/images/doctor3.jpg"},
  ];

  String searchQuery = "";

  List<Map<String, String>> get uniqueDoctors {
    final seen = <String>{};
    return doctors.where((doctor) {
      final key = '${doctor["name"]}_${doctor["specialty"]}';
      if (seen.contains(key)) return false;
      seen.add(key);
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredDoctors = uniqueDoctors.where((doctor) {
      final name = doctor["name"]!.toLowerCase();
      final specialty = doctor["specialty"]!.toLowerCase();
      return name.contains(searchQuery.toLowerCase()) || specialty.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Doctors'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'View Booked Doctors',
            onPressed: () {
              Navigator.pushNamed(context, '/bookedDoctors');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by name or specialty...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredDoctors.length,
              itemBuilder: (context, index) {
                final doctor = filteredDoctors[index];
                return DoctorListItem(
                  doctorName: doctor["name"]!,
                  specialty: doctor["specialty"]!,
                  phone: doctor["phone"]!,
                  image: doctor["image"]!,
                  onBook: (name, specialty) async {
                    final booked = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SecondScreen(doctorName: name, specialty: specialty),
                      ),
                    );
                    if (booked == true) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Appointment booked with $name!")),
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- Second Screen (Booking Form) --------------------
class SecondScreen extends StatefulWidget {
  final String doctorName;
  final String specialty;

  const SecondScreen({super.key, required this.doctorName, required this.specialty});

  @override
  State<SecondScreen> createState() => _SecondScreenState();
}

class _SecondScreenState extends State<SecondScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController patientController = TextEditingController();
  final TextEditingController symptomsController = TextEditingController();

  DateTime? pickedDate;
  TimeOfDay? pickedTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Book with ${widget.doctorName}"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text("${widget.doctorName}\n${widget.specialty}",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const SizedBox(height: 20),
              TextFormField(
                controller: patientController,
                decoration: const InputDecoration(labelText: "Patient Name", border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? "Please enter patient name" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: symptomsController,
                decoration: const InputDecoration(labelText: "Symptoms", border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? "Please enter symptoms" : null,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(pickedDate == null ? "No Date Chosen" : "${pickedDate!.day}-${pickedDate!.month}-${pickedDate!.year}"),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) setState(() => pickedDate = date);
                    },
                    child: const Text("Select Date"),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(pickedTime == null
                      ? "No Time Chosen"
                      : "${pickedTime!.hour}:${pickedTime!.minute.toString().padLeft(2, '0')}"),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) setState(() => pickedTime = time);
                    },
                    child: const Text("Select Time"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() && pickedDate != null && pickedTime != null) {
                    Booking booking = Booking(
                      name: widget.doctorName,
                      specialty: widget.specialty,
                      patient: patientController.text,
                      symptoms: symptomsController.text,
                      date: "${pickedDate!.day}-${pickedDate!.month}-${pickedDate!.year}",
                      time: "${pickedTime!.hour}:${pickedTime!.minute.toString().padLeft(2, '0')}",
                    );

                    await DBInterface.instance.insertBooking(booking);

                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text("Booking saved successfully!")));

                    Navigator.pop(context, true);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                child: const Text("Confirm Booking"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------- Booked Doctors Screen --------------------
class BookedDoctorsScreen extends StatefulWidget {
  const BookedDoctorsScreen({super.key});

  @override
  State<BookedDoctorsScreen> createState() => _BookedDoctorsScreenState();
}

class _BookedDoctorsScreenState extends State<BookedDoctorsScreen> {
  List<Booking> bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final data = await DBInterface.instance.getAllBookings();
    setState(() => bookings = data);
  }

  Future<void> _deleteBooking(int index) async {
    await DBInterface.instance.deleteBooking(index);
    _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booked Doctors"),
        backgroundColor: Colors.deepPurple,
      ),
      body: bookings.isEmpty
          ? const Center(child: Text("No appointments booked yet."))
          : ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.person, color: Colors.deepPurple),
                    title: Text("${booking.name} (${booking.specialty})"),
                    subtitle: Text(
                        "Patient: ${booking.patient}\nDate: ${booking.date}  Time: ${booking.time}\nSymptoms: ${booking.symptoms}"),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteBooking(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// -------------------- Doctor List Item --------------------
class DoctorListItem extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final String phone;
  final String image;
  final Function(String, String) onBook;

  const DoctorListItem({
    super.key,
    required this.doctorName,
    required this.specialty,
    required this.phone,
    required this.image,
    required this.onBook,
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri url = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: Image.asset(image, width: 60, height: 60, fit: BoxFit.cover),
        ),
        title: Text(doctorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text("$specialty\n$phone"),
        isThreeLine: true,
        trailing: Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
              onPressed: () => onBook(doctorName, specialty),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              child: const Text("Book"),
            ),
            IconButton(icon: const Icon(Icons.call, color: Colors.green), onPressed: () => _makePhoneCall(phone)),
          ],
        ),
      ),
    );
  }
}
