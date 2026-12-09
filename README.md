# HEALTHSENSE-AI

An Explainable AI (XAI) based mobile application for **early disease risk estimation** and **preventive healthcare awareness** using non-invasive data sources such as health parameters and facial images.

> **Disclaimer:** HEALTHSENSE-AI estimates risk. It does **not** provide medical diagnosis and does not replace professional medical consultation.

## Purpose

Lifestyle diseases such as diabetes, hypertension and cardiovascular disorders often develop silently. Regular screening is neglected due to cost, awareness and limited access to healthcare, especially in rural areas. HEALTHSENSE-AI aims to:

- Give users an early, accessible estimate of health risk.
- Combine facial image features with optional health parameters (age, BMI, blood pressure, glucose, lifestyle).
- Show Low / Medium / High risk levels with explanations of contributing factors.
- Encourage healthier habits and timely consultation with doctors.

## Features

- Disease risk prediction from health parameters
- Image analysis endpoint for facial/skin input (placeholder logic in this version)
- Risk explanation endpoint (illustrative in this version)
- AI assistant chat screen and health history screen (Flutter UI)
- Flutter mobile app connected to a Flask REST backend

## Repository Structure

```
healthsense-ai/
├── backend/
│   ├── app.py              # Flask REST API (predict, explain, analyze-image)
│   └── requirements.txt    # Python dependencies
├── mobile/
│   └── lib/
│       ├── main.dart                  # App entry point and routes
│       ├── services/api_service.dart  # HTTP client for the backend
│       └── screens/results_screen.dart# Risk result screen
├── docs/
│   └── Project_Report.pdf  # Full project report
├── .gitignore
└── README.md
```

## Tech Stack

| Layer    | Technology                                   |
|----------|----------------------------------------------|
| Mobile   | Flutter, Dart, Provider, Dio, Google Fonts   |
| Backend  | Python, Flask, Flask-CORS, NumPy             |
| AI/ML    | TensorFlow / PyTorch, OpenCV, Scikit-learn (per report) |
| XAI      | SHAP (per report)                            |

## Setup: Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

The server starts on port `5000`. Test it at `http://127.0.0.1:5000/health`.

## Setup: Mobile App

1. Install Flutter and create a project, or use the existing `mobile/` folder as a reference.
2. In `mobile/lib/services/api_service.dart`, replace `YOUR_LOCAL_IP` with your computer's local IP (run `ipconfig` on Windows or `ifconfig` on Linux/macOS).
3. Make sure the phone and computer are on the same Wi-Fi network.
4. Run:

```bash
cd mobile
flutter pub get
flutter run
```

## API Endpoints

| Method | Endpoint         | Description                          |
|--------|------------------|--------------------------------------|
| GET    | `/health`        | Server health check                  |
| GET    | `/status`        | Backend status and endpoint list     |
| POST   | `/predict`       | Returns risk percentage and level    |
| POST   | `/explain`       | Returns factor explanation           |
| POST   | `/analyze-image` | Accepts PNG/JPG image upload         |

Example request to `/predict`:

```json
{
  "age": 45,
  "gender": "M",
  "blood_pressure": [130, 85],
  "cholesterol": 210,
  "blood_sugar": 110,
  "heart_rate": 75,
  "bmi": 27.5,
  "exercise_frequency": 2,
  "family_history": true,
  "stress_level": 6
}
```

## Current Limitations

- The `/predict` logic is a simple normalized scoring function, not yet the trained CNN + ML model described in the report.
- `/analyze-image` returns placeholder results.
- `/explain` returns illustrative factors, not real SHAP values.
- Flutter source is partial. Models, providers, widgets and other screens need to be added from the complete project.
- CORS is open (`*`) and the app uses debug mode. Restrict both before deployment.

## Team

- M. Santhi Kumari (22KQ1A5487)
- T. Vyshnavi (22KQ1A54A0)
- B. Narendra Reddy (22KQ1A54A8)
- P.V. Pavan Kumar (22KQ1A54C3)
- K. Subba Rao (23KQ5A5409)

**Guide:** Mrs. B.V.S. Mounika, Assistant Professor, Dept. of AI & DS
**Institution:** PACE Institute of Technology and Sciences, Vallur (Autonomous), affiliated to JNTU Kakinada

## License

Academic project. Add a license if you plan to share it publicly.
