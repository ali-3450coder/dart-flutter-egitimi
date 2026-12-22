import 'main.dart';

typedef Request = ({Access? access, Event event, bool includeTitle});

List<String> auditTrail(List<Request> requests) {
  return requests
      .map(
        (request) =>
            readEvent(request.access, request.event, request.includeTitle),
      )
      .map((decision) => decision.audit)
      .toList(growable: false);
}

void main() {
  const secretEvent = (team: 'bakım', title: 'Gizli arıza kök nedeni');
  final requests = <Request>[
    (access: null, event: secretEvent, includeTitle: true),
    (
      access: (team: 'bakım', role: Role.analyst),
      event: secretEvent,
      includeTitle: true,
    ),
    (
      access: (team: 'diğer', role: Role.analyst),
      event: secretEvent,
      includeTitle: true,
    ),
  ];

  final trail = auditTrail(requests);
  print('Denetim kaydı: $trail');
  print(
    'Kayıtta başlık geçiyor mu: ${trail.any((entry) => entry.contains(secretEvent.title))}',
  );
}
