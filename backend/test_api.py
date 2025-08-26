import requests
import json

# Server ka local address
API_URL = "http://localhost:5000/generate_caption"

# Ek sample image ka URL (aap ise badal bhi sakte hain)
IMAGE_URL = "https://huggingface.co/datasets/Narsil/image_dummy/raw/main/parrots.png"

# API ko bhejne ke liye data
payload = {
    "image_url": IMAGE_URL
}

print(f"Sending request to {API_URL} with image URL: {IMAGE_URL}")

# POST request bhejein
try:
    response = requests.post(API_URL, headers={'Content-Type': 'application/json'}, data=json.dumps(payload))
    response.raise_for_status()  # Agar koi HTTP error ho to batayega

    # Response ko print karein
    print("\n--- Server Response ---")
    print(f"Status Code: {response.status_code}")
    print(f"Response JSON: {response.json()}")
    print("-----------------------")

except requests.exceptions.RequestException as e:
    print(f"\nAn error occurred: {e}")