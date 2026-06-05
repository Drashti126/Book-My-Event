import urllib.request, os
try:
    os.makedirs('assets/videos', exist_ok=True)
    req = urllib.request.Request(
        'https://assets.mixkit.co/videos/preview/mixkit-crowd-in-front-of-a-stage-at-a-concert-14-large.mp4',
        headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36'}
    )
    with urllib.request.urlopen(req) as response, open('assets/videos/concert.mp4', 'wb') as out_file:
        out_file.write(response.read())
    print("Download successful")
except Exception as e:
    print(f"Failed: {e}")
