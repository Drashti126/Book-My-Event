import urllib.request, os

urls = {
    'coldplay.jpg': 'https://dummyimage.com/600x400/1e3a8a/ffffff&text=Coldplay+Concert',
    'tech.jpg': 'https://dummyimage.com/600x400/065f46/ffffff&text=Tech+Conference',
    'music.jpg': 'https://dummyimage.com/600x400/4c1d95/ffffff&text=Music+Festival',
    'sports.jpg': 'https://dummyimage.com/600x400/991b1b/ffffff&text=Sports+Match'
}

os.makedirs('assets/images/sponsors', exist_ok=True)

for name, url in urls.items():
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    try:
        with urllib.request.urlopen(req) as response, open(f'assets/images/sponsors/{name}', 'wb') as out_file:
            out_file.write(response.read())
        print(f"Downloaded {name}")
    except Exception as e:
        print(f"Failed {name}: {e}")
