String statusLabel(String state) {
  return switch (state) {
    'fresh' => 'Güncel',
    'stale' => 'Gecikmiş veri',
    'orphaned' => 'Etkin zincir dışında',
    _ => 'Gösterilemiyor',
  };
}
