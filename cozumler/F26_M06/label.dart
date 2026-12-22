String statusLabel(String status) {
  return switch (status) {
    'live' => 'Güncel',
    'cached' => 'Önbellekten',
    'unavailable' => 'Erişilemiyor',
    _ => 'Bilinmiyor',
  };
}
