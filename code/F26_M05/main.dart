enum Role { reader, analyst }

typedef Access = ({String team, Role role});
typedef Event = ({String team, String title});
typedef Decision = ({String result, String? title, String audit});

Decision readEvent(Access? access, Event event, bool includeTitle) {
  if (access == null) {
    return (result: 'unauthenticated', title: null, audit: 'read denied');
  }
  if (access.team != event.team ||
      (includeTitle && access.role != Role.analyst)) {
    return (result: 'forbidden', title: null, audit: 'read denied');
  }
  return (
    result: 'allowed',
    title: includeTitle ? event.title : null,
    audit: 'read allowed',
  );
}

void main() {
  const event = (team: 'bakım', title: 'Sentetik ölçüm');
  const reader = (team: 'bakım', role: Role.reader);
  print(readEvent(reader, event, false).audit);
  print(readEvent(reader, event, true).audit);
}
