import os
from flask import Flask, request, jsonify
from flask_cors import CORS
from transformers import pipeline
from PIL import Image
import requests
from io import BytesIO

app = Flask(__name__)
CORS(app, resources={r"/generate_caption": {"origins": "*"}})

# Hugging Face se image captioning model load karein
# Ye model pehli baar run hone par download hoga (lagbhag 1GB), 
# isliye pehla request time le sakta hai.
print("Loading image captioning model...")
captioner = pipeline("image-to-text", model="Salesforce/blip-image-captioning-base")
print("Model loaded successfully!")


@app.route('/')
def home():
    return "Flask Backend for Image Processing is running!"

@app.route('/generate_caption', methods=['POST'])
def generate_caption():
    # Check karein ki request me file hai ya nahi
    if 'image' not in request.files:
        return jsonify({'error': 'No image file found in the request'}), 400

    file = request.files['image']
    
    # Agar user ne file select nahi ki
    if file.filename == '':
        return jsonify({'error': 'No selected file'}), 400

    print(f"Received image file: {file.filename}")
    try:
        # File se seedhe image ko open karein
        img = Image.open(file.stream)
        
        # Model ka istemal karke caption generate karein
        result = captioner(img)
        caption = result[0]['generated_text']
        
        print(f"Generated caption: {caption}")
        return jsonify({'caption': caption})
        
    except Exception as e:
        return jsonify({'error': f'An error occurred: {e}'}), 500

        
if __name__ == '__main__':
    # Ab fixed port aur host ke sath chalega
    app.run(host="0.0.0.0", port=5000, debug=True)