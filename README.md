<div align="center">

# ledger

### Projenizin oturumlar arası hafızası.

**Claude Code, bağlam penceresi her sıfırlandığında her şeyi unutur.**
Bir `/compact`, bir `/clear` ya da kapanan bir terminal — ve hedefler, kararlar, çoktan elediğiniz çıkmaz yollar, tam da yazmak üzere olduğunuz satır, hepsi uçup gider. Her oturuma "nerede kalmıştık" diye on dakika anlatarak başlarsınız.

**ledger bunu çözer.** Kendi kendini güncelleyen küçük bir **canlı dosya** kümesi tutar — böylece her oturum, bir compaction sonrası soğuktan açılan oturum bile, neyin bittiğini, neyin devam ettiğini, neyin engellendiğini ve tam sonraki adımı tam olarak bilir.

Kendi kendine çalışır. Onu hiç çağırmazsınız.

[Kurulum](#kurulum) · [Nasıl çalışır](#nasıl-çalışır) · [Canlı dosyalar](#canlı-dosyalar) · [Güvenlik](#güvenlik-ve-tasarım-ilkeleri)

`CC BY-ND 4.0` · Claude Code eklentisi + becerisi · sıfır bağımlılıklı çekirdek

<br>

<img src="assets/demo.gif" alt="ledger yeni bir oturumun başında son durumu toplar — son oturum, devam edenler, açık karar ve canlı dosyalar — ve tam kaldığınız yerden devam eder" width="840">

</div>

---

## 30 saniyelik özet

Projenizi Claude Code'da açtığınız anda, **ilk mesajınızdan önce**, bu brifing otomatik olarak enjekte edilir:

```
── ledger · auto-catchup ──
• Önceki oturum: auth refresh flow
• Tam sonraki adım:
    src/lib/api.ts:refresh() içine 401-retry interceptor'ı bağla
    — cookie yaklaşımı terk edildi (service-worker yarışı).
• Devam eden:
    - [~] wire 401-retry interceptor in src/lib/api.ts
• Engellenmiş:
    - [!] OAuth callback — blocked: Google console erişimi bekleniyor
• Önceki oturumdan beri commit'ler:  3a1f2e9 add refresh stub
• Çalışma ağacı: 1 commit'lenmemiş dosya.
```

Bunu siz istemediniz. Çoktan yürüdüğünüz çıkmazı hatırlamak zorunda değilsiniz. Sadece devam edersiniz.

Oturum bittiğinde — ya da Claude Code işin ortasında compact yaptığında — ledger her şeyi otomatik olarak diske anlık görüntüler. Döngü kapanır. Hiçbir şey kaybolmaz.

---

## Kurulum

ledger iki şekilde gelir. Çoğu kişinin istediği **eklenti**dir: otomasyonu sizin için bağlar.

### Eklenti olarak (önerilen — kendi kendine çalışır)

```bash
# Claude Code içinde:
/plugin marketplace add realdeal88/ledger-tr
/plugin install ledger@ledger-tr
```

Hepsi bu. Beş hook kurulumda kaydolur. Herhangi bir projeyi açın, bir kez `/ledger init` çalıştırın, izleme aktiftir.

### Bağımsız beceri olarak (yalnızca `/ledger` komutu, otomatik hook yok)

Yalnızca `/ledger` komutunu istiyor ve hook kurmamayı tercih ediyorsanız:

```bash
git clone https://github.com/realdeal88/ledger-tr
cp -r ledger-tr/skills/ledger ~/.claude/skills/ledger
```

> **Namespace notu:** Eklenti olarak kurulduğunda komut `/ledger:ledger` olur (Claude Code eklenti becerilerini namespace'ler). Bağımsız beceri olarak kurulduğunda yalnızca `/ledger`.

---

## Hızlı başlangıç

```bash
# 1. Projeyi Claude Code'da açın
# 2. Canlı dosyaları oluşturun (proje başına bir kez — hiçbir şeyin üzerine yazmaz):
/ledger init
# 3. ...sadece çalışın.
```

Buradan sonra özel bir şey yapmazsınız. Siz ilerledikçe ledger dosyaları güncel tutar. Projeyi bir dahaki açışınızda — ya da Claude Code compact yaptığı anda — durumunuz çoktan kaydedilmiş ve geri okunmuştur.

Gitmeden önce zengin, elle yazılmış bir devir için: `/ledger handoff` — ve bağlamı talep üzerine geri yüklemek için: `/ledger` (veya `/ledger catchup`).

---

## Nasıl çalışır

Tasarım kuralı tek satır: **disiplin hook ile garanti edilir, modelin hafızasıyla değil.** Modelin "güncellemeyi hatırlamasına" güvenen her izleme sistemi aynı şekilde başarısız olur — unutan oturum, çöken oturumdur ve durum kaybolur. ledger yazma işlemini beş **bloke etmeyen** hook aracılığıyla mekanik olarak garanti eder.

| Ne zaman | Hook | Ne olur |
|---|---|---|
| **Oturum başında** | `ledger-catchup.sh` | auto-catchup brifingini enjekte eder — son konu, tam sonraki adım, devam eden + engellenmiş görevler ve önceki oturumdan beri commit deltası. |
| **Çalışırken** | `ledger-drift.sh` | Debounce'lu bir dürtme (en fazla 25 dk'da bir) — yalnızca kod değişiyor ama canlı dosyalar kımıldamadıysa. Geri kalan zaman sessiz. |
| **Canlı dosya düzenlemelerinde** | `ledger-dashboard.sh` | HTML panosunu yeniden üretir (debounce'lu). İsteğe bağlı. |
| **Bir compaction'dan önce** | `ledger-checkpoint.sh` | `SESSION.md`'yi anlık görüntüler, `LOG.md`'ye ekler, canlı dosyaları commit'ler. |
| **Oturum sonunda** | `ledger-checkpoint.sh` | Aynı anlık görüntü — böylece yarın taze bir terminal tek bir ritim kaybetmeden devam eder. |

Bunu güvenilir kılan iki şey:

- **Hiçbir hook sizi engelleyemez.** Asla bloke eden bir karar döndürmezler — yalnızca metin enjekte eder veya dosya yazarlar. (Önemli: bloke eden bir `Stop` hook'u, genişletilmiş düşünme ile birlikte Claude Code'da bir API hatası fırlatır. ledger'ın bilerek hiç `Stop` hook'u yoktur.)
- **Anlık görüntü her zaman vardır, ama onu *siz* zenginleştirirsiniz.** Shell düzeyindeki checkpoint tabandır; `/ledger handoff` çalıştırdığınızda "neden"leri ve çıkmazları içeren 8 bölümlü sürümü yazarsınız ve ledger bunu korur, asla bir shell anlık görüntüsüyle üzerine yazmaz.

---

## Canlı dosyalar

Markdown gerçeğin kaynağıdır. Diğer her şey — pano, brifing — bunlardan türetilir. **Proje kökünde** bulunurlar:

| Dosya | Değişebilirlik | İçerik |
|---|---|---|
| `SESSION.md` | üzerine yaz | Geçici anlık görüntü: tam sonraki adım + kaybedilmemesi gereken bağlam. |
| `TRACKER.md` | yerinde düzenle | Duruma göre görevler: `[ ]` · `[~]` · `[x]` · `[!]` · `[-]`. **"Ne kaldı"nın kalbi.** |
| `GOALS.md` | yerinde düzenle | Sprint hedefi + olmazsa olmazlar; bir ✅ Tamamlandı arşivi. |
| `DECISIONS.md` | **yalnızca ekleme** | Her önemli "neden" — bağlam, seçim, reddedilen alternatifler. |
| `MISTAKES.md` | **yalnızca ekleme** | Her gerçek hata: ne, neden, tespit sinyali, bunun yerine ne yapmalı. |
| `LOG.md` | **yalnızca ekleme** | Oturumların ve olayların kronolojik geçmişi. |

> Sonraki oturuma bırakabileceğiniz en değerli satır, nedeniyle birlikte bir engel ya da `LOG.md` içinde bir çıkmazı kaydeden bir `TRIED:` notudur. Bunlar yeniden keşfedilmesi en pahalı şeylerdir.

---

## Güvenlik ve tasarım ilkeleri

ledger bilerek tutucudur. Bir *izleme* sistemidir, bir otonomi motoru değil — hatırlar, asla çalışmaya devam etmeye karar vermez.

- **İzle, zorlama.** ledger durumu kaydeder. Sizi devam etmeye itmez, durmanızı geçersiz kılmaz, kendi başına bir şey çalıştırmaz. Süreklilik ≠ otonomi.
- **Proje başına tercihe bağlı.** `/ledger init` çalıştırana kadar **sıfır** dosya oluşturur. Bir repo'yu sadece okumak için açın, ledger hiçbir şey yapmaz.
- **Yalnızca kendi dosyalarını commit'ler.** Checkpoint yalnızca altı canlı Markdown dosyasını stage'ler ve commit'ler — **asla kodunuzu değil.**
- **Sıfır bağımlılıklı çekirdek.** catchup, checkpoint ve drift saf `bash` + `git`'tir. Node yok, kurulum adımı yok, bozulacak bir şey yok. Yalnızca isteğe bağlı HTML panosu bir TypeScript çalışma zamanı (`bun` veya `npx tsx`) ister — ve yoksa sessizce atlar.
- **Müşteri, sonraki oturumdur.** Her tasarım kararı, bunu soğuktan devralan bağlam penceresi için optimize edilmiştir.

---

## Lisans

[CC BY-ND 4.0](LICENSE) © realdeal88
