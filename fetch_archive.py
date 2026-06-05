import urllib.request, json
try:
    url = 'https://archive.org/advancedsearch.php?q=subject:(music+performance)+AND+format:(h.264)&fl[]=identifier,title&output=json&rows=5'
    data = json.loads(urllib.request.urlopen(url).read().decode('utf-8'))
    for doc in data['response']['docs']:
        id = doc['identifier']
        print(f"https://archive.org/download/{id}/{id}.mp4")
except Exception as e:
    print(e)
