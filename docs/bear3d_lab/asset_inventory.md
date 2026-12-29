# 观察室资源清单

由 `art_src/bear3d_lab/inspect_assets.py` 生成。核心 GLB 只读，lab 贴图在 `assets/bear3d_lab/`。

身体包围盒、真实脚底（BareShoes / Shoes 最低点）和整体身高分开统计，不再把 Body 下缘当成脚底。

生成时间：2026-12-29 02:22 UTC

## 模型

| 文件 | 体积 | 三角面 | 顶点 | 材质 | 骨骼 |
| --- | ---: | ---: | ---: | --- | ---: |
| `assets/bear3d_core/yier.glb` | 3.08 MB | 76980 | 43987 | Plush, Cheeks, EarFur, InnerEar, Beads, Stitch, TailFur, Leather, Cotton | 15 |
| `assets/bear3d_core/bubu.glb` | 2.99 MB | 74364 | 42658 | Plush, Cheeks, EarFur, InnerEar, Beads, Stitch, TailFur, Leather, Cotton | 15 |
| `assets/bear3d_lab/export/bubu.glb` | 2.99 MB | 74364 | 42658 | Plush, Cheeks, EarFur, InnerEar, Beads, Stitch, TailFur, Leather, Cotton | 15 |
| `assets/bear3d_lab/export/yier.glb` | 3.08 MB | 76980 | 43987 | Plush, Cheeks, EarFur, InnerEar, Beads, Stitch, TailFur, Leather, Cotton | 15 |

## 分件

### assets/bear3d_core/yier.glb

| 分件 | 三角面 | 顶点 | 包围盒 (m) | 体积 | 表面 |
| --- | ---: | ---: | --- | ---: | --- |
| BarePants | 3264 | 1731 | 0.910 × 0.688 × 0.670 | 0.419 | Plush 3264 |
| BareShoes | 2176 | 1154 | 0.902 × 0.286 × 0.504 | 0.130 | Plush 2176 |
| BareTop | 2176 | 1154 | 1.400 × 0.632 × 0.386 | 0.342 | Plush 2176 |
| Belly | 1088 | 577 | 1.042 × 1.088 × 0.859 | 0.973 | Plush 1088 |
| Body | 25858 | 13364 | 2.183 × 2.538 × 1.865 | 10.334 | Cheeks 13862, EarFur 2828, InnerEar 240, Beads 4564, Stitch 4048, TailFur 316 |
| Pack | 7336 | 4328 | 1.059 × 0.618 × 1.036 | 0.679 | Leather 7336 |
| Pants | 5920 | 3432 | 0.928 × 0.541 × 0.602 | 0.302 | Cotton 5920 |
| Shoes | 7936 | 5949 | 0.955 × 0.216 × 0.604 | 0.125 | Cotton 3016, Plush 4920 |
| Top | 20138 | 11721 | 1.462 × 0.999 × 0.977 | 1.428 | Cotton 18018, Plush 2120 |
| Tucked | 1088 | 577 | 1.042 × 0.926 × 0.859 | 0.828 | Plush 1088 |

骨骼：Root, Spine, Head, HatAnchor, Tail, Seat, PackAnchor, ArmL, GripL, ArmR, GripR, LegL, KneeL, LegR, KneeR

缺失挂点：无

轴向：glTF Y-up，Body 最高点在 Y。检查结果：通过

身高：Body 高 2.538 m（Y min 0.328，不是脚底）；脚底 Y 0.000（BareShoes, Shoes）；头顶 Y 2.866；整体身高 2.866 m。

### assets/bear3d_core/bubu.glb

| 分件 | 三角面 | 顶点 | 包围盒 (m) | 体积 | 表面 |
| --- | ---: | ---: | --- | ---: | --- |
| BarePants | 3264 | 1731 | 0.976 × 0.709 × 0.722 | 0.500 | Plush 3264 |
| BareShoes | 2176 | 1154 | 0.968 × 0.295 × 0.533 | 0.152 | Plush 2176 |
| BareTop | 2176 | 1154 | 1.503 × 0.651 × 0.422 | 0.412 | Plush 2176 |
| Belly | 1088 | 577 | 1.118 × 1.121 × 0.940 | 1.177 | Plush 1088 |
| Body | 23242 | 12035 | 2.309 × 2.614 × 1.906 | 11.506 | Cheeks 13862, EarFur 2828, InnerEar 240, Beads 4564, Stitch 1432, TailFur 316 |
| Pack | 7336 | 4328 | 1.137 × 0.637 × 1.123 | 0.812 | Leather 7336 |
| Pants | 5920 | 3432 | 0.996 × 0.558 × 0.647 | 0.359 | Cotton 5920 |
| Shoes | 7936 | 5949 | 1.025 × 0.223 × 0.639 | 0.146 | Cotton 3016, Plush 4920 |
| Top | 20138 | 11721 | 1.569 × 1.029 × 1.064 | 1.718 | Cotton 18018, Plush 2120 |
| Tucked | 1088 | 577 | 1.118 × 0.954 × 0.940 | 1.002 | Plush 1088 |

骨骼：Root, Spine, Head, HatAnchor, Tail, Seat, PackAnchor, ArmL, GripL, ArmR, GripR, LegL, KneeL, LegR, KneeR

缺失挂点：无

轴向：glTF Y-up，Body 最高点在 Y。检查结果：通过

身高：Body 高 2.614 m（Y min 0.338，不是脚底）；脚底 Y 0.000（BareShoes, Shoes）；头顶 Y 2.952；整体身高 2.952 m。

### assets/bear3d_lab/export/bubu.glb

| 分件 | 三角面 | 顶点 | 包围盒 (m) | 体积 | 表面 |
| --- | ---: | ---: | --- | ---: | --- |
| BarePants | 3264 | 1731 | 0.976 × 0.709 × 0.722 | 0.500 | Plush 3264 |
| BareShoes | 2176 | 1154 | 0.968 × 0.295 × 0.533 | 0.152 | Plush 2176 |
| BareTop | 2176 | 1154 | 1.503 × 0.651 × 0.422 | 0.412 | Plush 2176 |
| Belly | 1088 | 577 | 1.118 × 1.121 × 0.940 | 1.177 | Plush 1088 |
| Body | 23242 | 12035 | 2.309 × 2.614 × 1.906 | 11.506 | Cheeks 13862, EarFur 2828, InnerEar 240, Beads 4564, Stitch 1432, TailFur 316 |
| Pack | 7336 | 4328 | 1.137 × 0.637 × 1.123 | 0.812 | Leather 7336 |
| Pants | 5920 | 3432 | 0.996 × 0.558 × 0.647 | 0.359 | Cotton 5920 |
| Shoes | 7936 | 5949 | 1.025 × 0.223 × 0.639 | 0.146 | Cotton 3016, Plush 4920 |
| Top | 20138 | 11721 | 1.569 × 1.029 × 1.064 | 1.718 | Cotton 18018, Plush 2120 |
| Tucked | 1088 | 577 | 1.118 × 0.954 × 0.940 | 1.002 | Plush 1088 |

骨骼：Root, Spine, Head, HatAnchor, Tail, Seat, PackAnchor, ArmL, GripL, ArmR, GripR, LegL, KneeL, LegR, KneeR

缺失挂点：无

轴向：glTF Y-up，Body 最高点在 Y。检查结果：通过

身高：Body 高 2.614 m（Y min 0.338，不是脚底）；脚底 Y 0.000（BareShoes, Shoes）；头顶 Y 2.952；整体身高 2.952 m。

### assets/bear3d_lab/export/yier.glb

| 分件 | 三角面 | 顶点 | 包围盒 (m) | 体积 | 表面 |
| --- | ---: | ---: | --- | ---: | --- |
| BarePants | 3264 | 1731 | 0.910 × 0.688 × 0.670 | 0.419 | Plush 3264 |
| BareShoes | 2176 | 1154 | 0.902 × 0.286 × 0.504 | 0.130 | Plush 2176 |
| BareTop | 2176 | 1154 | 1.400 × 0.632 × 0.386 | 0.342 | Plush 2176 |
| Belly | 1088 | 577 | 1.042 × 1.088 × 0.859 | 0.973 | Plush 1088 |
| Body | 25858 | 13364 | 2.183 × 2.538 × 1.865 | 10.334 | Cheeks 13862, EarFur 2828, InnerEar 240, Beads 4564, Stitch 4048, TailFur 316 |
| Pack | 7336 | 4328 | 1.059 × 0.618 × 1.036 | 0.679 | Leather 7336 |
| Pants | 5920 | 3432 | 0.928 × 0.541 × 0.602 | 0.302 | Cotton 5920 |
| Shoes | 7936 | 5949 | 0.955 × 0.216 × 0.604 | 0.125 | Cotton 3016, Plush 4920 |
| Top | 20138 | 11721 | 1.462 × 0.999 × 0.977 | 1.428 | Cotton 18018, Plush 2120 |
| Tucked | 1088 | 577 | 1.042 × 0.926 × 0.859 | 0.828 | Plush 1088 |

骨骼：Root, Spine, Head, HatAnchor, Tail, Seat, PackAnchor, ArmL, GripL, ArmR, GripR, LegL, KneeL, LegR, KneeR

缺失挂点：无

轴向：glTF Y-up，Body 最高点在 Y。检查结果：通过

身高：Body 高 2.538 m（Y min 0.328，不是脚底）；脚底 Y 0.000（BareShoes, Shoes）；头顶 Y 2.866；整体身高 2.866 m。

## 贴图

| 文件 | 体积 | 尺寸 | 色型 |
| --- | ---: | --- | ---: |
| `assets/bear3d_core/nap.png` | 3.92 MB | 2048 × 1024 | 6 |
| `assets/bear3d_core/nap_ear.png` | 265.9 KB | 512 × 256 | 6 |
| `assets/bear3d_core/nap_inner.png` | 134.4 KB | 256 × 256 | 6 |
| `assets/bear3d_core/nap_paw.png` | 253.7 KB | 512 × 256 | 6 |
| `assets/bear3d_core/nap_tail.png` | 263.2 KB | 512 × 256 | 6 |
| `assets/bear3d_lab/nap_1024.png` | 1.18 MB | 1024 × 512 | 6 |
| `assets/bear3d_lab/nap_2048.png` | 3.92 MB | 2048 × 1024 | 6 |
| `assets/bear3d_lab/nap_512.png` | 342.4 KB | 512 × 256 | 6 |
| `assets/bear3d_lab/nap_cotton.png` | 165.7 KB | 512 × 512 | 6 |
| `assets/bear3d_lab/nap_ears.png` | 203.7 KB | 512 × 512 | 6 |
| `assets/bear3d_lab/nap_leather.png` | 189.1 KB | 512 × 512 | 6 |
| `assets/bear3d_lab/nap_paws.png` | 114.0 KB | 512 × 512 | 6 |
| `assets/bear3d_lab/nap_tail.png` | 77.0 KB | 512 × 512 | 6 |
| `assets/bear3d_lab/stars.png` | 12.6 KB | 512 × 512 | 6 |

## 比例

- `assets/bear3d_core/yier.glb` Body 高 2.538 m，Body Y min 0.328，脚底 Y 0.000，整体身高 2.866 m
- `assets/bear3d_core/bubu.glb` Body 高 2.614 m，Body Y min 0.338，脚底 Y 0.000，整体身高 2.952 m
- `assets/bear3d_lab/export/bubu.glb` Body 高 2.614 m，Body Y min 0.338，脚底 Y 0.000，整体身高 2.952 m
- `assets/bear3d_lab/export/yier.glb` Body 高 2.538 m，Body Y min 0.328，脚底 Y 0.000，整体身高 2.866 m

## 检查结果

全部必要模型、Body、BareShoes、必要贴图和 15 根骨骼均存在。

