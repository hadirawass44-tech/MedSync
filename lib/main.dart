import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MedSync',
      home: Home(),
    );
  }
}

// One medication (no database, data lives in the list while the app runs)
class Medication {
  String name;
  String instruction;
  String time;
  String status; // Taken or Upcoming
  int pills;

  Medication(this.name, this.instruction, this.time, this.status, this.pills);
}

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool showRefill = true;

  List<Medication> meds = [
    Medication('Metformin 500mg', 'Take with breakfast', '8:00 AM', 'Upcoming', 5),
    Medication('Lisinopril 10mg', 'Take at bedtime', '10:00 PM', 'Taken', 20),
    Medication('Vitamin D3 1000 IU', 'Take daily', '12:00 PM', 'Taken', 30),
  ];

  // adherence score = doses taken / total doses
  int dosesTaken = 47;
  int dosesTotal = 50;

  // one card for one medication
  Widget medCard(Medication m) {
    bool taken = m.status == 'Taken';
    return Container(
      margin: const EdgeInsets.all(8.0),
      padding: const EdgeInsets.all(12.0),
      color: Colors.white,
      child: Row(children: [
        const Icon(Icons.medication, size: 40.0, color: Colors.blue),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.name, style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
            Text(m.instruction),
            Text(m.status,
                style: TextStyle(color: taken ? Colors.green : Colors.orange, fontWeight: FontWeight.bold)),
          ]),
        ),
        Text(m.time),
        // tapping the button marks the medication as taken
        IconButton(
          icon: Icon(taken ? Icons.check_circle : Icons.circle_outlined, color: taken ? Colors.green : Colors.grey),
          onPressed: () {
            if (!taken) {
              setState(() {
                m.status = 'Taken';
                m.pills = m.pills - 1;
                dosesTaken = dosesTaken + 1;
                dosesTotal = dosesTotal + 1;
              });
            }
          },
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    int score = dosesTaken * 100 ~/ dosesTotal;

    // refill card shows only if a medication has 7 pills or less
    Widget refillCard = const SizedBox(height: 10.0);
    for (Medication m in meds) {
      if (m.pills <= 7 && showRefill) {
        refillCard = Container(
          margin: const EdgeInsets.all(8.0),
          padding: const EdgeInsets.all(12.0),
          color: Colors.lightBlue.shade50,
          child: Column(children: [
            const Text('Refill Reminder', style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
            Text('Your ${m.name} is running low (${m.pills} left).'),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              ElevatedButton(
                onPressed: () => setState(() => m.pills = 30),
                child: const Text('Refill Now'),
              ),
              const SizedBox(width: 10.0),
              ElevatedButton(
                onPressed: () => setState(() => showRefill = false),
                child: const Text('Remind Me Later'),
              ),
            ]),
          ]),
        );
        break;
      }
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text('MedSync'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            margin: const EdgeInsets.all(8.0),
            padding: const EdgeInsets.all(12.0),
            color: Colors.white,
            width: double.infinity,
            child: Column(children: [
              const Text('Your Adherence Score', style: TextStyle(fontSize: 18.0)),
              Text('$score%', style: const TextStyle(fontSize: 50.0, fontWeight: FontWeight.bold, color: Colors.blue)),
              Text(score >= 90 ? 'Excellent! Keep up the great work.' : 'Good job!'),
            ]),
          ),
          const Text("Today's Medications", style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold)),
          Column(children: meds.map<Widget>((Medication m) => medCard(m)).toList()),
          refillCard,
        ]),
      ),
    );
  }
}
