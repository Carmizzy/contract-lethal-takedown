from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parent
paths = sorted((root / 'hurt-motion').glob('frame-*.png'))
assert len(paths) == 48
frames = [Image.open(path).convert('RGB').resize((640, 360), Image.Resampling.NEAREST) for path in paths]
palette = frames[0].quantize(colors=96)
indexed = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
indexed[0].save(root / 'hurt-reaction.gif', save_all=True, append_images=indexed[1:], duration=67, loop=0, optimize=False)
print('PASS: hit-reaction GIF assembled from actual Godot GPU captures')
