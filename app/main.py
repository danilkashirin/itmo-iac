"""Winter Village. Never forward the Kubernetes response or credentials to clients."""
import json
import os
import ssl
import time
from pathlib import Path
from threading import Lock
from urllib.request import Request, urlopen

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
BASE = Path(__file__).parent
SA = Path("/var/run/secrets/kubernetes.io/serviceaccount")
START = time.monotonic()
VERSION = "2.0.0"
lock = Lock()
cached = (0, [])


def ready_houses(items):
    result = []
    for pod in items:
        meta, status = pod["metadata"], pod.get("status", {})
        if meta.get("deletionTimestamp") or status.get("phase") != "Running":
            continue
        if meta.get("labels", {}).get("app") != "winter-village":
            continue
        if any(c["type"] == "Ready" and c["status"] == "True"
               for c in status.get("conditions", [])):
            result.append({
                "uid": meta["uid"], "name": meta["name"],
                "node": pod["spec"]["nodeName"], "namespace": meta["namespace"],
                "image": next((c["image"] for c in pod["spec"].get("containers", [])
                               if c["name"] == "village"), "—"),
                "born": meta["creationTimestamp"], "ip": status.get("podIP") or "—",
                "phase": status["phase"], "ready": True,
                "restarts": sum(c.get("restartCount", 0)
                                for c in status.get("containerStatuses", [])),
            })
    return sorted(result, key=lambda x: (x["born"], x["name"]))


def houses():
    global cached
    with lock:
        if cached[0] > time.monotonic():
            return cached[1]
        ns = os.environ["POD_NAMESPACE"]
        url = (f"https://kubernetes.default.svc/api/v1/namespaces/{ns}/pods"
               "?labelSelector=app%3Dwinter-village")
        token = (SA / "token").read_text().strip()
        request = Request(url, headers={"Authorization": "Bearer " + token})
        context = ssl.create_default_context(cafile=str(SA / "ca.crt"))
        with urlopen(request, context=context, timeout=3) as response:
            result = ready_houses(json.load(response)["items"])
        cached = (time.monotonic() + 1.5, result)
        return result


@app.get("/")
def home():
    return FileResponse(BASE / "index.html", headers={"Cache-Control": "no-cache"})


@app.get("/health")
def health():
    return {"ok": True, "version": VERSION}


@app.get("/api/village")
def village():
    try:
        pods = houses()
    except (OSError, KeyError, ValueError):
        raise HTTPException(503, "Список домиков временно недоступен") from None
    return {"houses": pods, "servedBy": os.environ["POD_NAME"],
            "node": os.environ["NODE_NAME"], "version": VERSION,
            "infra": os.getenv("INFRA_VERSION", "unknown"),
            "uptime": int(time.monotonic() - START)}
