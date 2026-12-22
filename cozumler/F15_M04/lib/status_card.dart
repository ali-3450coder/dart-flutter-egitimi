import 'package:flutter/widgets.dart';

class StatusCard extends StatelessWidget {
  final Color color;
  const StatusCard({super.key, this.color = const Color(0xff164e63)});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    height: 128,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xff67e8f9), width: 2),
      ),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Çay hazır',
              style: TextStyle(
                fontFamily: 'GoldenRoboto',
                fontSize: 24,
                fontWeight: FontWeight.w400,
                color: Color(0xffffffff),
                height: 1.2,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Son güncelleme: 12:00',
              style: TextStyle(
                fontFamily: 'GoldenRoboto',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Color(0xffffffff),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
