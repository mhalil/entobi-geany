# Geany için Entobi Dil Desteği

Geany için Entobi `.ent` dosya türü desteği sağlayan kurulum paketi.

Paket iki katmanlıdır:

1. **Temel dil desteği:** Geany'nin Scintilla C lexer'ı ile sözdizimi renklendirme, kelime tamamlama ve kod şablonları (snippets).
2. **LSP desteği:** Entobi derleyicisinin `entobi sunucu` dil sunucusunu Geany LSP Client eklentisine bağlayarak bağlama duyarlı kodlama özellikleri.

## Temel özellikler

- `.ent` uzantısının Entobi dosya türü olarak tanınması.
- Entobi anahtar kelimeleri, yerleşik tipler ve fonksiyonlar için sözdizimi renklendirme ve kelime tamamlama listeleri.
- `//` ve `/* ... */` yorumları, çift tırnaklı metinler, sayılar ve işleçler için C lexer desteği.
- Geany snippet şablonları.
- Build menüsünde Entobi denetleme ve çalıştırma komutları.
- LSP Client üzerinden otomatik tamamlama, hover, imza yardımı, tanılama ve kod eylemleri gibi gelişmiş özellikler.

![01](img/01.png)

## Gereksinimler

- Geany.
- Entobi derleyicisi: `entobi` komutu sistem PATH değişkeninde bulunmalıdır.
- LSP özellikleri için Geany LSP Client eklentisi.
- Linux'ta LSP eklentisi için Geany 2.1 veya üzeri önerilir.

LSP eklentisi bulunmasa bile temel dosya türü desteği kullanılabilir.

## Kurulum – Linux

CachyOS, Arch Linux ve uyumlu dağıtımlar için:

1. ZIP arşivini açın.
2. Terminalde açılan `entobi-geany` klasörüne girin.
3. Kurulum betiğini çalıştırın:

```bash
./install.sh
```

4. Geany'yi tamamen kapatıp yeniden açın.
5. Bir `.ent` dosyası açın. Dosya türü otomatik seçilmezse:

**Belge → Dosya Türünü Ayarla → Programming → Entobi**

### Linux LSP eklentisi

CachyOS / Arch Linux üzerinde LSP eklentisini kurmak için:

```bash
sudo pacman -S geany-plugins
```

Ardından Geany'de:

**Tools → Plugin Manager → LSP Client**

Eklentisini etkinleştirin.

Kurulum betiği LSP yapılandırmasını otomatik oluşturur veya günceller. Entobi'nin tam çalıştırılabilir dosya yolunu yapılandırmaya ekler.

## Kurulum – Windows

1. ZIP arşivini açın.
2. Entobi derleyicisinin kurulu ve PATH değişkenine eklenmiş olduğundan emin olun.
3. `entobi-geany` klasörünü açın.
4. Bu klasörde PowerShell terminali açın.
5. Kurulum betiğini çalıştırın:

```powershell
.\install.ps1
```

6. Geany'yi tamamen kapatıp yeniden açın.

Kurulum betiği Geany yapılandırma klasörünü bulur, dosya türü tanımını kopyalar, `.ent` uzantısını ve snippet ayarlarını günceller ve Entobi LSP yapılandırmasını oluşturur.

**Not:** Windows üzerinde gerçek Geany ve LSP kurulumu ayrıca doğrulanmalıdır. LSP özellikleri için Geany LSP Client eklentisinin kurulu ve etkin olması gerekir.

## Kurulumun yaptığı işlemler

Kurulum betikleri aşağıdaki işlemleri gerçekleştirir:

- Entobi dosya türü tanımını Geany yapılandırma klasörüne kopyalar.
- `.ent` uzantısını Geany'nin dosya uzantısı listesine ekler.
- Entobi'yi Programming dosya türü grubuna ekler.
- Entobi snippet şablonlarını günceller.
- LSP yapılandırmasındaki `[Entobi]` bölümünü oluşturur veya günceller.
- Mevcut Entobi LSP bölümündeki yönetilmeyen özel ayarları korur.
- Değiştirdiği mevcut yapılandırma dosyalarının `.bak` uzantılı yedeklerini oluşturur.

Kurulum tekrar çalıştırıldığında aynı Entobi bölümlerini çoğaltmaz.

**Önemli:** Kurulum öncesinde mevcut yapılandırma dosyalarınızın yedekleri oluşturulur. Bununla birlikte, önemli kişisel ayarlarınız için ayrıca yedek almanız önerilir.

## Otomatik tamamlama ve snippets

Geany'nin standart kelime tamamlama özelliği dosyadaki sözcükler ve lexer anahtar kelimeleri üzerinden çalışır.

![02](img/02.png)

Otomatik tamamlama etkin değilse:

**Edit → Preferences → Editor → Completions**

bölümünden ilgili ayarları kontrol edin.

Kod şablonlarını Geany'nin Complete Snippet kısayoluyla çağırabilirsiniz. Kısayolu:

**Edit → Preferences → Keybindings**

bölümünden kontrol edebilirsiniz.

## LSP ile gelişmiş dil özellikleri

Entobi dil sunucusu `entobi sunucu` komutuyla başlatılır ve standart giriş/çıkış kanalları üzerinden LSP/JSON-RPC iletişimi kurar.

Geany LSP Client üzerinden sunucunun desteklediği özellikler kullanılabilir:

- Otomatik kod tamamlama

![02](img/02.png)

- Hover (imleç üzerindeki sembol hakkında bilgi)

![03](img/03.png)

- Tanılama ve hata bildirimleri

![04](img/04.png)

- Fonksiyon imzası yardımı

![05](img/05.png)

- Kod eylemleri ve hızlı düzeltmeler

![06](img/06.png)

Düzeltilmiş sonuç;

![07](img/07.png)

- Tanıma gitme
  
![08](img/08.png)

- Referans bulma

![09](img/09.png)

- Sembol yeniden adlandırma

![10](img/10.png)
  
- Belge sembolleri
- Kod biçimlendirme

*Bozuk girintili kod yapısı;*

![11](img/11.png)

*Bozuk girinti bloğu (kod formatı), **Sağ tık Menüsünden > Format Code (LSP)** seçeneğinden,* 

![12](img/12.png)

*ya da **Araçlar > LSP Client > Format Code** menü yolu ile otomatik olarak düzeltiliyor.*

![13](img/13.png)

*Girintileri Otomatik Düzeltilmiş Kod Bloğu;*

![14](img/14.png)

Bu özelliklerin kullanılabilirliği Entobi dil sunucusunun desteklediği LSP yeteneklerine bağlıdır.

### LSP bağlantısını doğrulama

1. Geany'de LSP Client eklentisinin etkin olduğunu kontrol edin.
2. Bir `.ent` dosyası açın.
3. Bir fonksiyon adının üzerinde bekleyerek hover bilgisini kontrol edin.
4. Fonksiyon çağrısında imza yardımını deneyin.
5. Bilerek hatalı bir ifade yazarak tanılama bildirimlerini kontrol edin.

LSP çalışmıyorsa önce terminalde şu komutun çalıştığını doğrulayın:

```bash
entobi sunucu
```

Derleyici bulunamıyorsa PATH ayarlarını kontrol edin.

## Derleme / çalıştırma

Geany'nin Build menüsünde:

- **Entobi: Denetle** → `entobi denetle "dosya.ent"`
- **Entobi: Çalıştır** → `entobi "dosya.ent"`

Derleyiciniz farklı bir komut yolu veya argüman düzeni gerektiriyorsa `filedefs/filetypes.Entobi.conf` içindeki `[build-menu]` satırlarını düzenleyebilirsiniz.

## Sorun giderme

**Entobi komutu bulunamadı**

Entobi derleyicisinin kurulu olduğunu ve PATH değişkenine eklendiğini kontrol edin.

**LSP özellikleri çalışmıyor**

- Geany LSP Client eklentisinin kurulu ve etkin olduğunu kontrol edin.
- `entobi sunucu` komutunu terminalde deneyin.
- Geany'yi tamamen kapatıp yeniden açın.

**`.ent` dosyaları Entobi olarak tanınmıyor**

Geany'de Belge → Dosya Türünü Ayarla → Programming → Entobi seçeneğini kontrol edin.

## Bilinen sınırlar

- Temel renklendirme, TextMate gramerinin birebir Geany karşılığı değildir; Geany'nin C lexer'ı kullanılır. İç içe yorumlar, metin interpolasyonu ve bazı özel sayı/kaçış biçimleri birebir işlenmeyebilir.
- LSP özellikleri Entobi derleyicisinin kurulu sürümündeki `entobi sunucu` komutuna ve Geany LSP Client sürümüne bağlıdır.
- LSP eklentisi bulunmuyorsa temel renklendirme, kelime tamamlama ve snippet özellikleri çalışmaya devam eder.

## Paket içeriği

```text
entobi-geany/
├── examples/
│   └── ornek.ent
├── filedefs/
│   └── filetypes.Entobi.conf
├── lsp/
│   └── entobi-lsp.conf
├── install.sh
├── install.ps1
├── filetype_extensions.conf
├── snippets.conf
└── README.md
```
