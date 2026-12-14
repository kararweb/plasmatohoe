# PlasmaTahoe

**KDE Plasma 6 için macOS Tahoe görünümlü, tek komutla kurulan masaüstü.**

Menü çubuğu, dock, yuvarlatılmış pencereler, açık/koyu tema senkronizasyonu,
macOS tarzı bildirimler ve Flex Hub kontrol merkezi — hepsi çevrimdışı bir
kurulum paketinde. Arch / CachyOS üzerinde Plasma 6.8 ile test edilmiştir.

[English README](README.en.md)

![Koyu tema](docs/preview-dark.jpg)
![Açık tema](docs/preview-light.jpg)

---

## 1. Bu proje nedir?

Bu depo, [XMacTahoe](https://github.com/chapdel/XMacTahoe) temasını temel alan ve
gerçek bir masaüstünde günlük kullanım için eksiklerini kapatan bir **kurulum
paketi + yama setidir**. Amaç yalnızca renk şeması vermek değil; Plasma'yı
macOS'a benzeyen, tutarlı ve bakımı yapılabilir bir masaüstüne dönüştürmek:

- Tema dosyaları, ikonlar, imleçler, yazı tipleri, duvar kağıtları ve Kvantum
  teması paketin içinde — kurulum sırasında internet gerekmez.
- Kurulum sonrası `xmactahoe` komutu; varyant değiştirme, onarım, yedekleme ve
  kaldırma işlerini tek yerden yönetir.
- `doctor` ile kendi kendini denetleme; bozulan yerleri `--fix` ile onarma.

---

## 2. Özellikler

### Görünüm ve yerleşim
- macOS tarzı **üst menü çubuğu**: global menü, uygulama adı, sistem tepsisi,
  saat/tarih ve opsiyonel Bildirim Merkezi.
- Altında **dock**: otomatik gizlenme, uygulama göstergeleri, büyütme ve
  birden fazla ekran desteği.
- **Yuvarlatılmış köşeler** (KWin efekti), macOS tarzı gölgeler ve pencere
  düğmeleri (sol üstte kırmızı/sarı/yeşil).
- **Açık/koyu tema** tek komutla; Plasma, Kvantum, GTK 2/3/4, ikonlar, imleçler,
  Konsole, Kate, Dolphin ve OpenCode TUI birlikte değişir.
- `goldengate` preseti, Liquid Glass ve buzlu cam modları, vurgu rengi seçimi.

### Bildirimler
- Bildirim balonları **sağ üstte** ve yaklaşık 5 saniye görünür.
- **Bildirim Merkezi** geçmişi korur: balon kapansa da bildirim listede kalır.
- Tek tek kapatma ve **tümünü temizle** çalışır; okunmamış noktaları takip edilir.
- Bildirim Merkezi menü çubuğunda saatin yerine yerleşebilir.

### Flex Hub ve menü çubuğu araçları
- **Flex Hub** kontrol merkezi: hava durumu, medya, ses, parlaklık, sistem
  kartları ve özel kontrol düğmeleri.
- Menü çubuğunda **CPU/GPU sıcaklık göstergesi** (KSystemStats sensörleri).
- Sistem tepsisinde Flex Hub'ın yerine geçtiği **pil, Bluetooth, parlaklık, ses,
  ağ ve medya ikonları gizlenir**; yinelenen Flex Hub ikonu oluşmaz.

### Sistem ve bakım
- Her ekran için ayrı menü çubuğu + dock; ekran takılıp çıkarıldığında otomatik
  çoğaltma/temizleme.
- KWin için ekran hafızası ve dock dikkat çekme betikleri.
- `xmactahoe doctor [--fix]`: tema, panel, bildirim, efekt ve kısayol denetimi.
- `xmactahoe update` sonrası yerel yamaları geri yükleyen `xmactahoe-patches`.
- Kurulum öncesi ayarları yedekler; `xmactahoe restore` ile geri döner.
- Opsiyonel Plymouth açılış teması ve Plasma Login Manager giriş ekranı.

---

## 3. Gereksinimler

- **Arch Linux / CachyOS** (birincil hedef)
- KDE Plasma **6.8** ve KWin 6.8 (paket içindeki efekt 6.8.4 için derlenmiştir;
  başka sürümlerde `tools/build-rounded-corners.sh` ile yeniden derlenir)
- `bash`, `python3`, `kwriteconfig6`, `gdbus`, `plasma-apply-lookandfeel`
- İsteğe bağlı: `paru`/`yay` (yuvarlatılmış köşeler AUR paketi için)

Temel paketler:

```bash
sudo pacman -S --needed plasma-workspace kwin kconfig kconfigwidgets \
    kwidgetsaddons knotifications kvantum base-devel cmake ninja git \
    vulkan-headers
```

> Fedora ve diğer dağıtımlar için bazı betiklerde `dnf`/COPR yolları vardır,
> ancak proje Arch/CachyOS üzerinde geliştirilip test edilmiştir.

---

## 4. Kurulum

Depoyu indirin veya klonlayın:

```bash
git clone https://github.com/kararweb/plasmatohoe.git
cd plasmatohoe
chmod +x install.sh uninstall.sh
```

Kurun:

```bash
./install.sh                 # koyu tema (varsayılan)
./install.sh --light         # açık tema
./install.sh --root          # + Plymouth ve giriş ekranı teması (sudo kullanır)
./install.sh --mac-keys      # macOS klavye kısayollarını da uygula
./install.sh --dry-run       # sadece ne yapılacağını göster
./install.sh --no-apply      # dosyaları kur, temayı uygulama
./install.sh --no-restart    # plasmashell'i yeniden başlatma
```

Kurulum sonrası:

```bash
xmactahoe doctor             # her şey OK olmalı
```

### Seçenekler

| Seçenek | Açıklama |
|---|---|
| `--light` / `--dark` | Açık veya koyu varyantı kurar |
| `--root` | Plymouth açılış teması ve giriş ekranı temasını da kurar (sudo) |
| `--mac-keys` | macOS klavye kısayollarını uygular (Meta = Command) |
| `--dry-run` | Hiçbir şeyi değiştirmeden planı gösterir |
| `--no-apply` | Dosyaları kurar, temayı hemen uygulamaz |
| `--no-restart` | Kurulum sonunda plasmashell'i yeniden başlatmaz |
| `--update` | Mevcut kurulumun üzerine güncelleme modunda kurar |

> Kurulum **yalnızca kullanıcı dizinine** yazar (`~/.local`, `~/.config`).
> Tek istisna küresel menü için gereken iki küçük pakettir
> (`libdbusmenu-*`, `appmenu-gtk-module`); eksiklerse kurulum bunları sudo ile
> kurmayı dener. `--root` Plymouth ve giriş ekranı içindir; betiği doğrudan
> `sudo` ile çalıştırmayın.

**İkonlar ve çevrimdışı kurulum:** ikon teması 422 MB ve ~90.000 dosya olduğu
için git deposunda tutulmaz. `install.sh` ilk çalıştırmada `fetch-icons.sh` ile
ikonları [Releases](https://github.com/kararweb/plasmatohoe/releases) sayfasından
indirir. Tamamen çevrimdışı kurmak için aynı sayfadaki **full** arşivini indirip
içindeki `install.sh` dosyasını çalıştırın.

---

## 5. Kurulum sonrası komutlar

| Komut | İş |
|---|---|
| `xmactahoe light` / `dark` | Açık/koyu temaya geçer |
| `xmactahoe doctor [--fix]` | Kurulumu denetler / onarır |
| `xmactahoe accent blue` | Vurgu rengini değiştirir |
| `xmactahoe glass frosted\|liquid\|off` | Cam efektini seçer |
| `xmactahoe buttons glass\|flat\|auto` | Pencere düğmelerinin stilini seçer |
| `xmactahoe keys mac\|linux\|status` | macOS kısayollarını uygular / geri alır |
| `xmactahoe center on\|off` | Bildirim Merkezi'ni menü çubuğuna koyar |
| `xmactahoe dock autohide\|always\|status` | Dock görünürlüğü |
| `xmactahoe panels status\|clone` | Ekran başına panel durumu / çoğaltma |
| `xmactahoe auto on\|off` | Gün doğumu/gün batımına göre otomatik tema |
| `xmactahoe dnd on\|off\|schedule` | Rahatsız etmeyin |
| `xmactahoe wallpaper NAME` | Duvar kağıdını değiştirir |
| `xmactahoe refresh` | Açık Qt/Kvantum pencerelerini tazeler (geçiş sonrası menü çubuğu) |
| `xmactahoe qt-reload on\|off` | Elle geçiş yaptığınızda Qt pencerelerini otomatik tazele |
| `xmactahoe thunderbird` | Thunderbird temasını ve küresel menüyü uygular |
| `xmactahoe chrome [--classic]` | Chrome'u MacTahoe GTK modunda yeniden başlatır (pencere düğmeleri) |
| `xmactahoe globalmenu [--check\|--install]` | Firefox/Thunderbird/KiCad/VS Code küresel menüsü |
| `xmactahoe restore` | Kurulum öncesi ayarlara döner |
| `xmactahoe uninstall` | Temayı kaldırır |

Yardımcı komutlar:

```bash
xmactahoe-menubar --check    # CPU/GPU sıcaklığı ve tray düzeni kontrolü
xmactahoe-menubar            # onarır (plasmashell'i yeniden başlatır)
xmactahoe-patches --check    # yerel yamalar yerinde mi?
xmactahoe-patches            # güncelleme sonrası yamaları geri yükler
xmactahoe-panels status      # her ekranın menü çubuğu + dock'u var mı?
xmactahoe-round-corners 18   # yuvarlatma yarıçapını ayarlar
xmactahoe-globalmenu --check # Firefox/Thunderbird/KiCad/VS Code küresel menüsü tam mı?
xmactahoe-globalmenu --install  # eksik menü paketlerini kurar (sudo)
xmactahoe-refresh           # açık Qt/Kvantum pencerelerini tazele (geçiş sonrası)
```

---

## 6. Dahil edilen önemli düzeltmeler

- **Bildirim geçmişi:** Bildirim Merkezi, balon kapandıktan sonra bildirimi
  silmiyor; `expired` durumundaki kayıtlar listede kalıyor.
- **Bildirim balonları:** Bildirim appleti gizli bir panelde yaşadığı için
  balonlar ekranın sağ üstünde gerçek bir konumda açılıyor.
- **CPU/GPU sıcaklıkları:** Menü çubuğundaki sistem monitörü `cpu/all/averageTemperature`
  ve `gpu/gpu0/temperature` sensörlerini gösteriyor.
- **Yinelenen tray ikonları:** Flex Hub'ın yerine geçtiği pil/Bluetooth/parlaklık/
  ses/ağ/medya ikonları gizli; Flex Hub tray'e ikinci kez eklenmiyor.
- **Panel sıfırlama hatası:** Look-and-feel düzen dosyasındaki eksik virgül
  düzeltildi; panel şablonu hem koyu hem açık temada geçerli.
- **Taşınabilir yollar:** Betikler ve panel şablonu `/home/kullanıcı` yoluna
  sabit değil; `$HOME` kullanıyor.
- **Küresel menü (Firefox/Thunderbird):** `libdbusmenu-glib` ve
  `libdbusmenu-gtk3` menü taşımasını sağlar; `widget.gtk.global-menu.enabled`
  ve `widget.gtk.global-menu.wayland.enabled` tercihleri tüm profillere yazılır.
  Wayland'da KWin'in `org_kde_kwin_appmenu_manager` protokolü kullanılır.
- **Küresel menü (KiCad):** wxWidgets düz bir `GtkWindow` kullandığı için
  Wayland'da uygulama kimliği veremiyor. KiCad, `~/.local/bin` sarmalayıcıları
  ve kullanıcı düzeyi `.desktop` kısayollarıyla XWayland üzerinde başlatılır;
  menü böylece üst panelde görünür.
- **Küresel menü (VS Code/Electron):** Electron, Linux'ta menüyü yalnızca X11
  AppMenu kayıt yolundan (`_KDE_NET_WM_APPMENU_*`) verebiliyor; native
  Wayland'da pencere kimliği olmadığı için menü panele ulaşmıyor. Ayrıca VS Code
  1.107'den beri custom başlık çubuğunda menüyü Electron'a hiç vermiyor.
  `xmactahoe globalmenu`, `window.titleBarStyle: "native"` ve
  `window.menuStyle: "inherit"` ayarlarını yazar, `~/.config/code-flags.conf`
  içine `--ozone-platform=x11` ekler. VS Code'u yeniden başlatınca menü panelde
  görünür (VSCodium ve Cursor da desteklenir).
- **Küresel menü (Chrome, GTK3, Qt):** Chrome 159 menüsünü native Wayland'da
  `org_kde_kwin_appmenu` ile kendisi veriyor; ek ayar gerekmiyor. Denetimde
  LibreOffice, Meld, DBeaver, Xournal++, nvidia-settings, CachyOS Hello,
  KeePassXC ve Qt/KDE uygulamalarının menüleri de panelde doğrulandı. GTK4
  uygulamaları (ör. Shelly) ve Java/Swing uygulamaları bu protokolü
  desteklemediği için küresel menüye menü veremez; bu bir yapılandırma eksiği
  değil.
- **Chrome başlatıcısı:** `xmactahoe chrome`, Arch/AUR'daki
  `google-chrome-stable` adını da bulur. Önceden yalnızca `google-chrome`
  arandığı için Chrome GTK moduna geçtikten sonra yeniden başlatılamıyordu.
- **GTK3 şeffaflığı:** MacTahoe teması CSD pencerelerinin içerik kabını saydam
  bırakıyordu; KiCad gibi wxWidgets uygulamalarında menü, araç çubuğu ve durum
  çubuğu masaüstünü gösteriyordu. `~/.config/gtk-3.0/gtk.css` içindeki
  `window > *` kuralı temanın arka plan rengini verir (açık/koyu uyumlu) ve
  varyant değişiminden sonra yeniden uygulanır.
- **Thunderbird kontrastı:** Açık temada sabit beyaz metin yerine
  `--gnome-*` değişkenleri kullanılıyor; menü ve sekme yazıları okunabilir.
- **Açık/koyu uygulama temaları:** Thunderbird userChrome teması ve küresel
  menü tercihleri `xmactahoe thunderbird` / `xmactahoe globalmenu` ile
  yeniden uygulanabilir; `xmactahoe doctor --fix` eksikleri onarır.

---

## 7. Depo yapısı

| Yol | İçerik |
|---|---|
| `install.sh` / `uninstall.sh` | Kurulum ve kaldırma |
| `fetch-icons.sh` | İkon temasını Releases üzerinden indirir |
| `plasma/` | Look-and-feel, plasmoid'ler, desktop theme |
| `icons/`, `fonts/`, `wallpapers/`, `aurorae/`, `themes/`, `Kvantum/` | Görsel varlıklar |
| `color-schemes/`, `konsole/`, `applications/`, `kio/` | Uygulama temaları |
| `config/` | Tema ile ilgili varsayılan ayarlar (`gtk-3.0/gtk.css` şeffaflık düzeltmesi dahil) |
| `patches/` | Güncelleme sonrası korunacak yerel QML/panel düzeltmeleri |
| `bin/`, `extra/` | `xmactahoe` komutu ve yardımcı betikler (küresel menü dahil) |
| `extra/thunderbird/` | Thunderbird userChrome teması ve kontrast düzeltmesi |
| `kwin-effect/` | KWin 6.8.4 için derlenmiş yuvarlatılmış köşe efekti |
| `tools/` | Efekt derleme ve geliştirici araçları |
| `docs/` | Ekran görüntüleri |

---

## 8. Sorun giderme

**Geçişten sonra bir pencerenin menü çubuğu/boya rengi eski kaldı:**

GTK uygulamaları (Firefox, Thunderbird, KiCad) geçişe canlı uyar; Qt/Kvantum
pencereleri (Konsole, Dolphin, Kate) KVantum bir QStyle eklentisi olduğu için
çalışma anında yeniden okunamaz — bu bir KVantum/Qt sınırıdır (en resmi
`kvantummanager --set` bile açık pencereyi değiştiremez). Menü çubuğundaki
**↻ düğmesi** veya `xmactahoe refresh` (Alt+Shift+R) bu pencereleri yeniden
başlatır; `xmactahoe qt-reload on` ileriye dönük elle geçişlerde bunu
kendiliğinden yapar.

**Bir şey bozulduysa:**

```bash
xmactahoe doctor --fix
```

**Menü çubuğunda sıcaklık yok / tray'de yinelenen ikon var:**

```bash
xmactahoe-menubar
```

**Güncelleme sonrası bildirimler veya paneller bozuldu:**

```bash
xmactahoe-patches
systemctl --user restart plasma-plasmashell.service
```

**Yuvarlatılmış köşeler çalışmıyor (KWin sürümü değişti):**

```bash
./tools/build-rounded-corners.sh
```

**Bildirim balonları görünmüyor:**

```bash
xmactahoe-notification-popups
systemctl --user restart plasma-plasmashell.service
```

---

## 9. Kaldırma ve geri alma

```bash
./uninstall.sh               # temayı kaldırır, Breeze'a döner
./uninstall.sh --restore     # kurulum öncesi ayarları geri getirir
xmactahoe restore            # kurulumdan sonra aynı işi yapar
```

Sistem geneli parçalar (Plymouth, giriş ekranı) elle kaldırılır:

```bash
sudo plymouth-set-default-theme -R bgrt
sudo rm -rf /usr/share/plymouth/themes/xmactahoe /etc/plasmalogin.conf.d/theme.conf
```

---

## 10. Lisans ve teşekkürler

Bu proje **GPL-3.0-or-later** lisansı altındadır. Ayrıntılar için
[LICENSE](LICENSE) ve [CREDITS.md](CREDITS.md) dosyalarına bakın.

Temel alınan ve birlikte paketlenen projeler:

- [XMacTahoe](https://github.com/chapdel/XMacTahoe) — Chapdel (GPL-3.0)
- [Plasma.Flex.Hub](https://github.com/zayronxio/Plasma.Flex.Hub) — zayronxio
- [WhiteSur](https://github.com/vinceliuice/WhiteSur-kde) ve MacTahoe ikonları —
  vinceliuice
- [KDE Rounded Corners](https://github.com/matinlotfali/KDE-Rounded-Corners) —
  matinlotfali
- Inter ve JetBrains Mono yazı tipleri — SIL Open Font License

> Apple, macOS ve ilgili markalar Apple Inc.'e aittir. Bu proje Apple ile
> bağlantılı değildir; yalnızca kişisel masaüstü özelleştirmesi içindir.
