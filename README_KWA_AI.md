# Meneja Mizigo – Cloud Connect

Programu hii imewekwa kuunganishwa na Supabase project iliyopo ya ROK ORDER.

## Muunganisho
- Project URL imejazwa ndani ya `index.html`.
- Supabase Publishable key imejazwa ndani ya `index.html` (ni ufunguo wa client/public; usiweke service_role/secret key hapa).
- Data ya programu hutumia majedwali `mizigo_permits` na `mizigo_orders`, si majedwali ya ROK ORDER.

## Muhimu kabla ya majaribio
1. Deploy faili hizi kwenye HTTPS (kwa mfano GitHub Pages, Netlify au Vercel).
2. Supabase Dashboard → Authentication → URL Configuration: weka Site URL ya anwani utakayotumia, na ongeza anwani hiyo kwenye Redirect URLs.
3. Authentication → Providers → Email: thibitisha kuwa Email provider imewashwa.
4. Fungua app kwenye HTTPS, jisajili kwa email yako, thibitisha email kama Supabase inahitaji, kisha ingia.
5. Jaribu kuhifadhi kibali kimoja cha majaribio na oda moja. Usitumie data halisi mpaka majaribio yapite.

## Faili
- `index.html`: app na Supabase config.
- `schema.sql`: schema ya majedwali ya Meneja Mizigo pekee.
- `manifest.json`, `sw.js`, `icon.svg`: PWA.

Usishiriki Database password, service_role key au secret key.
