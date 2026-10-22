# Augma · 环形 HUD 字母 A v1

白色字母 A 外围是一圈环形 HUD：青色细环加上两段相对的圆头橙色弧，每段占一周的 14%。造型取自 Augma macOS 演示中的原生 `AugmaRing` 组件（`apps/mac/Sources/AugmaDesktopDemo/AugmaStyle.swift`），对应项目从《刀剑神域：序列之争》提炼出的环形状态元素，不使用作品本身的标志或画面。配色沿用 `YunYouJun/augma` 的设计令牌：深蓝渐变 `#34485B → #131E29`、云白 `#FFFFFF`、HUD 橙 `#F28C12`（`--agm-highlight`），以及深色青 `#67C8DA`（`--agm-cyan` 深色值）。平面 Logo 用于浅色背景，字母改用正文深蓝 `#263442`，细环改用浅色青 `#258CA4`。使用 64 × 64 参考网格：环心 `32, 32`，中线半径 24，细环宽 1.4，橙弧宽 3.2；字母占 `17.8..46.2 × 18.5..45.5`。

| 文件 | 用途 |
| --- | --- |
| `augma-app-icon.svg` | 无遮罩的方形应用图标，渐变底板 + 细环 + 白色字母 + 橙弧 |
| `augma-mark.svg` | 深蓝字母、青色细环与橙弧组成的透明平面 Logo |
| `Augma.icon` | macOS 26 Icon Composer 分层项目 |
| `manifest.json` | 生产输入的 SHA-256 清单 |

`Augma.icon` 从前到后分为三组：橙弧 `arcs.svg`、字母 `letter.svg`、细环 `ring.svg`，各自带 50% 中性投影，因此橙弧浮在最前，细环贴近底板。图层 SVG 为 1024 px 画布、`viewBox="0 0 64 64"`，几何与 `augma-app-icon.svg` 完全一致；背景是自上而下的线性渐变填充。三组都关闭半透明，保留默认外观中的纯白字母与饱和的橙、青两色。

系统生成的深色外观会用底板的深蓝给白色图层着色，字母在黑色底板上几乎消失，因此 `letter` 图层为深色外观单独指定了 `#EDF4FA` 填充（Augma 深色正文色）。Clear 与着色外观交给系统生成。全部为矢量，无需 PNG。

只声明 macOS 平台。可用 Icon Composer 自带的 `ictool` 预览各外观（Xcode 27 的 `xcrun ictool` 已不能导出图片）：

```sh
"/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool" Augma.icon --export-image --output-file "$PWD/dark.png" --platform macOS --rendition Dark --width 1024 --height 1024 --scale 1
```

SVG 集合提供 `ylf:augma-app-icon` 和 `ylf:augma-mark`（经 SVGO 优化，路径写法不同、几何相同）。

消费仓库 `YunYouJun/augma` 将清单中的全部文件同步到 `assets/brand/`，并保存同一份 `manifest.json`。`script/build_and_run.sh` 用 `actool` 把 `Augma.icon` 编译为 `Assets.car` 并写入 `CFBundleIconName`；macOS 15 使用的兜底 `AppIcon.icns` 由 `augma-app-icon.svg` 按 Apple 1024 px 模板（824 px 主体、185 px 圆角）渲染。
