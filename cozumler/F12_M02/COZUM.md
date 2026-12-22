# Çözüm gerekçesi

Küçük uygulama increment sonuna notifyListeners ekler. Bağımsız ödev decrement sıfırda erken döner; gerçek azaltma sonrası bir kez bildirir. UI düğmesi sıfırda null callback ile devre dışıdır; model koruması UI dışındaki çağrıları da kapsar. Gereksiz sıfır→sıfır bildirimi yoktur. Notifier sahipliği kök State içinde kalır. Çözüm ayrı tester paketidir; bu paketin gerçek cihaz UI kanıtı yoktur.
