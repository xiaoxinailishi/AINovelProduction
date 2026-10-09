# AINovelProduction

[中文首页](README.md) | English

## Current entry points (2026-10-09)

The latest skill is **guided-novel-20261009-v3**. It starts with the user's ideas and existing materials, then guides worldbuilding, characters, whole-book and volume outlines, scene plans, prose and revision. Writing weights are selected for the current stage and actual problem, not as a fixed bundle.

- Read the [current skill](Skills/Codex/SkillHub/src/SKILL.md) first, including its task-specific interaction and stage-selection references.
- The root now contains a complete [rule library](规则库/README.md) and separate [weight library](权重库/README.md). Embedded weights and the old RuleLibrary path remain for compatibility; these are matching snapshots, not competing rules.
- Current downloads: [Codex plugin](packages/ainovel-production-personal-plugin-guided-novel-20261009-v3.zip), [standard skill](packages/ainovel-production-skillhub-guided-novel-20261009-v3.zip), [Coze skill](packages/ainovel-production-coze-guided-novel-20261009-v3.zip). Choose one form per product.
- Skill ZIPs under releases/v1.0.0 are legacy baseline packages without the v3 interaction update. The rule baseline remains 1.0.0-dev. Uploading does not establish stable release status, installation success or live Coze validation.

Copy-ready instruction for WorkBuddy or another AI with access to these files:

> Read Skills/Codex/SkillHub/src/SKILL.md completely, then follow its relative references for interaction, stage selection and routing. Use 规则库/README.md for the full rules and 权重库/README.md for weights; read relevant cards completely before adoption. Ask about my story idea and existing materials, address only important gaps, and guide me step by step. Do not edit prose without authorization or overwrite originals. If files are inaccessible, say so rather than claiming they were read.

Additional discovery terms: guided novel writing, interactive story development, worldbuilding, stage-aware weight selection, WorkBuddy.

A Chinese-language fiction workflow distributed as a rule library and AI skill packages. It covers whole-book outlines, volume outlines, detailed scene plans, prose generation, language revision, continuity review, and author handoff.

This is not a finished novel or a completed desktop application. It provides rules, templates, data contracts, helper tools, and skill packages. Execution requires a compatible AI environment and author participation. This page is translated; the underlying library is primarily Chinese.

## Capabilities

- Develop characters and world settings, then whole-book outlines, timelines, cross-volume ledgers, volume outlines, and detailed work-unit plans.
- Draft scene by scene while checking character knowledge, causality, time, location, and continuity.
- Improve dialogue, character voice, narrative rhythm, and unnatural AI-style phrasing without mechanically erasing literary imagery, pauses, or flawed characters.
- Reassemble work units (W) into chapters (C), with independent chapter-boundary, density, and volume-continuity review.
- Protect original manuscripts and keep revision candidates, change records, and version fingerprints separate until the author selects a final version.

## Getting started

1. Start with the [current skill](Skills/Codex/SkillHub/src/SKILL.md), then read rules and weights for the task. Exploratory discussion does not require project initialization.
2. For Codex, read the [installation notes](Skills/Codex/INSTALL.md) and choose PersonalPlugin or SkillHub. For Coze, read the [Coze notes](Skills/Coze/INSTALL.md). Avoid installing duplicate forms of the same product.
3. Create your novel project outside this repository. Supply your genre, objectives, constraints, and author decisions. Do not edit the generated rule snapshot directly.
4. Confirm the whole-book outline, volume outline, and detailed plan before authorizing prose production. Review and select the final version at the volume handoff.

Example instruction:

> Read Skills/Codex/SkillHub/src/SKILL.md first. I want to write a novel: ask about my ideas and existing materials, then guide me through setting and outlining. Discuss first; do not initialize a project or draft prose automatically. Never overwrite my original manuscript.

## Copy-ready task prompts

These prompts define the task; they do not replace reading the rules. Provide the repository files to your AI or install the appropriate skill first. Naming a repository alone does not establish that the AI has read it. Replace bracketed fields with your own requirements.

### New novel: setting and whole-book outline

> Use the AINovelProduction rule library. My genre is [genre], target audience is [audience], core premise is [premise], and preferred style is [style]. Start from RuleLibrary/README.md, verify the current rules and authorization, and initialize a separate project. Help develop characters, world settings, and a whole-book outline. Flag creative decisions that require my input. Stop at the outline candidate: do not produce volume plans, detailed plans, or prose, and never overwrite existing author files.

### Existing novel: volume outline and detailed plan

> Use AINovelProduction to continue [novel project]. Read the current project entry point, approved whole-book outline, character records, and continuity ledgers. Verify the current volume and the previous volume's end state. Prepare only the outline for volume [number], checking causality, character knowledge, foreshadowing, and cross-volume continuity, then submit it for my confirmation. Enter detailed work-unit planning only after I confirm the volume outline and request the detailed plan. Do not draft prose before I authorize production.

### Prose production after plan approval

> Use AINovelProduction to resume volume [number] from [project entry point]. I have approved the whole-book outline, volume outline, and detailed plan. This authorization covers [work units or chapters]. Verify the actual files, versions, and authorization records before drafting scene by scene, independently reviewing, repairing, and updating continuity records. Review work units and reassembled chapters separately; do not inherit acceptance. Stop for creative-direction decisions, author gates, or my pause instruction. Do not describe drafts, file completeness, or mechanical checks as literary acceptance.

### Existing chapters: revision and natural language

> Use AINovelProduction to review and revise [chapter range]. Protect the original and produce a separate candidate. Preserve character motivations, facts, narrative viewpoint, and personal style. Read the relevant plan, character records, and adjacent chapters before improving natural Chinese, dialogue voice, information/action continuity, excessive explanation, and unnatural AI-style phrasing. Do not mechanically substitute words or erase functional imagery, pauses, or character flaws. Report actual edits, reasons for retained wording, and unresolved issues. I will review and select the final version.

## Project names and search terms

**AI novel writing, fiction writing workflow, novel outline, story outline, volume outline, chapter outline, scene planning, prose generation, manuscript editing, fiction revision, dialogue, character voice, continuity checking, writing prompts, rule library, Codex skill, Coze skill.**

Chinese discovery terms: **AI 写小说、AI 小说生成、中文小说写作、全文大纲、全文母纲、卷纲、细纲、章节规划、正文生成、小说润色、去 AI 腔、人物声纹、伏笔管理、跨卷连续性、小说审核、写作规则库、Codex 技能、扣子技能**。

## Contents and packages

| Content | Location |
|---|---|
| Rules, templates, contracts, and helper tools | [RuleLibrary](RuleLibrary/README.md) |
| Phase routing | [flow](RuleLibrary/flow/README.md) |
| 55 product decision-weight assets | [weights](RuleLibrary/weights/README.md) |
| Codex plugin source | [PersonalPlugin](Skills/Codex/PersonalPlugin/src/) |
| Codex SkillHub source | [SkillHub](Skills/Codex/SkillHub/src/) |
| Coze skill source | [Coze](Skills/Coze/Skill/src/) |
| Codex ZIPs and checksums | [Codex packages](Skills/Codex/releases/v1.0.0/) |
| Coze ZIP and checksums | [Coze package](Skills/Coze/releases/v1.0.0/) |
| Complete rule-library ZIP | [RuleLibrary ZIP](packages/ainovel-production-rulelibrary-v1.0.0.zip) |

## Version and limitations

This distribution snapshot was prepared on 2026-09-09 from `RC-LIGHT-20260908-01`. The library identifies itself as `1.0.0-dev`; `v1.0.0` in existing ZIP names is a package version, not proof of stable-release acceptance.

The snapshot contains 55 decision-weight assets and 15 active rules. “Weights” means readable writing-decision assets, not neural-network parameters, LoRA adapters, or model checkpoints.

Upstream fields such as `review_candidate` and `not_published` are preserved as build provenance. Uploading this snapshot to GitHub does not change formal-release or literary-acceptance status. Builder paths identify upstream tools; the full development/build system is not included here.

Author manuscripts, private source corpora, model credentials, and internal evaluation logs are excluded. File and package checks do not establish production-model performance, a complete novel run, or author approval of literary quality. Check your model provider's data-processing terms and costs before use.

For revision of existing text without novel planning, use the separate [AIArticleOptimization50K](https://github.com/xiaoxinailishi/AIArticleOptimization50K) product, limited to 50,000 Unicode characters. Private repository links require access permission.

## Licensing

No new open-source license is granted in this distribution. Repository visibility alone does not grant unrestricted redistribution, adaptation, or commercial-use rights; confirm permissions with the rights holder.
