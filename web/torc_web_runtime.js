const LITERT_VERSION = "2.6.0";
const LITERT_ESM_URL = `https://cdn.jsdelivr.net/npm/@litertjs/core@${LITERT_VERSION}/+esm`;
const LITERT_WASM_DIR = `https://cdn.jsdelivr.net/npm/@litertjs/core@${LITERT_VERSION}/wasm/`;

const IDB_NAME = "torc_web_scans";
const IDB_VERSION = 1;
const IDB_STORE = "thumbnails";
const THUMB_MAX_DIM = 480;
const THUMB_JPEG_QUALITY = 0.78;

let _litertModule = null;
let _litertPromise = null;
let _model = null;
let _initPromise = null;
let _dbPromise = null;

async function ensureLiteRt() {
  if (_litertModule) return _litertModule;
  if (!_litertPromise) {
    _litertPromise = (async () => {
      const mod = await import(LITERT_ESM_URL);
      await mod.loadLiteRt(LITERT_WASM_DIR);
      _litertModule = mod;
      return mod;
    })().catch((err) => {
      _litertPromise = null;
      throw err;
    });
  }
  return _litertPromise;
}

// Freezes dynamic batch dimension (-1 -> 1) in TFLite shape_signature tables
// in-memory so LiteRT.js 2.6.0 exact-shape validation accepts [1, H, W, C]
// without modifying the original .tflite asset file on disk.
function freezeDynamicBatchDim(bytes) {
  if (
    bytes.length < 8 ||
    bytes[4] !== 0x54 || // 'T'
    bytes[5] !== 0x46 || // 'F'
    bytes[6] !== 0x4c || // 'L'
    bytes[7] !== 0x33    // '3'
  ) {
    return;
  }

  const dv = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const inBounds = (offset, size) => offset >= 0 && offset + size <= bytes.byteLength;

  const fieldPos = (table, idx) => {
    if (!inBounds(table, 4)) return 0;
    const vtable = table - dv.getInt32(table, true);
    if (!inBounds(vtable, 4)) return 0;
    const vlen = dv.getUint16(vtable, true);
    const slot = 4 + idx * 2;
    if (slot + 2 > vlen || !inBounds(vtable + slot, 2)) return 0;
    const rel = dv.getUint16(vtable + slot, true);
    return rel ? table + rel : 0;
  };

  const readVector = (table, idx) => {
    const f = fieldPos(table, idx);
    if (!f || !inBounds(f, 4)) return null;
    const v = f + dv.getUint32(f, true);
    if (!inBounds(v, 4)) return null;
    const len = dv.getUint32(v, true);
    const base = v + 4;
    if (!inBounds(base, len * 4)) return null;
    return { base, len };
  };

  const readInt32Array = (vec) => {
    const out = new Array(vec.len);
    for (let i = 0; i < vec.len; i++) {
      out[i] = dv.getInt32(vec.base + i * 4, true);
    }
    return out;
  };

  const root = dv.getUint32(0, true);
  const subgraphs = readVector(root, 2);
  if (!subgraphs) return;

  for (let s = 0; s < subgraphs.len; s++) {
    const sgPtr = subgraphs.base + s * 4;
    const sg = sgPtr + dv.getUint32(sgPtr, true);
    const tensors = readVector(sg, 0);
    if (!tensors) continue;

    for (let t = 0; t < tensors.len; t++) {
      const tPtr = tensors.base + t * 4;
      const tensor = tPtr + dv.getUint32(tPtr, true);
      const shapeVec = readVector(tensor, 0);
      const sigVec = readVector(tensor, 7);
      if (!shapeVec || !sigVec || shapeVec.len < 2 || shapeVec.len !== sigVec.len) {
        continue;
      }

      const shape = readInt32Array(shapeVec);
      const sig = readInt32Array(sigVec);
      if (shape[0] !== 1 || sig[0] !== -1) continue;

      let tailMatches = true;
      for (let d = 1; d < shape.length; d++) {
        if (shape[d] !== sig[d]) {
          tailMatches = false;
          break;
        }
      }
      if (tailMatches) {
        dv.setInt32(sigVec.base, 1, true);
      }
    }
  }
}

async function initModel(modelBytes) {
  if (_model) return;
  if (_initPromise) return _initPromise;

  // Snapshot bytes synchronously before awaiting LiteRT module initialization.
  const bytesCopy = new Uint8Array(modelBytes);

  _initPromise = (async () => {
    const litert = await ensureLiteRt();
    freezeDynamicBatchDim(bytesCopy);
    const blob = new Blob([bytesCopy], { type: "application/octet-stream" });
    const blobUrl = URL.createObjectURL(blob);
    try {
      _model = await litert.loadAndCompile(blobUrl, { accelerator: "wasm" });
    } finally {
      URL.revokeObjectURL(blobUrl);
    }
  })().catch((err) => {
    _initPromise = null;
    throw err;
  });

  return _initPromise;
}

async function loadImageElement(imageUrl) {
  const img = new Image();
  img.crossOrigin = "anonymous";
  await new Promise((resolve, reject) => {
    img.onload = resolve;
    img.onerror = () => reject(new Error("Failed to load image for inference."));
    img.src = imageUrl;
  });
  if (typeof img.decode === "function") {
    try {
      await img.decode();
    } catch (_) {
      // Image already loaded via onload; safe to proceed on browsers where decode rejects decoded blob URLs.
    }
  }
  return img;
}

async function preprocessToFloat32NHWC(imageUrl) {
  const img = await loadImageElement(imageUrl);
  const canvas = document.createElement("canvas");
  canvas.width = 224;
  canvas.height = 224;
  const ctx = canvas.getContext("2d", { willReadFrequently: true });
  ctx.imageSmoothingEnabled = true;
  ctx.imageSmoothingQuality = "high";
  ctx.drawImage(img, 0, 0, 224, 224);

  const rgba = ctx.getImageData(0, 0, 224, 224).data;
  const float32Data = new Float32Array(224 * 224 * 3);
  let outIdx = 0;
  for (let i = 0; i < rgba.length; i += 4) {
    float32Data[outIdx++] = rgba[i];
    float32Data[outIdx++] = rgba[i + 1];
    float32Data[outIdx++] = rgba[i + 2];
  }
  return float32Data;
}

function safeDelete(obj) {
  if (obj && typeof obj.delete === "function") {
    try {
      obj.delete();
    } catch (_) {
      // Ignore double-dispose errors.
    }
  }
}

async function classifyImage(imageUrl) {
  if (!_model || !_litertModule) {
    throw new Error("LiteRT.js model is not initialized.");
  }

  const float32Data = await preprocessToFloat32NHWC(imageUrl);
  const inputTensor = new _litertModule.Tensor(float32Data, [1, 224, 224, 3]);
  let results = null;
  let primaryOutput = null;
  let wasmOutput = null;

  try {
    results = await _model.run(inputTensor);
    if (Array.isArray(results)) {
      primaryOutput = results[0];
    } else if (results && typeof results === "object") {
      if (results[0]) {
        primaryOutput = results[0];
      } else if (typeof results.toTypedArray === "function") {
        primaryOutput = results;
      } else {
        const values = Object.values(results);
        primaryOutput = values[0];
      }
    }
    if (!primaryOutput) {
      throw new Error("Model returned an empty output tensor.");
    }

    if (
      primaryOutput.acceleratorType &&
      primaryOutput.acceleratorType !== "wasm" &&
      typeof primaryOutput.moveTo === "function"
    ) {
      wasmOutput = await primaryOutput.moveTo("wasm");
    } else {
      wasmOutput = primaryOutput;
    }

    const typed = wasmOutput.toTypedArray();
    return new Float32Array(typed);
  } finally {
    if (wasmOutput && wasmOutput !== primaryOutput) {
      safeDelete(wasmOutput);
    }
    if (Array.isArray(results)) {
      for (const tensor of results) {
        safeDelete(tensor);
      }
    } else if (results && typeof results === "object") {
      if (typeof results.delete === "function") {
        safeDelete(results);
      } else {
        for (const tensor of Object.values(results)) {
          safeDelete(tensor);
        }
      }
    }
    safeDelete(inputTensor);
  }
}

function createBlobUrl(bytes, mimeType) {
  const blob = new Blob([new Uint8Array(bytes)], {
    type: mimeType || "image/jpeg",
  });
  return URL.createObjectURL(blob);
}

function revokeBlobUrl(url) {
  if (url && typeof url === "string" && url.startsWith("blob:")) {
    URL.revokeObjectURL(url);
  }
}

function openThumbDb() {
  if (_dbPromise) return _dbPromise;
  _dbPromise = new Promise((resolve, reject) => {
    const req = indexedDB.open(IDB_NAME, IDB_VERSION);
    req.onupgradeneeded = (event) => {
      const db = event.target.result;
      if (!db.objectStoreNames.contains(IDB_STORE)) {
        db.createObjectStore(IDB_STORE, { keyPath: "key" });
      }
    };
    req.onsuccess = () => {
      const db = req.result;
      db.onclose = () => {
        _dbPromise = null;
      };
      db.onversionchange = () => {
        db.close();
        _dbPromise = null;
      };
      resolve(db);
    };
    req.onblocked = () => {
      _dbPromise = null;
      reject(new Error("IndexedDB upgrade blocked by another tab."));
    };
    req.onerror = () => {
      _dbPromise = null;
      reject(req.error || new Error("Failed to open IndexedDB."));
    };
  });
  return _dbPromise;
}

async function compressImageToDataUrl(imageUrl) {
  const img = await loadImageElement(imageUrl);
  const srcW = img.naturalWidth || img.width || THUMB_MAX_DIM;
  const srcH = img.naturalHeight || img.height || THUMB_MAX_DIM;
  const scale = Math.min(1, THUMB_MAX_DIM / Math.max(srcW, srcH));
  const dstW = Math.max(1, Math.round(srcW * scale));
  const dstH = Math.max(1, Math.round(srcH * scale));

  const canvas = document.createElement("canvas");
  canvas.width = dstW;
  canvas.height = dstH;
  const ctx = canvas.getContext("2d");
  ctx.fillStyle = "#1C1A18";
  ctx.fillRect(0, 0, dstW, dstH);
  ctx.drawImage(img, 0, 0, dstW, dstH);

  return canvas.toDataURL("image/jpeg", THUMB_JPEG_QUALITY);
}

async function persistThumbnail(key, imageUrl) {
  const dataUrl = await compressImageToDataUrl(imageUrl);
  const bytes = new Blob([dataUrl]).size;
  const db = await openThumbDb();
  await new Promise((resolve, reject) => {
    const tx = db.transaction(IDB_STORE, "readwrite");
    tx.objectStore(IDB_STORE).put({ key, dataUrl, bytes });
    tx.oncomplete = resolve;
    tx.onerror = () => reject(tx.error || new Error("Failed to store thumbnail."));
    tx.onabort = () => reject(tx.error || new Error("Thumbnail write aborted."));
  });
  return bytes;
}

async function getThumbnail(key) {
  const db = await openThumbDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(IDB_STORE, "readonly");
    const req = tx.objectStore(IDB_STORE).get(key);
    req.onsuccess = () => resolve(req.result ? req.result.dataUrl : null);
    req.onerror = () => reject(req.error || new Error("Failed to read thumbnail."));
    tx.onerror = () => reject(tx.error || new Error("Thumbnail read transaction failed."));
    tx.onabort = () => reject(tx.error || new Error("Thumbnail read aborted."));
  });
}

async function deleteThumbnail(key) {
  const db = await openThumbDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(IDB_STORE, "readwrite");
    tx.objectStore(IDB_STORE).delete(key);
    tx.oncomplete = resolve;
    tx.onerror = () => reject(tx.error || new Error("Failed to delete thumbnail."));
    tx.onabort = () => reject(tx.error || new Error("Thumbnail delete aborted."));
  });
}

async function clearThumbnails() {
  const db = await openThumbDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(IDB_STORE, "readwrite");
    tx.objectStore(IDB_STORE).clear();
    tx.oncomplete = resolve;
    tx.onerror = () => reject(tx.error || new Error("Failed to clear thumbnails."));
    tx.onabort = () => reject(tx.error || new Error("Thumbnail clear aborted."));
  });
}

async function getThumbnailsTotalBytes() {
  const db = await openThumbDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(IDB_STORE, "readonly");
    const req = tx.objectStore(IDB_STORE).openCursor();
    let total = 0;
    req.onsuccess = (event) => {
      const cursor = event.target.result;
      if (cursor) {
        total += Number(cursor.value?.bytes) || 0;
        cursor.continue();
      } else {
        resolve(total);
      }
    };
    req.onerror = () =>
      reject(req.error || new Error("Failed to calculate thumbnail storage."));
    tx.onerror = () =>
      reject(tx.error || new Error("Thumbnail storage transaction failed."));
    tx.onabort = () =>
      reject(tx.error || new Error("Thumbnail storage read aborted."));
  });
}

window.TorcWeb = {
  initModel,
  classifyImage,
  createBlobUrl,
  revokeBlobUrl,
  persistThumbnail,
  getThumbnail,
  deleteThumbnail,
  clearThumbnails,
  getThumbnailsTotalBytes,
};

window.addEventListener("message", function (event) {
  // Only accept commands from the embedding portfolio parent frame (or same window during local testing).
  if (event.source !== window.parent && event.source !== window) return;
  if (event.data && event.data.type === "go-back") {
    const handled =
      typeof window.__torcOnBack === "function"
        ? Boolean(window.__torcOnBack())
        : false;
    // Fallback applies only before Flutter registers window.__torcOnBack; once
    // mounted, Dart intentionally returns true to keep the portfolio iframe pinned.
    if (!handled) {
      window.history.back();
    }
  }
});
