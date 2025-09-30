import joblib
import json
import numpy as np
from sklearn.preprocessing import LabelEncoder
import os

def convert_model_to_json():
    # Load the model
    model_path = os.path.join('sih prototype 1 working model', 'cattle_buffalo_model.joblib')
    model = joblib.load(model_path)
    
    # Save model parameters
    model_data = {
        'coefficients': model.coef_.tolist() if hasattr(model, 'coef_') else None,
        'intercepts': model.intercept_.tolist() if hasattr(model, 'intercept_') else None,
        'classes': model.classes_.tolist() if hasattr(model, 'classes_') else None
    }
    
    # Create assets directory if it doesn't exist
    os.makedirs('assets', exist_ok=True)
    
    # Save as JSON
    with open('assets/model_data.json', 'w') as f:
        json.dump(model_data, f)
    
    print("Model converted and saved as JSON")

if __name__ == '__main__':
    convert_model_to_json()