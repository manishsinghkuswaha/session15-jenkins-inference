"""A classroom prediction endpoint; x * 2 stands in for model inference."""

from fastapi import FastAPI


app = FastAPI(title="Session 12 Inference Demo", version="1.0")


@app.get("/predict")
def predict(x: float):
    return {"prediction": x * 2}


@app.get("/health")
def health():
    return {"status": "ok"}
