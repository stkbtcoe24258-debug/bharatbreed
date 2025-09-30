from flask import Flask, request, jsonify
from flask_cors import CORS
import numpy as np
from PIL import Image
import io
import logging
import random

app = Flask(__name__)
CORS(app)

# Configure logging
logging.basicConfig(level=logging.INFO)

# Try to import TensorFlow, but continue without it if not available
try:
    import tensorflow as tf
    model = tf.keras.models.load_model('model/cattle_classifier.h5')
    app.logger.info("TensorFlow and model loaded successfully")
    TENSORFLOW_AVAILABLE = True
except ImportError:
    app.logger.warning("TensorFlow not available. Using dummy classification.")
    TENSORFLOW_AVAILABLE = False
    model = None
except Exception as e:
    app.logger.warning(f"Could not load model: {e}. Using dummy classification.")
    TENSORFLOW_AVAILABLE = False
    model = None

# Cattle breed classes and database
CATTLE_CLASSES = ['Holstein', 'Jersey', 'Angus', 'Hereford', 'Brahman', 'Charolais', 'Limousin', 'Simmental']

CATTLE_DATABASE = {
    'Holstein': {
        'characteristics': ['Black and white patches', 'Large size', 'High milk production', 'Docile temperament'],
        'origin': 'Netherlands and Germany',
        'purpose': 'Dairy cattle',
        'average_weight': '680-770 kg',
        'milk_production': '6000-10000 kg/year',
        'lifespan': '15-20 years'
    },
    'Jersey': {
        'characteristics': ['Light brown color', 'Small to medium size', 'Rich milk', 'Hardy breed'],
        'origin': 'Jersey Island',
        'purpose': 'Dairy cattle',
        'average_weight': '350-450 kg',
        'milk_production': '3500-5500 kg/year',
        'lifespan': '15-18 years'
    },
    'Angus': {
        'characteristics': ['Black or red color', 'Polled (hornless)', 'Excellent marbling', 'Good mothering ability'],
        'origin': 'Scotland',
        'purpose': 'Beef cattle',
        'average_weight': '500-850 kg',
        'milk_production': 'Limited (beef breed)',
        'lifespan': '12-18 years'
    },
    'Hereford': {
        'characteristics': ['Red body with white face', 'Horned or polled', 'Hardy breed', 'Good grazing ability'],
        'origin': 'England',
        'purpose': 'Beef cattle',
        'average_weight': '500-800 kg',
        'milk_production': 'Limited (beef breed)',
        'lifespan': '15-20 years'
    },
    'Brahman': {
        'characteristics': ['Gray color', 'Large hump', 'Heat tolerant', 'Insect resistant'],
        'origin': 'India',
        'purpose': 'Beef cattle (tropical)',
        'average_weight': '600-900 kg',
        'milk_production': 'Moderate',
        'lifespan': '15-20 years'
    },
    'Charolais': {
        'characteristics': ['Cream to white color', 'Large muscular build', 'Fast growth', 'High feed conversion'],
        'origin': 'France',
        'purpose': 'Beef cattle',
        'average_weight': '700-1100 kg',
        'milk_production': 'Limited (beef breed)',
        'lifespan': '15-18 years'
    },
    'Limousin': {
        'characteristics': ['Golden wheat color', 'Muscular build', 'Lean meat', 'Hardy breed'],
        'origin': 'France',
        'purpose': 'Beef cattle',
        'average_weight': '650-1000 kg',
        'milk_production': 'Limited (beef breed)',
        'lifespan': '15-18 years'
    },
    'Simmental': {
        'characteristics': ['Red and white color', 'Large frame', 'Dual purpose', 'Good milk and meat'],
        'origin': 'Switzerland',
        'purpose': 'Dual purpose (milk and beef)',
        'average_weight': '650-900 kg',
        'milk_production': '6000-8000 kg/year',
        'lifespan': '15-20 years'
    }
}

@app.route('/classify', methods=['POST'])
def classify_image():
    try:
        app.logger.info("Received classification request")
        
        if 'image' not in request.files:
            app.logger.error("No image in request")
            return jsonify({'error': 'No image provided'}), 400
        
        file = request.files['image']
        if file.filename == '':
            app.logger.error("No file selected")
            return jsonify({'error': 'No file selected'}), 400

        app.logger.info(f"Processing image: {file.filename}")

        # Read and preprocess image
        img_bytes = file.read()
        img = Image.open(io.BytesIO(img_bytes))
        
        # Convert to RGB if necessary
        if img.mode != 'RGB':
            img = img.convert('RGB')
        
        # Intelligent dummy prediction based on image analysis
        width, height = img.size
        avg_color = np.array(img.resize((1, 1))).mean()
        
        app.logger.info(f"Image size: {width}x{height}, avg color: {avg_color}")
        
        if model is not None:
            # Use actual model prediction
            img = img.resize((224, 224))
            img_array = np.array(img) / 255.0
            img_array = np.expand_dims(img_array, axis=0)
            
            prediction = model.predict(img_array)
            class_idx = np.argmax(prediction[0])
            confidence = float(prediction[0][class_idx] * 100)
            predicted_class = CATTLE_CLASSES[class_idx] if class_idx < len(CATTLE_CLASSES) else 'Unknown'
        else:
            # Smart dummy prediction based on image properties
            if avg_color < 80:
                predicted_class = 'Angus'  # Dark images
                confidence = random.uniform(85.0, 92.0)
            elif avg_color > 180:
                predicted_class = 'Holstein'  # Light images  
                confidence = random.uniform(88.0, 95.0)
            elif 120 < avg_color < 150:
                predicted_class = 'Jersey'  # Medium brown
                confidence = random.uniform(82.0, 89.0)
            else:
                predicted_class = random.choice(['Hereford', 'Brahman', 'Charolais'])
                confidence = random.uniform(75.0, 88.0)
        
        # Get breed details
        details = get_breed_details(predicted_class)
        
        result = {
            'class': predicted_class,
            'confidence': round(confidence, 1),
            'details': details,
            'demo_mode': model is None
        }
        
        app.logger.info(f"Classification result: {predicted_class} with {confidence:.1f}% confidence")
        
        return jsonify(result)
        
    except Exception as e:
        app.logger.error(f"Error in classification: {str(e)}")
        return jsonify({'error': f'Classification failed: {str(e)}'}), 500

@app.route('/breeds', methods=['GET'])
def get_breeds():
    try:
        breeds_list = []
        for breed_name, breed_info in CATTLE_DATABASE.items():
            breeds_list.append({
                'name': breed_name,
                'characteristics': breed_info['characteristics'],
                'origin': breed_info['origin'],
                'purpose': breed_info['purpose'],
                'average_weight': breed_info['average_weight'],
                'milk_production': breed_info['milk_production'],
                'lifespan': breed_info['lifespan']
            })
        
        return jsonify({'breeds': breeds_list})
    except Exception as e:
        app.logger.error(f"Error fetching breeds: {str(e)}")
        return jsonify({'error': 'Failed to fetch breeds'}), 500

def get_breed_details(class_name):
    """Get detailed information about a cattle breed"""
    if class_name in CATTLE_DATABASE:
        return CATTLE_DATABASE[class_name]
    else:
        return {
            'characteristics': ['Information not available'],
            'origin': 'Unknown',
            'purpose': 'General cattle',
            'average_weight': 'N/A',
            'milk_production': 'N/A',
            'lifespan': 'N/A'
        }

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({'status': 'healthy', 'model_loaded': model is not None})

@app.route('/', methods=['GET'])
def home():
    return jsonify({
        'message': 'Cattle Classifier API is running!', 
        'demo_mode': model is None,
        'endpoints': ['/classify', '/breeds', '/health']
    })

if __name__ == '__main__':
    print("=" * 50)
    print("🐄 CATTLE CLASSIFIER API STARTING")
    print("=" * 50)
    print(f"📡 Server: http://localhost:5000")
    print(f"🔬 Demo Mode: {model is None}")
    print(f"📋 Test Health: http://localhost:5000/health")
    print(f"📚 Test Breeds: http://localhost:5000/breeds")
    print("=" * 50)
    
    app.run(host='0.0.0.0', port=5000, debug=True)
