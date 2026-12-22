class Principal {
  final String id;
  final bool admin;
  const Principal(this.id, {this.admin = false});
}

class Family {
  final Principal principal;
  final int expires;
  bool revoked = false;
  Family(this.principal, this.expires);
}

class Ticket {
  final Family family;
  final int expires;
  bool used = false;
  Ticket(this.family, this.expires);
}

class Pair {
  final String access;
  final String refresh;
  const Pair(this.access, this.refresh);
}

class Sessions {
  final int Function() now;
  final access = <String, Ticket>{};
  final refresh = <String, Ticket>{};
  int serial = 0;
  Sessions(this.now);

  // Yalnız fixture: tahmin edilebilir değerler gerçek token değildir.
  Pair issue(Family family) {
    final id = ++serial;
    final a = 'fixture-access-$id';
    final r = 'fixture-refresh-$id';
    access[a] = Ticket(family, now() + 10);
    refresh[r] = Ticket(family, family.expires);
    return Pair(a, r);
  }

  Pair establish(Principal verified) => issue(Family(verified, now() + 100));

  Ticket? authenticate(String? token) {
    final ticket = access[token];
    if (ticket == null ||
        ticket.family.revoked ||
        now() >= ticket.expires ||
        now() >= ticket.family.expires)
      return null;
    return ticket;
  }

  Pair? rotate(String token) {
    final ticket = refresh[token];
    if (ticket == null || ticket.family.revoked) return null;
    if (ticket.used) {
      ticket.family.revoked = true;
      return null;
    }
    if (now() >= ticket.expires) return null;
    ticket.used = true;
    return issue(ticket.family);
  }

  void revoke(Ticket ticket) => ticket.family.revoked = true;

  bool mayRead(Principal principal, String owner) =>
      principal.admin; // Başlangıç güvenli biçimde sahibini de reddeder.
}
