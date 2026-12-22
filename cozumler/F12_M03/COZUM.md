# Çözüm gerekçesi

Küçük uygulama updateShouldNotify içinde count ve callback değişimini karşılaştırır. Bağımsız ödev CounterBadge bileşenini iç99 kapsamının dışına, CounterPanel altına ekler. Rozet kendi context ile CounterScope.of çağırır; count parametresi taşımaz ve state kopyası oluşturmaz. En yakın atası dış CounterScope olduğundan gerçek sayacı gösterir. İç99 kapsamının altına koymak başka bir bağımlılık kararı olur. Ayrı paket yalnız tester ile doğrulanır; native/web UI çalışması iddiası yoktur.
