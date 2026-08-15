# GLMQuotaBar

macOS 菜单栏应用，实时显示智谱 GLM Coding Plan 的额度使用情况。菜单栏图标直接展示当前 5 小时窗口的用量百分比，点击查看周限额、重置时间等详情。

## 功能

- 菜单栏图标实时显示 5 小时窗口用量百分比
- 详情面板展示：
  - Token 额度（5 小时窗口）+ 重置时间
  - Token 额度（周限额）+ 重置时间
- 用量预警：≥70% 橙色、≥90% 红色
- 定时自动刷新，间隔可选 1 / 5 / 10 / 30 / 60 分钟
- API Key 仅保存在本机 Keychain，不做任何上传

## 系统要求

- macOS 13 Ventura 或更高版本
- 一个订阅中的智谱 GLM Coding Plan（国内版）

## 安装

### 方式一：下载编译好的应用（推荐）

1. 前往 [Releases](../../releases) 下载 `GLMQuotaBar.app`（zip 解压）
2. 将 `GLMQuotaBar.app` 拖入「应用程序」文件夹
3. **首次打开**：因应用未做商业签名，双击会被 macOS 拦截，请任选其一放行：
   - 在 Finder 中**右键点击 → 打开 → 再点「打开」**
   - 或到 系统设置 → 隐私与安全性 → 点「仍要打开」

### 方式二：从源码构建

需要 Xcode 或 Command Line Tools（`xcode-select -install`）：

```bash
git clone https://github.com/banzheshenghuo/GLMQuotaBar.git
cd GLMQuotaBar
./build-app.sh
open GLMQuotaBar.app
```

本机编译本机运行，无需处理签名问题。

## 配置

1. 启动后菜单栏出现「GLM ⚠︎」图标，点击 →「设置」
2. 粘贴你的智谱 API Key（即 Claude Code 中配置的 `ANTHROPIC_AUTH_TOKEN`，可在[智谱开放平台](https://open.bigmodel.cn)获取）
3. 点击「保存」，额度数据会立即拉取

## 说明

- 额度数据来自智谱开放平台的监控接口（`/api/monitor/usage/quota/limit`），与官方 `glm-plan-usage` 插件使用同一接口。该接口暂无正式文档，若智谱调整接口，本项目会跟进适配。
- 仅支持国内版（open.bigmodel.cn），暂不支持国际版（z.ai）。

## License

MIT
