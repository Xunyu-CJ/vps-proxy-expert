# AGENTS.md

## 项目定位

本仓库用于沉淀“个人代理 VPS 一键搭建”流程。
- 购买与筛选境外 VPS
- 部署 `sing-box + VLESS Reality`
- 生成 FlClash / Mihomo 客户端配置
- 验收 Google、YouTube、GitHub、Claude、ChatGPT 等站点连通性
- 记录排障与安全加固步骤

本项目仅用于个人学习、网络工程实践和合法访问自有或被允许访问的网络服务。文档与脚本必须避免鼓励滥用、攻击、批量注册、绕过付费限制或违反目标服务条款。

## 目录约定

- 根目录只放项目说明、许可证、配置文件和入口文档。
- `skills/` 放可安装到 Codex / Claude Code 的 skill 包。
- `scripts/` 放仓库级辅助脚本。
- `docs/` 放复盘、设计说明、发布方案和补充文档。
- `reports/` 放测速结果、验收报告、导出报告。
- `_sandbox/` 放临时实验、敏感草稿、一次性测试数据，默认不提交。

## Skill 约定

- 每个 skill 使用独立目录：`skills/<skill-name>/`。
- Skill 必须包含 `SKILL.md`，可包含 `scripts/`、`references/`、`assets/`。
- Skill 本体不放 README；用户说明放仓库根目录 `README.md`。
- `SKILL.md` 保持精炼，只写智能体执行流程；长模板、命令和排障细节放 `references/`。
- 脚本必须支持重复执行或清楚提示不可重复执行的步骤。

## 安全规则

禁止提交以下内容：

- SSH 密码、root 密码、API token、付款信息
- Reality `PrivateKey`
- 完整可用的个人节点配置
- `proxy-setup-info.txt`
- `.proxy-keys.txt`
- 用户真实 IP、账号邮箱、付款截图等个人信息

客户端配置示例必须使用占位符，例如 `<VPS_IP>`、`<UUID>`、`<PUBLIC_KEY>`。

## 命名规则

- 文件夹使用 lowercase kebab-case。
- 日期文档使用 `YYYY-MM-DD-topic.md`。
- 脚本命名要表达用途，例如 `test-vultr-regions.ps1`。
- 避免 `test`、`new`、`final`、`misc` 这类模糊名称。

## 验证要求

修改后尽量运行最小验证：

- Markdown / YAML 文件至少检查是否能正常读取。
- PowerShell 脚本至少做语法解析。
- Skill 至少检查 frontmatter 包含 `name` 和 `description`。
- 不运行会改动真实 VPS 的脚本，除非用户明确要求。

## Git 规则

- commit message 使用英文。
- 未经用户明确要求，不执行 `git push`。
- 不提交 `_sandbox/`、真实密钥、真实配置和测速临时产物。

