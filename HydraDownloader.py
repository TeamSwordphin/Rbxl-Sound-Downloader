import requests
import time
from os.path import exists

maximum_retries = 10
sounds = {}

print("Beginning download of sounds...")

currentIndex = 0
maxIndex = len(sounds)

def requestSound(id, retries):
	if retries > maximum_retries:
		print(f"Cannot download sound {id}. ({currentIndex}/{maxIndex})")
		return

	time.sleep(1.5)

	r = requests.get(f'https://api.hyra.io/audio/{id}')
	if r.status_code == 200:
		open(f'{id}.ogg', 'wb').write(r.content)
		print(f"Saved {id}.ogg ({currentIndex}/{maxIndex})")
	else:
		print(f"Sound {id} returned status code {r.status_code}. Retrying ({retries}/{maximum_retries})")

		if r.status_code == 404:
			requestSound(id, retries + 5)
		else:
			requestSound(id, retries + 1)

for id in sounds:
	file_exists = exists(f'{id}.ogg')
	currentIndex += 1

	if file_exists:
		print(f"{id}.ogg already exists ({currentIndex}/{maxIndex})")
	else:
		requestSound(id, 0)

print("FINISHED!")