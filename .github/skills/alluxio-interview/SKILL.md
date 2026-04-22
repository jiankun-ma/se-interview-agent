---
name: alluxio-interview
description: "Use when users want to prepare an Alluxio solution architect or senior operations interview, automate a 3-node AWS environment, inject troubleshooting faults, or evaluate candidates with a structured scorecard."
---

# Alluxio Interview Skill

## Purpose

将 Alluxio Hands On 面试题落成一套可执行的面试材料，覆盖：

- AWS 三节点环境一键准备
- 面试者操作指引
- 面试官评分量表
- 中途故障注入与排障观察
- RunAI 模型或数据集加载性能测试框架

## When To Use

- 需要为 Alluxio 解决方案架构师或高级运维工程师准备实操面试环境
- 需要将题目拆解为标准化评分项
- 需要在面试中途模拟网络、磁盘或 CPU 瓶颈
- 需要给候选人一份统一的任务引导文档

## What This Skill Provides

- Terraform 模板：创建 3 台 AWS EC2 面试节点
- Cloud-init 风格初始化脚本：预装 Java、Python、Docker、Containerd、网络工具
- 故障注入脚本：模拟网络延迟、磁盘 I/O 压力、CPU 压力
- 面试官评分卡：覆盖对象存储 HA、K8s、Alluxio 功能展示、RunAI 加载性能和附加排障题
- 候选人引导模板：包含 SSH、软件路径、限制条件与交付要求

## Assets

- `面试/aws-interview-kit/README.md`
- `面试/aws-interview-kit/terraform/`
- `面试/aws-interview-kit/scripts/inject_faults.sh`
- `面试/aws-interview-kit/docs/interviewer-scorecard.md`
- `面试/aws-interview-kit/docs/candidate-guide-template.md`

## Suggested Workflow

1. 使用 `scripts/provision_interview_env.sh` 拉起 3 台节点，确认对象存储和 K8s 部署前置依赖可用。
2. 下发候选人任务模板，明确 1-5 主任务和可选附加题。
3. 候选人按“对象存储 HA -> K8s -> Alluxio on K8s -> 功能展示 -> RunAI 加载测试”顺序作答。
4. 面试官按评分卡记录每一项成功标准证据（命令、截图、监控、日志）。
5. 面试结束执行 `scripts/post_interview_cleanup.sh` 回收资源。

## Expected Outcomes

- 候选人可以在统一初始环境中完成对象存储、K8s、Alluxio 功能展示和 RunAI 加载测试
- 面试官可以基于同一套观察点复用评估标准
- 排障题可以被标准化触发，减少人工临场准备成本
