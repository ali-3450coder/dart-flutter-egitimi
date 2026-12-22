# Küçük görünüm görevinin çözümü

Bu çözüm yalnız bölüm 7 ve bölüm 8'in küçük bağımsız görünüm görevidir. Bütünleşik faz kabulünün çözümü değildir.

`revision` çağrı başında artar; `mine` await öncesindeki kimliği saklar. Dönüşte yalnız güncel kimlik yazabilir. İki Future da beklenir; eski iş sessizce terk edilmez. Sonuç B'dir. Alternatif: işlerin hepsinin sonucu saklanacaksa seri çalıştır; kullanıcı aramalarında eski işi sıraya sokmak güncel yanıtı geciktirebilir. Token eski işlemi iptal etmez ve dış yan etkisini geri almaz. E01 satır çözümü aynı mekanizmayı açıklar.
