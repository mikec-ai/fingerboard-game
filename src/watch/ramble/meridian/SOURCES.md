# Lunar surface

Credit to [NASA's Scientific Visualization Studio](https://svs.gsfc.nasa.gov/4720/) for the CGI Moon Kit, visualization by Ernie Wright. The two local textures are derived from Lunar Reconnaissance Orbiter data. The shader adds blue illumination and exaggerates the relief. This interpretation is for the game.

- [LROC](https://svs.gsfc.nasa.gov/vis/a000000/a004700/a004720/lroc_color_poles_1k.jpg) is the 2019 color mosaic, unchanged.
- [LOLA](https://svs.gsfc.nasa.gov/vis/a000000/a004700/a004720/ldem_16_uint.tif) is the elevation dataset, reduced and packed as a grayscale WebP for the shader.

Repack from this directory with ImageMagick.

```sh
base=https://svs.gsfc.nasa.gov/vis/a000000/a004700/a004720
curl -fsSL "$base/lroc_color_poles_1k.jpg" -o lroc.jpg
curl -fsSL "$base/ldem_16_uint.tif" | convert tif:- -resize 1024x512 -quality 92 lola.webp
```
