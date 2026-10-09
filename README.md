# AI 小说完整生产 · AINovelProduction

中文首页 | [English](README.en.md)

## 当前使用入口（2026-10-09）

最新技能为 **guided-novel-20261009-v3**：先了解用户想写什么，再逐步讨论世界观、人物、母纲、卷纲、细纲、正文与优化；按当前阶段和具体问题选权，不套固定权重包。

- 先读[最新技能入口](Skills/Codex/SkillHub/src/SKILL.md)，按其中引用进入需求引导和阶段选权。
- 完整[规则库](规则库/README.md)和独立[权重库](权重库/README.md)已放在仓库根目录。规则库中的 weights 保留用于相对引用，独立权重库与其同版本；旧 RuleLibrary 路径保留兼容。
- 最新下载：[Codex 插件](packages/ainovel-production-personal-plugin-guided-novel-20261009-v3.zip)、[标准技能](packages/ainovel-production-skillhub-guided-novel-20261009-v3.zip)、[扣子技能](packages/ainovel-production-coze-guided-novel-20261009-v3.zip)。同一用途选一种形态，不重复安装。
- 下方 releases/v1.0.0 中的技能 ZIP 是旧基线包，不含本次 v3 交互更新。规则基线仍为 1.0.0-dev；上传不代表正式稳定发行、安装成功或扣子实机验收。

WorkBuddy 或其他能读取仓库文件的 AI 可直接使用：

> 请先完整读取本仓库 Skills/Codex/SkillHub/src/SKILL.md，并按其中相对引用读取需求引导、阶段选权和任务路由。完整规则从规则库/README.md进入，权重从权重库/README.md进入，采用前完整读取相关卡片。先了解我想写什么和已有材料，每轮只问关键缺口，逐步引导；没有授权不改正文，不覆盖原稿。无法访问文件时明确说明，不假称已读取。

检索补充：交互式小说创作、世界观构建、分阶段选权、WorkBuddy、guided novel writing、interactive story development、stage-aware weight selection。

面向中文小说创作的规则库与 AI 技能包，覆盖全文母纲、卷纲、细纲、正文生成、语言润色、连续性复核与作者交付。英文定位：**AI novel writing workflow, fiction outlining, chapter planning, prose generation, manuscript revision and continuity review**。

这不是小说成品，也不是已完成的桌面应用。仓库提供可阅读的规则、模板、数据合同、辅助工具和技能分发包，创作执行仍需要支持相关文件与技能的 AI 环境以及作者参与。

## 能做什么

- 从人物与世界设定推进到全文母纲、年表、跨卷台账、卷纲和工作单元细纲。
- 按场景生产正文，检查人物知情、行为因果、时间地点与前后文承接。
- 处理中文口语、对白声纹、叙述节奏和去 AI 腔；规则不应机械删掉正常文学意象、停顿或人物缺点。
- 将工作单元 W 重组为正式章 C，独立检查章节边界、密度与全卷连续性。
- 保留作者原稿，以独立候选、修改记录和版本指纹支持复读、修改与最终版本选择。

## 快速开始

1. 从[最新技能入口](Skills/Codex/SkillHub/src/SKILL.md)开始，再按阶段读取规则、权重和模板；纯创意讨论不要求先建工程。
2. 使用 Codex 时，阅读[安装说明](Skills/Codex/INSTALL.md)，选择 PersonalPlugin 或 SkillHub 形态；使用扣子时，阅读[扣子说明](Skills/Coze/INSTALL.md)。不要同时安装同一产品的重复形态。
3. 在本仓库之外建立自己的小说项目，给出题材、目标、创作边界与作者裁决；不要直接修改生成式规则快照。
4. 先确认母纲，再确认卷纲、细纲并授权正文生产；卷终由作者复读、修改并选择最终版本。

可向 AI 提供这样的任务说明：

> 请先读本仓库 Skills/Codex/SkillHub/src/SKILL.md。我想写一本小说，请先了解我的想法和已有材料，再逐步引导设定与纲线。先讨论，不自动建立项目或写正文；不要覆盖我的原稿。

## 可直接复制的任务提示词

提示词用于说明任务，不能替代规则全文。先把本仓库文件提供给 AI，或安装对应技能；只发送仓库名称不能保证 AI 已读取文件。将方括号内容替换为自己的要求。

### 新书设定与全文大纲／母纲

> 使用 AINovelProduction（AI 小说完整生产）规则库。我的题材是[题材]，目标读者是[读者]，核心创意是[创意]，希望的风格是[风格]。从 RuleLibrary/README.md 开始，先核对当前规则和授权，再建立独立项目。请协助完善人物、世界设定和全文母纲，标出需要我裁决的创作方向。此次停在母纲候选，不生成卷纲、细纲或正文；不得覆盖任何已有作者文件。

### 已有小说的卷纲与细纲

> 使用 AINovelProduction 继续[小说项目]。先读取项目现行入口、已确认母纲、人物和连续性台账，确认当前卷及上一卷终态。此次只制作第[卷号]卷卷纲，核对因果、人物知情、伏笔和跨卷承接后交我确认。我确认卷纲并明确要求细纲后，才进入整卷及逐工作单元细纲；我未授权正文生产前，不写正文。

### 细纲确认后的正文生成

> 使用 AINovelProduction，从[项目入口]恢复第[卷号]卷。母纲、卷纲和细纲已由我确认，本次授权范围是[工作单元或章范围]。先核对实际文件、版本和授权记录，再按现行规则逐场生产、独立复核、修复并回写连续性。工作单元与重组正式章必须分别核验，不继承通过结论；遇到方向裁决、作者门禁或我的暂停指令时停止。不要把草稿、文件齐全或机械校验冒充文学验收。

### 已有章节润色与去 AI 腔

> 使用 AINovelProduction 复核并润色[章节范围]。保护作者原稿，输出独立候选；保持人物动机、事实、叙事视角和个人风格。先读相关细纲、人物资料和前后章节，再处理中文自然度、对白声纹、信息与动作承接、解释过多和去 AI 腔问题。不要机械替换词语，也不要删掉有功能的意象、停顿或人物缺点。列出实际修改、保留理由及未解决问题，最终版本由我复读选择。

## 项目名称与检索关键词

中文可按这些用途识别本项目：**AI 写小说、AI 小说生成、中文小说写作、全文大纲、全文母纲、卷纲、细纲、章节规划、正文生成、小说润色、去 AI 腔、人物声纹、伏笔管理、跨卷连续性、小说审核、写作规则库、Codex 技能、扣子技能**。

English: **AI novel writing, fiction writing workflow, novel outline, story outline, volume outline, chapter outline, scene planning, prose generation, manuscript editing, fiction revision, dialogue, character voice, continuity checking, writing prompts, rule library, Codex skill, Coze skill**。

## 文件与下载

| 内容 | 入口 |
|---|---|
| 完整规则库、模板、合同与辅助工具 | [RuleLibrary](RuleLibrary/README.md) |
| 小说阶段路由 | [flow](RuleLibrary/flow/README.md) |
| 55 条产品权重快照 | [weights](RuleLibrary/weights/README.md) |
| Codex 插件源码 | [PersonalPlugin](Skills/Codex/PersonalPlugin/src/) |
| Codex SkillHub 源码 | [SkillHub](Skills/Codex/SkillHub/src/) |
| 扣子技能源码 | [Coze](Skills/Coze/Skill/src/) |
| Codex 两种 ZIP 与校验值 | [Codex packages](Skills/Codex/releases/v1.0.0/) |
| 扣子 ZIP 与校验值 | [Coze package](Skills/Coze/releases/v1.0.0/) |
| 完整规则库 ZIP | [RuleLibrary ZIP](packages/ainovel-production-rulelibrary-v1.0.0.zip) |

## 当前版本与边界

本仓库是 2026-09-09 整理的产品分发快照，来自 `RC-LIGHT-20260908-01`。规则库内部版本为 `1.0.0-dev`；ZIP 名中的 `v1.0.0` 是既有打包版本，不代表已完成正式稳定版验收。

当前包含 55 条产品权重和 15 条活动硬规则。“权重”是可阅读的写作决策与特征资产，不是神经网络参数、LoRA 或模型权重文件。

原始快照中的 `review_candidate`、`not_published` 等字段保留作为上游构建身份；上传到 GitHub 不会自动改变其正式发行或文学验收状态。生成目录中的构建器名称用于来源追溯，完整研发构建系统不在本分发仓库内。

本仓库不包含作者小说原稿、私有参考语料、模型密钥或内部评测运行日志。文件校验与打包检查不能证明生产模型效果、完整小说运行或作者文学验收。涉及模型服务时，请自行核对提供商的数据处理方式与费用。

## 相关项目

只想优化已有文章、不需要生成小说纲线？请使用独立产品 [AIArticleOptimization50K](https://github.com/xiaoxinailishi/AIArticleOptimization50K)，其输入上限为 50,000 个 Unicode 字符。私有仓库链接仅对已获权限的用户可用。

## 许可

本次分发未附加新的开源许可证。仓库可见性不等于授予任意再分发、改编或商业使用许可；相关授权应向权利人确认。
