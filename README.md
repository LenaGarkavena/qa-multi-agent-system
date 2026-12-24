# 🤖 Multi-Agent QA Orchestration System (OpenCode)

Мультиагентная система для автоматизации полного цикла QA: от анализа требований в Confluence до создания задач в Jira и тестовой модели в testomat.io.

Проект демонстрирует декомпозицию монолитного QA-промпта на специализированных агентов с **Quality Gates**, **Human-in-the-Loop (HITL)** и **Context Isolation**.

---

## 🎯 Идея и проблема

Один LLM-агент, выполняющий сразу ревью требований, создание задач и проектирование тестов, сталкивается с тремя проблемами:
1. **Context Pollution** — весь контекст смешивается, агент начинает «додумывать» недостающие требования.
2. **Отсутствие контроля качества** — нет гарантии, что в Jira и testomat.io не уйдут заблокированные или противоречивые требования.
3. **Опасные write-операции** — агент может создать дубли или изменить существующие сущности без подтверждения.

Решение: **Оркестратор + 3 субагента + 3 Skill + Quality Gates + HITL** между этапами чтения и записи.

---

## 🏗 Архитектура

```mermaid
flowchart TD
    U[User Prompt<br/>Confluence + Jira + testomat.io] --> O[qa-orchestrator<br/>primary]

    O -->|task| RR[requirement-reviewer<br/>subagent]
    RR -->|confluence_get_page| C[(Confluence)]
    RR --> A1[artifacts/run_id/<br/>requirements_review.md]
    A1 --> QG1{Quality Gate 1}
    QG1 -->|PASS / PARTIAL_PASS| TD[task-designer<br/>subagent]
    QG1 -->|FAIL| STOP1[STOP / Escalation]

    TD -->|DESIGN_ONLY| D1[jira_tasks.md<br/>черновик]
    D1 --> HITL1{QG2: HITL<br/>подтверждение}
    HITL1 -->|да| TD2[task-designer<br/>PUBLISH]
    TD2 -->|MCP / API| J[(Jira)]
    TD2 --> A2[jira_tasks.md<br/>CREATED + EXISTING_LINKED]

    A2 --> TES[test-designer<br/>subagent]
    TES -->|DESIGN_ONLY| D2[test_model.md<br/>черновик]
    D2 --> HITL2{QG2: HITL<br/>подтверждение}
    HITL2 -->|да| TES2[test-designer<br/>PUBLISH]
    TES2 -->|MCP / API| T[(testomat.io)]
    TES2 --> A3[test_model.md +<br/>publish_result.json]

    A3 --> FG{Final Gate}
    FG --> SUM[summary.md<br/>SUCCESS / PARTIAL / FAILED]