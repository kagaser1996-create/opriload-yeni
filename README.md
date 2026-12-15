# opriload-yeni

Elita OptiLoad: palet ve konteyner yükleme planlayıcısı (tek dosya: `index.html`).

## Supabase kurulumu (bir kez)

Giriş, kullanıcı rolleri ve sevk talepleri Supabase'de tutulur; böylece satışın gönderdiği talep
lojistiğin bilgisayarına anında düşer.

1. Supabase panelinde **SQL Editor > New query** açın, `supabase/setup.sql` dosyasının tamamını yapıştırıp **Run** deyin.
2. Uygulamada **Hesap Oluştur** ile kendi e-postanızla kayıt olun (Supabase e-posta doğrulaması açıksa gelen bağlantıya tıklayın).
3. Kendinizi yönetici yapmak için SQL Editor'da bir kez çalıştırın:
   `update public.profiles set role = 'admin' where email = 'sizin@epostaniz.com';`
4. Diğer kullanıcılar kayıt olduktan sonra rollerini (Satış / Lojistik / Yönetici) uygulamadaki **Yönetici Paneli**nden atayın.

Yeni kullanıcılar her zaman "Satış" rolüyle başlar. Satış yalnızca kendi taleplerini görür ve kendi talebini onaylayamaz;
lojistik ve yönetici tüm talepleri görür ve karar verir. Bu kurallar veritabanında (RLS) uygulanır.
