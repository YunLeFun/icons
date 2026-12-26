# App 原稿与平台资源

`YunLeFun/icons` 同时管理两类来源：

| 类型 | 规范来源 | 消费方式 |
| --- | --- | --- |
| SVG 主体与完整图标 | `packages/icons/svg` + `metadata.json` | `@yunlefun/icons`、Iconify、UnoCSS |
| PNG 插画与 Apple `.icon` 原稿 | `assets/apps/<product>/<version>` + `manifest.json` | 显式同步固定版本，在应用内导出平台资源 |

完整插画保留原始文件格式。原生资源清单不参与 SVG 构建，也不作为 Iconify 图标名称发布。

`assets/apps` 下的 PNG 使用 Git LFS 存储；同步前在中心仓库 checkout 中执行 `git lfs install` 并 `git lfs pull`，否则清单哈希校验会失败。

## 小云 Bot v1

小云 Bot 的透明蓝云标记为 `ylf:bot-mark`，白云配蓝色渐变底板的方形图标为 `ylf:bot-app-icon`。这两个名称与开源机器人框架的 `el-bot` 图标分开维护。

`assets/apps/bot/v1` 保存两份原始 SVG、图标许可、分层 `AppIcon.icon` 与 SHA-256 清单，对应 [YunLeFun/bot 的品牌资源](https://github.com/YunLeFun/bot/tree/main/assets/brand)。iOS 与 macOS 共用主色 `#0A84FF`，深色外观下云朵为 `#54C7FF`。静态图标的底板从顶部 `#24C6FF` 渐变到底部 `#007AFF`。

## 暴力电驴 v2

当前归档包含珊瑚红电驴、金色闪电和青色速度线的原图、1024 px 方形主图、生成提示词，以及单图层 Icon Composer 项目。原稿位于 `assets/apps/dayun-kicker/v2`，来源为 `YunLeFun/dayun-kicker` 中已确认的图标设计。

在游戏仓库运行：

```sh
pnpm icons:sync --source /path/to/YunLeFun/icons
pnpm icons:check
pnpm icons:export
```

同步会验证清单与 SHA-256，再更新游戏内的原稿副本；导出使用游戏内的固定副本。普通构建和 CI 不依赖中心仓库的 checkout。`icons:export` 需要安装 Xcode 26 或更新版本的 macOS；Windows / Linux 直接消费已保存的平台产物。

中心原稿统一管理视觉与 Composer 设置，消费项目保存 ICNS、Dock PNG、iOS Asset Catalog 与 Web 图标。版本变更时一起更新清单、副本和导出产物，以便定位发布所使用的原稿。

## 云生 v4

云生采用晴空蓝底板、白云与明黄星星，接触处加入浅蓝柔影。完整应用图标和独立 Logo 已进入目录，可搜索「云生」「yunsheng」「life」：

| 用途 | Iconify | UnoCSS |
| --- | --- | --- |
| 轻阴影应用图标 | `ylf:life-app-icon` | `i-ylf-life-app-icon` |
| 平面独立 Logo | `ylf:life-mark` | `i-ylf-life-mark` |

<div style="display:flex;gap:32px;align-items:center;margin:24px 0">
  <span class="i-ylf-life-app-icon" style="font-size:96px" role="img" aria-label="云生轻阴影应用图标" />
  <span class="i-ylf-life-mark" style="font-size:96px" role="img" aria-label="云生平面独立 Logo" />
</div>

中心原稿位于 `assets/apps/life/v4`，包含 1024 px 静态 PNG、可编辑 SVG、`currentColor` 单色版、分层 `.icon` 项目和 SHA-256 清单。单色版随原稿保存，不扩展集合的 `mark` / `app-icon` 两种变体。

消费仓库为 `YunYouJun/life`。清单中的 `AppIcon.icon/` 对应消费仓库的 `apple/Life/Resources/AppIcon.icon/`，其余生产输入对应 `assets/brand/`；两边保留相同的 `manifest.json`。iOS、Android 和 Web 消费已导出的本地资源。

## 云匣 v1

云匣是 macOS 素材托管应用，图标为晴空蓝渐变底板上的白色匣子，匣身镂空品牌 ▲●：

| 用途 | Iconify | UnoCSS |
| --- | --- | --- |
| 应用图标 | `ylf:yunbox-app-icon` | `i-ylf-yunbox-app-icon` |
| 平面独立 Logo | `ylf:yunbox-mark` | `i-ylf-yunbox-mark` |

中心原稿位于 `assets/apps/yunbox/v1`，包含两份 SVG、分层 `YunBox.icon` 项目和 SHA-256 清单。`.icon` 只用矢量图层：背景是线性渐变填充，前景为匣盖、匣身两层，深色、Clear 与着色外观交给系统生成。

消费仓库为 `YunLeFun/yunbox`，清单中的文件全部对应 `assets/brand/`，两边保留相同的 `manifest.json`。应用打包时用 `actool` 编译 `.icon`，并保留由 SVG 渲染的 ICNS 作为旧系统兜底。

## Augma v2

透明标志使用 `ylf:augma-mark`，带深蓝渐变底板的应用图标使用 `ylf:augma-app-icon`。iOS 和 macOS 共用 `assets/apps/augma/v2/Augma.icon`，可在 Icon Composer 中分别编辑冰白色 A 和青橙断环。

在 `YunYouJun/augma` 运行 `pnpm icons:check --source /path/to/YunLeFun/icons`，校验 `assets/brand` 与归档清单及各图层的 SHA-256 是否一致。

## 添加产品

在 `assets/apps` 建立产品 / 版本目录，记录文件 SHA-256、生成或设计来源、消费者及导出方式。提供可编辑的 SVG 前景后，再按照[贡献图标](contributing.md)接入 SVG 集合，保持显式的 `-mark` / `-app-icon` 变体。

未来 GZA /《广州行动》的主图标在品牌切换阶段另行确认；本归档中的 v2 继续对应《暴力电驴》。
