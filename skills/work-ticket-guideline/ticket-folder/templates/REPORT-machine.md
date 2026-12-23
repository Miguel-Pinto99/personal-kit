# Machine .N

ABC-<n> · <project or migration>

| | |
|---|---|
| **CRITICAL** | |
| | Tasks per client |
| 1a | <client or group> |
| 1b | <client or group> |
| | The machine |
| 2a | Machines that use it |
| 2b | Configurations on other machines |
| 2c | Code on GitHub |
| 2d | What it depends on |
| | Open points |
| 3a | Everything that is open |
| **SECONDARY** | |
| 4a | <short title> |
| 4b | <short title> |

---

# CRITICAL

## Tasks per client

<Opening paragraph: what each section lists and where the shared ones are.>

| Section | Tasks | Failing or stopped | Already on destination | Undecided (see 3) |
|---|---|---|---|---|
| 1a. <client or group> | <n> | <n> | <n> | <n> |
| Total | <n> | <n> | <n> | <n> |

<Diagram legend: what dashed grey, the dashed arrow and red mean.>

### 1a. <Client or group> — <measured fact>

<Two or three sentences: what this section does, where the data comes from and where it goes.>

| # | Task | What it is | When | Reads from | Writes to | Status | Decision |
|---|---|---|---|---|---|---|---|
| 1 | <name> | <what it does> | <schedule> | <source> | <destination> | <status, with date> |  |
| — | <continuous service> | <what it does> | Continuous | <source> | <destination> | <status, with date> |  |

```mermaid
flowchart LR
  classDef out fill:#eef3fb,stroke:#5b7db8,color:#1d2b44
  classDef src fill:#eef7ee,stroke:#5a9a5a,color:#1d3a1d
  classDef mid fill:#fff8e6,stroke:#b8902e,color:#3d2f0b
  classDef db fill:#f3f0fa,stroke:#7a64b0,color:#2a2040
  classDef dead fill:#f4f4f4,stroke:#999,color:#777,stroke-dasharray:4 3
  classDef job fill:#ffffff,stroke:#555,color:#222
  classDef junk fill:#fde8e6,stroke:#c0392b,color:#6b1a12
  source["<source>"]:::src
  destination["<destination>"]:::db
  subgraph maq["Tasks on .N"]
    t1["<task><br/><when>"]:::job
  end
  source --> t1
  t1 --> destination
```

## The machine — what the tasks share

### 2a. Machines that use it — <measured fact>

<table>

### 2b. Configurations on other machines that name it — <measured fact>

<table>

### 2c. Code on GitHub that names it — <measured fact>

<table>

### 2d. What it depends on — <measured fact>

#### Inside the organisation

<table>

#### Outside the organisation

<table>

## Open points

### 3a. Everything that is open — N points

| # | What is open | See |
|---|---|---|
| <task no.> | **<task>** — <what is left to decide or verify> | <section with the facts> |

---

# SECONDARY

## <N> findings that do not change the plan

### 4a. <Noun> — <measured fact>

<facts>
