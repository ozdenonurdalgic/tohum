# yol/kese.json'u denetler: eksen değerleri, bağlar, başlık uzunluğu. gonder.sh'tan önce çalıştır.
import json, sys
k = json.load(open('yol/kese.json'))
E = {'tur': {'hatir', 'tohum', 'hipotez'}, 'konu': {'kainat', 'ilim', 'nefis', 'ibadet', 'insanlar', 'dunya'},
     'agirlik': {'ana', 'yan'}, 'durum': {'kesede', 'ekildi', 'birakildi'}}
ids = {o['id'] for o in k['ogeler']}
hata = [f"{o['id']}: {a}={o.get(a)}" for o in k['ogeler'] for a, v in E.items() if o.get(a) not in v]
hata += [f"{o['id']}: bağ yok {b}" for o in k['ogeler'] for b in o.get('bag', []) if b not in ids]
hata += [f"{o['id']}: başlık 4 kelimeden uzun" for o in k['ogeler'] if len(o['baslik'].split()) > 4]
print('\n'.join(hata) or 'kese.json geçerli'); sys.exit(1 if hata else 0)
