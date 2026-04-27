import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عن المتجر')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.indigo,
              child: Icon(Icons.store, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text(
              'Nativ Store',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'متجر متخصص في أرقى وأحدث صيحات الموضة. نسعى دائماً لتقديم أفضل جودة بأفضل سعر.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.location_on, color: Colors.indigo),
              title: Text('القاهرة، مصر'),
            ),
            const ListTile(
              leading: Icon(Icons.phone, color: Colors.indigo),
              title: Text('+20 100 000 0000'),
            ),
          ],
        ),
      ),
    );
  }
}
