# JMeter Performance Testing Framework

![JMeter](https://img.shields.io/badge/Apache%20JMeter-5.6+-D22128?style=flat&logo=apache&logoColor=white)
![Java](https://img.shields.io/badge/Java-11%2B-007396?style=flat&logo=java&logoColor=white)
![Groovy](https://img.shields.io/badge/Groovy-JSR223-4298B8?style=flat&logo=apachegroovy&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=flat)

A production-ready **Apache JMeter** performance testing framework — fully parameterised, CSV-driven, and CI/CD ready. Built to simulate real-world user workflows on enterprise LMS (Learning Management System) platforms.

---

## Overview

This framework goes beyond basic record-and-playback. It is a structured, maintainable performance testing solution that covers:

- **Environment portability** — switch between Dev / Staging / Prod with a single argument
- **Data-driven testing** — users, courses, and exams loaded from CSV files
- **Token management** — Groovy-based auth token extraction and global sharing across threads
- **Realistic load simulation** — Gaussian random think time, ramp-up, and duration control
- **Layered assertions** — HTTP status, response time thresholds, JSON path, and business logic validation
- **Auto HTML reporting** — JMeter dashboard generated automatically after every run
- **CI/CD ready** — shell scripts designed for Jenkins, GitHub Actions, or any pipeline

---

## Workflow Coverage

| # | Transaction | Method | Assertions |
|---|-------------|--------|------------|
| 1 | User Authentication (Login) | POST | HTTP 200, token present |
| 2 | Get User Profile | GET | HTTP 200 |
| 3 | Browse Course Catalogue | GET | HTTP 200, response < 3s |
| 4 | View Course Detail | GET | HTTP 200 |
| 5 | Enroll in Course | POST | HTTP 200/201, enrollmentId extracted |
| 6 | View Lesson & Submit Progress | GET + POST | HTTP 200 |
| 7 | Start Exam Attempt | POST | HTTP 200/201, attemptId extracted |
| 8 | Submit Exam & Validate Score | POST | HTTP 200, Groovy score validation |
| 9 | View Progress Dashboard | GET | HTTP 200, response < 2s |
| 10 | Logout | POST | tearDown thread group |

---

## Project Structure

```
JMeter-Performance-Testing/
├── config/
│   ├── dev.properties          # Dev environment config
│   ├── staging.properties      # Staging environment config
│   └── prod.properties         # Prod (smoke only) config
├── test-data/
│   ├── users.csv               # Parameterised user credentials
│   ├── courses.csv             # Course IDs and metadata
│   └── exams.csv               # Exam IDs and pass thresholds
├── test-plans/
│   └── LearnOn_SDET_LoadTest.jmx
├── scripts/
│   ├── run-test.sh             # Non-GUI test runner
│   └── generate-report.sh      # HTML report generator
├── reports/                    # Auto-generated HTML dashboards
└── results/                    # JTL result files
```

---

## Getting Started

### Prerequisites

- Apache JMeter 5.6+
- Java 11 or 17
- `JMETER_HOME` environment variable set

```bash
export JMETER_HOME=/usr/local/apache-jmeter
```

### Run a Test

```bash
# Dev environment
./scripts/run-test.sh dev LearnOn_SDET_LoadTest

# Staging environment
./scripts/run-test.sh staging LearnOn_SDET_LoadTest
```

### Generate HTML Report from a JTL File

```bash
./scripts/generate-report.sh results/staging_20240115_143000.jtl
```

---

## Environment Configuration

All settings are externalised — no hardcoded values in the test plan.

| Property           | Dev   | Staging | Prod  |
|--------------------|-------|---------|-------|
| `threads`          | 5     | 20      | 3     |
| `ramp_up` (s)      | 10    | 30      | 30    |
| `duration` (s)     | 60    | 300     | 120   |
| `response_timeout` | 10s   | 15s     | 20s   |

> Production is configured for smoke testing only — conservative thread count and read-only operations.

---

## Test Plan Architecture

```
[setUp]    → Login → Extract & store auth token globally (Groovy)
[TG-01]    → Inject Token → Gaussian Think Time → Transactions 1–9
[tearDown] → Logout
[Listeners]→ Summary Report → results/*.jtl → Auto HTML Dashboard
```

### Design Patterns Used

| Pattern | How It Is Applied |
|---------|-------------------|
| No hardcoded values | `${__P(property, default)}` for all config |
| CSV parameterisation | `CSVDataSet` with `shareMode.all`, recycle enabled |
| Auth token sharing | Groovy stores token in `props` — accessible by all threads |
| Realistic user behaviour | `GaussianRandomTimer` with configurable min/max think time |
| Clean test lifecycle | `SetupThreadGroup` → main thread groups → `PostThreadGroup` |
| Response validation | `ResponseAssertion` + `DurationAssertion` + `JSONPathAssertion` |
| Business logic checks | `JSR223PostProcessor` (Groovy) validates exam scores |
| Structured reporting | Transaction Controllers group requests for clean dashboards |

---

## CI/CD Integration

### GitHub Actions

```yaml
- name: Run JMeter Performance Tests
  run: |
    export JMETER_HOME=/opt/jmeter
    ./scripts/run-test.sh staging LearnOn_SDET_LoadTest

- name: Upload HTML Report
  uses: actions/upload-artifact@v3
  with:
    name: jmeter-report
    path: reports/
```

### Jenkins Pipeline

```groovy
stage('Performance Test') {
    steps {
        sh './scripts/run-test.sh staging LearnOn_SDET_LoadTest'
        publishHTML(target: [reportDir: 'reports', reportFiles: 'index.html'])
    }
}
```

---

## Author

**Abhishek** — Performance Testing & Test Automation

`Apache JMeter` `Load Testing` `API Testing` `Groovy` `CI/CD` `Shell Scripting` `GitHub Actions` `Jenkins`
