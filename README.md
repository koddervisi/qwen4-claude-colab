# Qwen4-35B + Claude Code (Google Colab · 0 TL API)

> Aylık **$100–$200** Claude Max / API aboneliği ödemeden, Alibaba'nın yeni **`Qwen4-35B-A3B`** (1M context, hibrit MoE, Apache-2.0) modelini **Google Colab** üzerinde çalıştırıp doğrudan kendi bilgisayarındaki **Claude Code** terminaline bağla.

```mermaid
flowchart LR
    PC["Senin Bilgisayarın\n(Claude Code CLI)"]
    CF["Ücretsiz Cloudflare Tüneli\n(https://*.trycloudflare.com)"]
    PROXY["Colab FastAPI Proxy\n(/v1/messages + Token + Keepalive)"]
    OLLAMA["Ollama (Colab GPU)\nQwen4-35B-A3B"]
    DRIVE["Google Drive Cache\n(1 Kere İndir → Sonra 0 İndirme)"]

    PC <--> CF <--> PROXY <--> OLLAMA
    OLLAMA <--> DRIVE
```

## Neden Bu Yöntem?

- **0 TL API Faturası:** Tüm model ağırlıkları açık kaynak (`Apache-2.0`), token başı ücret yok.
- **Kendi PC'nde Güçlü Ekran Kartı Şart Değil:** Model Google Colab GPU'sunda çalışır, kodlar senin bilgisayarında yazılır.
- **Kalıcı Google Drive Cache:** Model sadece ilk çalıştırmada Google Drive'a iner; sonraki oturumlarda sıfırdan indirme beklemezsin.
- **Otomatik GPU Algılama:**
  - **Colab L4 / A100 (24–40 GB VRAM):** `hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M` (tam kalite & yüksek hız)
  - **Ücretsiz Colab T4 (15 GB VRAM):** `hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-IQ3_XXS` (düşük VRAM uyumlu sürüm)
- **Pro İpucu (Çoğu Kişinin Bilmediği Avantaj):** **Google AI Pro** veya **Antigravity** üyeliğin varsa hesabına her ay otomatik **200–2.000 ücretsiz Colab Compute Unit** tanımlanır. Ekstra tek kuruş API parası ödemeden bu hazır kredilerle L4/A100 açıp `Qwen4-35B-A3B`'yi tam hızda kullanabilirsin.

---

## Sıfırdan Kurulum (3 Adım · ~3 Dakika)

### Ön Gereksinim (Bilgisayarında)
Node.js (v18+) kurulu olmalı. Claude Code CLI kurulu değilse tek komutla kur:
```bash
npm install -g @anthropic-ai/claude-code
```

### 1. Adım — Colab Notebook'u Aç ve Çalıştır
1. Bu depodaki [`Qwen4_35B_Claude_Code_Colab.ipynb`](./Qwen4_35B_Claude_Code_Colab.ipynb) dosyasını Google Colab'da aç (**File → Upload notebook** veya Google Drive üzerinden).
2. Üst menüden **Runtime → Change runtime type** kısmından GPU seç (**A100 / L4** önerilir, yoksa ücretsiz **T4**).
3. **Runtime → Run all** tıkla ve Google Drive iznini onayla.
4. Son hücrenin çıktısında ekrana basılan şu 2 bilgiyi kopyala:
   - **`TUNNEL_URL`**: `https://xxxx.trycloudflare.com`
   - **`API_TOKEN`**: `dervis_...`

### 2. Adım — Bu Depoyu Bilgisayarına İndir
```bash
git clone https://github.com/koddervisi/qwen4-claude-colab.git
cd qwen4-claude-colab
```

### 3. Adım — Tek Komutla Claude Code'u Bağla

**Windows:**
`baglan.bat` dosyasına çift tıkla (veya PowerShell'de `.\baglan.ps1` çalıştır).

**macOS / Linux:**
```bash
chmod +x baglan.sh
./baglan.sh
```

Script senden Colab'dan kopyaladığın `TUNNEL_URL` ve `API_TOKEN` bilgisini ister, Claude Code ayarlarını otomatik yazar ve doğrudan **`Qwen4-35B-A3B`** bağlı Claude Code terminalini başlatır!

---

## Sık Karşılaşılan Sorunlar

| Sorun | Sebep | Çözüm |
|---|---|---|
| `Connection refused` / URL açılmıyor | Colab oturumu kapanınca yeni tünel URL üretilir | Colab'daki yeni `trycloudflare.com` linkini yapıştır |
| İlk yanıt 20–40 sn bekliyor | Model ilk istekte VRAM'e yükleniyor | Normaldir; proxy'deki SSE keepalive bağlantıyı koparmaz, sonraki yanıtlar anında akar |
| T4 GPU'da bellek uyarısı | 15 GB VRAM sınırı | Notebook otomatik `UD-IQ3_XXS` ve `16K` context seçer; daha uzun context için L4/A100 kullan |

---

## Lisans & Katkı
MIT Lisansı — **Yazılımcı Derviş** açık kaynak eğitim serisi kapsamında hazırlanmıştır. Yıldız bırakmayı ve denediğin sonuçları paylaşmayı unutma!
