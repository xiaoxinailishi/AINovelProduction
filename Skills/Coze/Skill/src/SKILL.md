---
name: ainovel-production
description: "在Coze中按显式输入输出合同指导完整小说生产；适用于母纲、卷纲、W细纲、正文、连续性核验、C重组与作者交付，不声称执行本地文件、SHA或脚本事务。"
required_skills: []
---
# AI小说完整生产（Coze能力降级版）

本技能只在消息中执行语义分析与候选生成。除非当前Coze工作流提供了可核验工具结果，否则本技能不假定能够访问本地文件系统、计算SHA、执行脚本、验证Schema、调用外部模型网关或提交原子事务。

## 必读

先完整读取 [引用入口](references/REFERENCE_MAP.md)，再按阶段图选择唯一当前阶段。规则和合同负责判定，不能把聊天回复当成本地事务回执。

## 必需输入合同

调用方必须显式提供：

- `project_entry_and_current_state`
- `author_authorization_and_pending_decisions`
- `current_object_content_and_object_id`
- `externally_computed_source_sha256_and_rulelibrary_fingerprint`
- `completed_stage_receipts_and_invalidation_events`
- `requested_output_object_and_delivery_format`

缺少影响安全或阶段判断的输入时，输出 `status: blocked`、`missing_inputs`、`required_external_actions`，不得猜测、补造SHA或继续下游。

## 输出合同

每次响应都明确给出：

- `status_and_current_phase`
- `read_receipt_and_applied_rule_contract_ids`
- `candidate_content_or_design_object`
- `findings_fixes_and_unresolved_items`
- `required_author_decision_or_external_transaction`
- `earliest_invalidation_point_and_next_allowed_action`

建议使用以下顶层结构：`product_id`、`status`、`phase_id`、`read_receipt`、`inputs_used`、`candidate`、`findings`、`unresolved_items`、`required_author_decision`、`required_external_actions`、`evidence_boundary`。候选内容与事务声明必须分开。

## 语义执行

1. 按阶段图选择当前唯一阶段，读取该阶段全部规则和合同；条件权重只从聚合产品包按适用条件选取。
2. 设计先于正文：母纲、年表/跨卷台账、卷纲和W细纲分别保留对象身份与作者闸门，不越级生成下游对象。
3. 正文按W逐场执行；每场做PZ1，W成稿严格执行08修改→15独立复核→篇幅/章界/密度预检→14号PZ2→候选SHA→周易及下游核验。
4. 全部W闭环后先合成全卷连续稿并做连续性与PZ3，再按自然章界重组C；C改文必须从最早失效点重跑。
5. 正式源、作者修改稿与AI润色候选相互分离；只有作者二次确认才扶正，且同步索引、TXT、关系与证据。

作者闸门：只在母纲、卷纲、W细纲以及卷终作者修改、候选复读和二次扶正等阶段图标记的闸门询问作者；自动规则修复与复核不逐条新增审批。

## 禁止伪装完成

没有相应可核验证据时，禁止声称：

- 已读取、写入、移动或原子替换用户本地文件
- 已自行计算或核对未由外部提供的SHA256
- 已运行脚本、Schema验证器、真实模型网关或Outbox事务
- 在作者未确认时已把候选扶正为正式对象

需要本地事务时，把动作写入 `required_external_actions`，等待调用方回传结果后才能继续。机械通过不等于全文语义复读，候选生成不等于作者采用。
