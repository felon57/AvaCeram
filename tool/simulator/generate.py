"""Builds simulator surface masks + the Dart scene file from scenes.json.

Usage (from repo root):  python3 tool/simulator/generate.py
Needs: pip install pillow numpy scipy
Outputs: assets/simulator/masks/<scene>-<surface>.png
         lib/features/simulator/models/simulator_scene.dart
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SPEC = json.loads((Path(__file__).parent / "scenes.json").read_text(encoding="utf-8"))
MASK_DIR = ROOT / "assets/simulator/masks"

# Pixel "looks like the original surface" thresholds.
LUM_RATIO = (0.45, 1.10)   # shadows allowed, brighter objects (white ceramic) rejected
CHROMA_MAX = 0.035          # distance in normalized rgb (r,g,b)/(r+g+b)


def shape_mask(shape, w, h):
    im = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(im)
    if isinstance(shape, dict):
        cx, cy, rx, ry = shape["ellipse"]
        d.ellipse([(cx - rx) * w, (cy - ry) * h, (cx + rx) * w, (cy + ry) * h], fill=255)
    elif isinstance(shape[0], (int, float)):
        x0, y0, x1, y1 = shape
        d.rectangle([x0 * w, y0 * h, x1 * w, y1 * h], fill=255)
    else:
        d.polygon([(x * w, y * h) for x, y in shape], fill=255)
    return np.array(im) > 0


def union(shapes, w, h):
    m = np.zeros((h, w), bool)
    for s in shapes:
        m |= shape_mask(s, w, h)
    return m


def build_mask(img, surf):
    h, w, _ = img.shape
    visible = union(surf["visible"], w, h)
    hard = union(surf["hard"], w, h)
    soft = union(surf["soft"], w, h)

    # Local reference colour of the surface (normalized convolution), so
    # lighting gradients across the wall don't break the comparison.
    ref_area = (visible & ~hard & ~soft).astype(float)
    sigma = 0.03 * w
    weight = ndimage.gaussian_filter(ref_area, sigma) + 1e-6
    ref = np.stack([ndimage.gaussian_filter(img[..., c] * ref_area, sigma) / weight for c in range(3)], -1)

    lum = img.sum(-1) + 1e-6
    ref_lum = ref.sum(-1) + 1e-6
    ratio = lum / ref_lum
    chroma = np.linalg.norm(img / lum[..., None] - ref / ref_lum[..., None], axis=-1)
    surface_like = (ratio > LUM_RATIO[0]) & (ratio < surf.get("lumMax", LUM_RATIO[1])) & (chroma < CHROMA_MAX)
    # Remove speckle: tiny islands either way.
    surface_like = ndimage.binary_opening(surface_like, iterations=1)
    surface_like = ndimage.binary_closing(surface_like, iterations=2)

    mask = visible & ~hard & (~soft | surface_like)
    alpha = ndimage.gaussian_filter(mask.astype(float), 0.8)  # soft 1px edge
    return (np.clip(alpha, 0, 1) * 255).astype(np.uint8)


def dart_points(pts):
    return "[" + ", ".join(f"Offset({x}, {y})" for x, y in pts) + "]"


def main():
    MASK_DIR.mkdir(parents=True, exist_ok=True)
    blocks = {}
    for env, scenes in SPEC.items():
        if env.startswith("_"):
            continue
        out = []
        for sc in scenes:
            src = Image.open(ROOT / sc["image"]).convert("RGB")
            img = np.asarray(src, dtype=float)
            surfs = []
            for s in sc["surfaces"]:
                name = f"{sc['id']}-{s['id']}.png"
                a = build_mask(img, s)
                Image.merge("LA", (Image.new("L", (a.shape[1], a.shape[0]), 255), Image.fromarray(a, "L"))).save(MASK_DIR / name, optimize=True)
                surfs.append(
                    f"""        SimulatorSurface(
          id: '{s['id']}',
          label: '{s['label']}',
          polygons: [{dart_points(s['quad'])}],
          maskAsset: 'assets/simulator/masks/{name}',
        ),""")
                print("mask", name)
            out.append(
                f"""    SimulatorScene(
      id: '{sc['id']}',
      environment: SimulatorEnvironment.{env},
      imageAsset: '{sc['image']}',
      aspectRatio: {src.width} / {src.height},
      referenceRoomWidthCm: {float(sc["roomWidthCm"])},
      surfaces: [
{chr(10).join(surfs)}
      ],
    ),""")
        blocks[env] = "\n".join(out)

    dart = (Path(__file__).parent / "simulator_scene.dart.tmpl").read_text(encoding="utf-8")
    dart = dart.replace("/*BATHROOM*/", blocks["bathroom"]).replace("/*BACKSPLASH*/", blocks["backsplash"])
    (ROOT / "lib/features/simulator/models/simulator_scene.dart").write_text(dart, encoding="utf-8")
    print("wrote simulator_scene.dart")


if __name__ == "__main__":
    main()
