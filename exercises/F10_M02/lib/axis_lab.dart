import 'package:flutter/material.dart';

class AxisPanel extends StatelessWidget {
  const AxisPanel({required this.axis, super.key});
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    return Flex(
      direction: axis,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        Expanded(
          child: ColoredBox(key: ValueKey('first'), color: Colors.blue),
        ),
        Expanded(
          flex: 2,
          child: ColoredBox(key: ValueKey('second'), color: Colors.green),
        ),
      ],
    );
  }
}

class NestedColumn extends StatelessWidget {
  const NestedColumn({required this.bounded, super.key});
  final bool bounded;

  @override
  Widget build(BuildContext context) {
    const inner = Column(
      children: [
        SizedBox(height: 30),
        Expanded(
          child: ColoredBox(key: ValueKey('vertical'), color: Colors.blue),
        ),
      ],
    );
    return Column(
      children: [bounded ? const SizedBox(height: 180, child: inner) : inner],
    );
  }
}
