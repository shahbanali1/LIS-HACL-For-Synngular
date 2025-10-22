import 'package:flutter/material.dart';

class ComingSoonScreen extends StatefulWidget {
  const ComingSoonScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return ComingSoonScreenState();
  }
}

class ComingSoonScreenState extends State<ComingSoonScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: const Text("Coming Soon"),
    );
  }
}
