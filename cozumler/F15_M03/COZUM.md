# F15_M03 küçük uygulama çözümü

applyFilter içinde input.text.trim() sonucu requested yereline alınır; 300 ms sonrasında query=requested uygulanır. Böylece işlem anındaki sorgu kullanılır; beklerken değişen metin yanlışlıkla aynı isteğe bağlanmaz. mounted kapısı unmount sonrası setState'i engeller. Test query key ile alanı, row key+descendant ile o satırın Checkbox'ını seçer; `.first` ile rastgele checkbox seçmez. Bağımsız ödev çözümü verilmez.
