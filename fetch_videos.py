import urllib.request, re
try:
    html = urllib.request.urlopen('https://mixkit.co/free-stock-video/music/').read().decode('utf-8')
    print(re.findall(r'src="(https://assets.mixkit.co/videos/preview/[^"]+)"', html)[:5])
except Exception as e:
    print(e)
