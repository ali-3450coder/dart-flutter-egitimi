# Çözüm gerekçesi

pubspec.yaml greeting'i normal, audit_helper'ı geliştirme bağımlılığı seçer. words transitif gelir; vendor_dev bağımlılığın dev paketi olduğundan kök grafikte bulunmaz. Uygulama bin/main.dart ve tool/audit.dart; ödev bin/report.dart girişindedir. İkinci get'te app lock'u koru; .dart_tool cache'ini sürüm kontrolüne koyma. Path kaynakları lock ile donmaz.

Çakışma deneyinde köke words için ^2.0.0 eklemek mevcut 1.0.0 ile uyuşmaz. Hatalı ek talebi geri almak, bu senaryonun gerekçeli onarımıdır; any/override ile zorla geçirmek değildir. Başka üründe sürüm değiştirmeden önce API uyumu ve regresyon gerekir.

Ödev çözümü words adını doğrudan import ettiğinden kök pubspec dependencies listesine words aynı path ve ^1.0.0 ile eklendi. Son çözümde words artık direct main görünür; uygulama öncesi örnek grafiği code/F05_M08 içinde transitif kalır.
