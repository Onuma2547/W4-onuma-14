import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFFFFB3D9),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Color(0xFFFFF5F9),
      ),
      home: const MyHomePage(title: 'รายการขนม'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _snackNameCtrl = TextEditingController();
  final _snackTypeCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  void addSnack() async {
    String _name = _snackNameCtrl.text;
    String _type = _snackTypeCtrl.text;
    String _price = _snackPriceCtrl.text;

    print("test111 : $_name : $_type : $_price ");

    try {
      await FirebaseFirestore.instance.collection("snacks").add({
        "snackname": _name,
        "snacktype": _type,
        "snackprice": _price,
      });

      _snackNameCtrl.clear();
      _snackTypeCtrl.clear();
      _snackPriceCtrl.clear();
    } catch (e) {
      print("error : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFFFFB3D9),
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: "ชื่อขนม",
                border: OutlineInputBorder(),
              ),
              controller: _snackNameCtrl,
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: "ประเภทขนม",
                border: OutlineInputBorder(),
              ),
              controller: _snackTypeCtrl,
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: "ราคา",
                border: OutlineInputBorder(),
              ),
              controller: _snackPriceCtrl,
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => addSnack(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFFB3D9),
                  foregroundColor: Colors.white,
                ),
                child: Text("บันทึก", style: TextStyle(fontSize: 16)),
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance.collection("snacks").snapshots(),
                builder: (context, snaphot) {
                  if (snaphot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snaphot.hasError) {
                    return Center(child: Text(snaphot.error.toString()));
                  }
                  final doc = snaphot.data!.docs;

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: doc.length,
                    itemBuilder: (context, index) {
                      final snacks = doc[index];
                      final s = snacks.data();

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SnackDetailPage(snack: s),
                            ),
                          );
                        },
                        child: Card(
                          color: Colors.white,
                          elevation: 2,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                s["snackname"],
                                style: TextStyle(fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SnackDetailPage extends StatelessWidget {
  final snack;

  const SnackDetailPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("รายละเอียดขนม"),
        backgroundColor: Color(0xFFFFB3D9),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            Text("ชื่อขนม:", style: TextStyle(fontSize: 16, color: Colors.grey)),
            Text(snack['snackname'], style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Text("ประเภท:", style: TextStyle(fontSize: 16, color: Colors.grey)),
            Text(snack['snacktype'], style: TextStyle(fontSize: 20)),
            SizedBox(height: 20),
            Text("ราคา:", style: TextStyle(fontSize: 16, color: Colors.grey)),
            Text("${snack['snackprice']} บาท", style: TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}