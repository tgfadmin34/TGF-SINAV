# TGF Sınav Sistemi — Yayınlama Rehberi

## Adım 1: Supabase Veritabanını Kurun

1. supabase.com > SQL Editor'ı açın
2. `setup.sql` dosyasının içeriğini kopyalayın
3. "Run" butonuna basın
4. "Success" mesajını görünce devam edin

## Adım 2: GitHub'a Yükleyin

1. github.com'da yeni repository açın: `tgf-sinav` (Public)
2. Tüm bu dosyaları yükleyin (sürükle-bırak)
3. "Commit changes" butonuna basın

## Adım 3: Vercel'e Bağlayın

1. vercel.com > GitHub ile giriş yapın
2. `tgf-sinav` reposunu import edin
3. "Deploy" butonuna basın — bitti!

## Adım 4: İlk Admin Kullanıcısını Oluşturun

1. Supabase > Authentication > Users > "Invite user"
2. E-postanızı girin → davet maili gelir
3. Şifrenizi belirleyin ve giriş yapın
4. SQL Editor'da çalıştırın:

```sql
UPDATE profiles SET role = 'admin', name = 'İhsan Bey'
WHERE id = (SELECT id FROM auth.users WHERE email = 'sizin@email.com');
```

## Özellikler

- ✅ Supabase ile gerçek veritabanı
- ✅ E-posta/şifre ile giriş sistemi
- ✅ Admin paneli (soru/kullanıcı/sonuç yönetimi)
- ✅ Çoktan seçmeli, D/Y, açık uçlu sorular
- ✅ 30 dakika geri sayım
- ✅ Otomatik puanlama
- ✅ Sertifika (yazdırılabilir PDF)
- ✅ TGF logosu entegre
- ✅ Mobil uyumlu
