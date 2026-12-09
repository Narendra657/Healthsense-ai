"""
HEALTHSENSE-AI Backend Application
Early Disease Risk Estimation using Health Data and Optional Face/Skin Image
NOTE: This system estimates risk, NOT medical diagnosis.
"""
import os
import logging
from datetime import datetime

import numpy as np
from flask import Flask, request, jsonify
from flask_cors import CORS
from werkzeug.utils import secure_filename

app = Flask(__name__)

# CORS setup for development. Restrict origins before any real deployment.
CORS(app, resources={r"/*": {"origins": "*"}}, supports_credentials=False)

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("HEALTHSENSE-AI")

UPLOAD_FOLDER = "uploads"
ALLOWED_EXTENSIONS = {"png", "jpg", "jpeg"}
os.makedirs(UPLOAD_FOLDER, exist_ok=True)
app.config["UPLOAD_FOLDER"] = UPLOAD_FOLDER


def predict_risk(features: np.ndarray):
    """Simple normalized risk estimation logic (placeholder for the trained model)."""
    max_value = np.max(features) if np.max(features) != 0 else 1
    normalized = features / max_value
    score = np.mean(normalized)
    risk_percentage = float(score * 100)

    if risk_percentage >= 70:
        level = "HIGH"
    elif risk_percentage >= 40:
        level = "MODERATE"
    else:
        level = "LOW"

    return round(risk_percentage, 2), level


def allowed_file(filename):
    return "." in filename and filename.rsplit(".", 1)[1].lower() in ALLOWED_EXTENSIONS


def validate_health_data(data):
    required_fields = {
        "age": (int, float),
        "gender": str,
        "blood_pressure": list,
        "cholesterol": (int, float),
        "blood_sugar": (int, float),
        "heart_rate": (int, float),
        "bmi": (int, float),
        "exercise_frequency": (int, float),
        "family_history": bool,
        "stress_level": (int, float),
    }

    errors = []
    for field, field_type in required_fields.items():
        if field not in data:
            errors.append(f"Missing field: {field}")
        elif not isinstance(data[field], field_type):
            errors.append(f"Invalid type for {field}")

    if "blood_pressure" in data:
        if not isinstance(data["blood_pressure"], list) or len(data["blood_pressure"]) != 2:
            errors.append("blood_pressure must be [systolic, diastolic]")

    return len(errors) == 0, errors


def success_response(data, status_code=200):
    return jsonify({"success": True, **data}), status_code


def error_response(message, status_code=400):
    return jsonify({"success": False, "error": message}), status_code


@app.route("/health", methods=["GET"])
def health():
    return success_response({
        "status": "online",
        "timestamp": datetime.utcnow().isoformat()
    })


@app.route("/status", methods=["GET"])
def status():
    return success_response({
        "message": "HEALTHSENSE-AI backend running",
        "available_endpoints": ["/health", "/status", "/predict", "/explain", "/analyze-image"]
    })


@app.route("/predict", methods=["POST"])
def predict():
    try:
        data = request.get_json()
        if not data:
            return error_response("Missing JSON body")

        valid, errors = validate_health_data(data)
        if not valid:
            return error_response(errors)

        systolic, diastolic = data["blood_pressure"]
        features = np.array([
            float(data["age"]),
            1 if data["gender"].upper() == "M" else 0,
            float(systolic),
            float(diastolic),
            float(data["cholesterol"]),
            float(data["blood_sugar"]),
            float(data["heart_rate"]),
            float(data["bmi"]),
            float(data["exercise_frequency"]),
            1 if data["family_history"] else 0,
            float(data["stress_level"]),
        ])

        risk_percentage, risk_level = predict_risk(features)

        return success_response({
            "risk_percentage": risk_percentage,
            "risk_level": risk_level,
            "timestamp": datetime.utcnow().isoformat(),
            "disclaimer": "This is a risk estimate, not a medical diagnosis."
        })
    except Exception as e:
        logger.error(str(e))
        return error_response("Prediction failed", 500)


@app.route("/explain", methods=["POST"])
def explain():
    try:
        data = request.get_json()
        if not data:
            return error_response("Missing JSON body")

        explanation = {
            "top_risk_factors": ["cholesterol", "age", "blood_pressure"],
            "protective_factors": ["exercise_frequency"],
            "note": "Explanation is illustrative for review phase."
        }
        return success_response({"explanation": explanation})
    except Exception as e:
        logger.error(str(e))
        return error_response("Explanation failed", 500)


@app.route("/analyze-image", methods=["POST"])
def analyze_image():
    if "image" not in request.files:
        return error_response("No image uploaded")

    file = request.files["image"]
    if file.filename == "":
        return error_response("Empty filename")
    if not allowed_file(file.filename):
        return error_response("Invalid file type")

    filename = secure_filename(file.filename)
    filepath = os.path.join(app.config["UPLOAD_FOLDER"], filename)
    file.save(filepath)

    # Placeholder analysis (no trained vision model yet)
    result = {
        "faces_detected": 1,
        "skin_health_score": 65,
        "note": "Image analysis is supplementary only."
    }

    os.remove(filepath)
    return success_response({"image_analysis": result})


@app.errorhandler(404)
def not_found(e):
    return error_response("Endpoint not found", 404)


@app.errorhandler(500)
def server_error(e):
    return error_response("Internal server error", 500)


if __name__ == "__main__":
    print("HEALTHSENSE-AI Backend Running")
    print("Local URL: http://127.0.0.1:5000")
    # host="0.0.0.0" lets a phone on the same Wi-Fi reach the server
    app.run(host="0.0.0.0", port=5000, debug=True)
