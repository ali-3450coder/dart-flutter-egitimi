# Flutter form doğrulama

İlk öğretim: [[F11_M03]]. · İlgili: [[OpenAPI_Sozlesmesi_ve_Girdi_Dogrulama]] (istemci doğrulamasının sunucu tarafı sözleşme doğrulamasıyla tamamlanması, not metninde açıkça belirtilir)

Form alt FormField'ları birlikte validate eder. TextFormField validator
sonucunu hata görünümüne taşır. Validator null dönerse geçerli, String dönerse hatalıdır; boş String
geçerli değildir. Validator saf olmalı; focus/setState/ağ/controller yazısı yapmamalı.
GlobalKey<FormState> State alanında bir kez yaratılır; currentState ağaç dışında null olabilir.
İlk denemeden önce disabled, sonra onUserInteraction seçimi bu örneğin hata sunum kararıdır.
Alan label'ı, hata metni, ilk hatalı alana focus ve semantik özet birbirini tamamlar; gerçek ekran
okuyucu davranışı ayrıca denenir. İstemci kontrolü sunucu doğrulaması/yetkilendirme yerine geçmez.
