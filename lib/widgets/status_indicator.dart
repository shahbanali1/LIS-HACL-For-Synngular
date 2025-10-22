import 'package:flutter/material.dart';

class StatusIndicator extends StatefulWidget {
  final int status;

  const StatusIndicator({Key? key, required this.status}) : super(key: key);

  @override
  StatusIndicatorState createState() => StatusIndicatorState();
}

class StatusIndicatorState extends State<StatusIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      height: 24,
      width: 24,
      decoration: BoxDecoration(
        color: getStatusColor(widget.status),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  Color getStatusColor(int status) {
    switch (status) {
      case 1:
        return const Color.fromARGB(255, 123, 246, 127);
      case 0:
        return Colors.amber;
      case -1:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
