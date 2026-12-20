"""Generate an offline preview from the Flutter screenshot test and lossless source copies."""
from base64 import b64encode
from pathlib import Path
import json

root = Path(__file__).resolve().parent.parent
screens = [
    ('menu','Mulai'),('levels','Pilih level'),('play','Bermain'),('pourLeft','Tuang ke tabung kiri'),('hint','Hint'),
    ('confetti','Tabung selesai'),('win','Kemenangan'),('settings','Pengaturan'),('reward','Iklan Reward'),
    ('Store','Store'),('product0','DANA'),('product1','Google Play'),
    ('product2','Premium'),('product3','Pulsa'),('Bantuan','Bantuan'),
    ('reset','Reset'),('Keluar','Keluar'),('splash','Splash')]

def uri(path, kind):
    return 'data:' + kind + ';base64,' + b64encode(path.read_bytes()).decode('ascii')

data = [[title, uri(root / f'build/screens/{key}.png','image/png')] for key,title in screens]
audio = {key:uri(root / f'assets/audio/{key}.mp3','audio/mpeg') for key in ('tuang','musikwatersort')}
html = (root / 'tool/gallery.html').read_text(encoding='utf8')
html = html.replace('__COUNT__',str(len(screens))).replace('__SCREENS__',json.dumps(data)).replace('__AUDIO__',json.dumps(audio))
(root / 'Preview.html').write_text(html,encoding='utf8')
