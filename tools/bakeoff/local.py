#!/usr/bin/env python3
"""Temporary: the same sheet on an open model, compressed so that it fits on a GitHub machine (4 cores, 16 GB)."""
import json, os, re, subprocess, sys, time, urllib.request

name, out = sys.argv[1], sys.argv[2]
REPOS = {"qwen3.8-27b": ["unsloth/Qwen3.8-27B-GGUF", "bartowski/Qwen_Qwen3.8-27B-GGUF", "lmstudio-community/Qwen3.8-27B-GGUF", "Qwen/Qwen3.8-27B-GGUF"],
         "qwen4-35b-a3b": ["unsloth/Qwen4-35B-A3B-GGUF", "bartowski/Qwen_Qwen4-35B-A3B-GGUF", "lmstudio-community/Qwen4-35B-A3B-GGUF", "Qwen/Qwen4-35B-A3B-GGUF"],
         "gpt-oss-20b": ["ggml-org/gpt-oss-20b-GGUF", "unsloth/gpt-oss-20b-GGUF"]}
result = {"model": name}


def get(url, **kw):
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "fleka-test", **kw}), timeout=60) as r:
        return json.loads(r.read().decode())


def pick():
    """The largest file that fits into 13.6 GB."""
    best, seen = None, []
    for repo in REPOS[name]:
        try:
            files = [f for f in get(f"https://huggingface.co/api/models/{repo}/tree/main?recursive=true") if f["path"].endswith(".gguf")]
        except Exception as e:
            seen.append(f"{repo}: {e}"); continue
        for f in files:
            size = f.get("lfs", {}).get("size") or f["size"]
            if "mmproj" in f["path"] or "-of-" in f["path"] or size > 13.6e9: continue
            if best is None or size > best[2]: best = (repo, f["path"], size)
        if best: break
    result["seen"] = seen
    return best


try:
    repo, path, size = pick()
    result["file"], result["GB"] = f"{repo}/{path}", round(size / 1e9, 1)
    print(result, flush=True)
    subprocess.run(["curl", "-sSL", "--retry", "5", "-o", "/mnt/model.gguf" if os.access("/mnt", os.W_OK) else "model.gguf", f"https://huggingface.co/{repo}/resolve/main/{path}"], check=True)
    model = "/mnt/model.gguf" if os.path.exists("/mnt/model.gguf") else "model.gguf"
    server = subprocess.Popen(["./llama/llama-server", "-m", model, "-c", "12000", "-t", "4", "--jinja", "--port", "8099", "-np", "1"],
                              stdout=open("server.log", "w"), stderr=subprocess.STDOUT)
    for _ in range(120):
        time.sleep(5)
        try:
            if get("http://127.0.0.1:8099/health").get("status") == "ok": break
        except Exception:
            if server.poll() is not None: raise SystemExit("server stopped")
    sheet = open("tools/bakeoff/sentences.txt", encoding="utf-8").read()
    body = {"messages": [{"role": "user", "content": sheet}], "temperature": 0.1, "max_tokens": 7000,
            "chat_template_kwargs": {"reasoning_effort": "low"} if name.startswith("gpt") else {"enable_thinking": False}}
    t0 = time.time()
    req = urllib.request.Request("http://127.0.0.1:8099/v1/chat/completions", data=json.dumps(body).encode(), headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=3 * 3600) as r:
        answer = json.loads(r.read().decode())
    result.update(seconds=round(time.time() - t0), text=answer["choices"][0]["message"].get("content") or "", usage=answer.get("usage"),
                  finish=answer["choices"][0].get("finish_reason"))
except BaseException as e:
    result["error"] = repr(e)
    if os.path.exists("server.log"): result["log"] = open("server.log").read()[-1500:]
os.makedirs(out, exist_ok=True)
json.dump(result, open(f"{out}/local-{name}.json", "w"), ensure_ascii=False, indent=1)
print({k: v for k, v in result.items() if k != "text"}, flush=True)
