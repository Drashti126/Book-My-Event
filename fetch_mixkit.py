import urllib.request, re
try:
    req = urllib.request.Request(
        'https://mixkit.co/free-stock-video/music/',
        headers={'User-Agent': 'Mozilla/5.0'}
    )
    html = urllib.request.urlopen(req).read().decode('utf-8')
    links = re.findall(r'src="(https://assets.mixkit.co/videos/preview/[^"]+)"', html)
    print(list(set(links))[:5])
except Exception as e:
    print(e)
