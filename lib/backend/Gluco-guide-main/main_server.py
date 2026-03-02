from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
import os
import sys

# Ensure modules can be found
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

# Helper to safely import modules
def load_module(name, path):
    try:
        from importlib import import_module
        mod = import_module(path)
        print(f"Successfully loaded {name}")
        return mod.app
    except Exception as e:
        print(f"Error loading {name} from {path}: {e}")
        return FastAPI(title=f"Placeholder for {name}")

module1 = load_module("Module 1", "module_1_recommendation_analysis.app")
module2 = load_module("Module 2", "module_2_spike_prediction.app")
module3 = load_module("Module 3", "module_3_risk_prediction.app")
module4 = load_module("Module 4", "module_4_tracker.app")

app = FastAPI(title="GlucoGuide Unified Backend")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.mount("/module1", module1)
app.mount("/module2", module2)
app.mount("/module3", module3)
app.mount("/module4", module4)

@app.get("/")
def read_root():
    return {"message": "GlucoGuide Unified Backend is running"}

if __name__ == "__main__":
    print("Listing all registered routes:")
    for route in app.routes:
        print(f"Path: {route.path}, Name: {route.name}")
    uvicorn.run(app, host="0.0.0.0", port=8005)
