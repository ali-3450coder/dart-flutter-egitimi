# Flutter Windows penceresi ve platform kanalı

İlk anlatım [[F19_M04]]. · İlgili: [[Platform_Kanali_ve_FFI]] (Windows runner'daki MethodChannel kullanımının genel platform kanalı sözleşmesiyle aynı kökten gelmesi)

- **Runner**, Flutter motorunu Windows penceresine yerleştiren yerel uygulamadır.
- **MethodChannel**, Dart ile platform tarafı arasında adlandırılmış istek ve yanıt yolu kurar.
- **Pencere sahipliği**, dosya iletişim kutusunun hangi ana pencereye bağlı olduğunu belirtir.
- **Odak**, klavye olaylarını alacak widget ağacını belirler. Aynı eylemi düğme ve kısayola bağlamak davranışın tek yerde kalmasını sağlar.
