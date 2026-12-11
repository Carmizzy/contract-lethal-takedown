from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parent
paths = sorted((root / 'retro-motion').glob('frame-*.png'))
assert len(paths) == 64
frames = [Image.open(path).convert('RGB').resize((640, 360), Image.Resampling.NEAREST) for path in paths]
palette = frames[0].quantize(colors=96)
indexed = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
indexed[0].save(root / 'retro-gameplay.gif', save_all=True, append_images=indexed[1:], duration=67, loop=0, optimize=False)
print('PASS: generated 64-frame GIF from actual Godot motion captures')
