# Walnut scan

The workbench uses Jenelle van Heerden’s [Black Walnut Veneer 02](https://polyhaven.com/a/black_walnut_veneer_02) from [Poly Haven, CC0](https://polyhaven.com/license). The only downloaded component is the diffuse channel at 1K. The workbench model, surface shading and tools are original. Rebuild the WebP from the repository root with ImageMagick.

```sh
curl -fsSL 'https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/black_walnut_veneer_02/black_walnut_veneer_02_diff_1k.jpg' | convert jpg:- -quality 89 public/watch/bench-walnut.webp
```
