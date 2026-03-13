# JMeter SDET Load Testing Framework

![JMeter](https://img.shields.io/badge/Apache%20JMeter-5.6+-D22128?style=flat&logo=apache&logoColor=white)
![Java](https://img.shields.io/badge/Java-11%2B-007396?style=flat&logo=java&logoColor=white)
![Groovy](https://img.shields.io/badge/Groovy-JSR223-4298B8?style=flat&logo=apachegroovy&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=flat)

> A production-ready, SDET-level **Apache JMeter** performance testing framework — fully parameterised, CSV-driven, and CI/CD ready. Built to simulate real-world user workflows on enterprise LMS (Learning Management System) platforms.

---

## What This Framework Does

This is not a basic record-and-playback JMeter script. It is a **complete SDET performance testing solution** that includes:

- **Environment portability** — switch between Dev / Staging / Prod with a single argument
- **Data-driven testing** — users, courses, and exams loaded from CSV files
- **Token management** — Groovy-based auth token extraction and global sharing across threads
- **Realistic load simulation** — Gaussian random think time, ramp-up, and duration control
- **Layered assertions** — HTTP status, response time thresholds, JSON path, and business logic validation
- **Auto HTML reporting** — JMeter dashboard generated automatically after every run
- **CI/CD ready** — shell scripts designed for Jenkins, GitHub Actions, or any pipeline

---

## Tested Workflow Coverage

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
Jmeter-Testing/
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

## How to Run

### Prerequisites
- Apache JMeter 5.6+ installed
- Java 11 or 17
- `JMETER_HOME` environment variable set

```bash
export JMETER_HOME=/usr/local/apache-jmeter
```

### Run Test

```bash
# Against Dev
./scripts/run-test.sh dev LearnOn_SDET_LoadTest

# Against Staging
./scripts/run-test.sh staging LearnOn_SDET_LoadTest
```

### Generate HTML Report from JTL

```bash
./scripts/generate-report.sh results/staging_20240115_143000.jtl
```

---

## Environment Configuration

All settings externalised — zero hardcoded values in the JMX file.

| Property           | Dev   | Staging | Prod  |
|--------------------|-------|---------|-------|
| `threads`          | 5     | 20      | 3     |
| `ramp_up` (s)      | 10    | 30      | 30    |
| `duration` (s)     | 60    | 300     | 120   |
| `response_timeout` | 10s   | 15s     | 20s   |

---

## Test Plan Architecture

```
[setUp]   → Login → Groovy: Extract & store token globally
[TG-01]   → Inject Token → Gaussian Think Time → Transactions 1–6
[tearDown]→ Logout
[Listeners] → Summary Report → results/*.jtl → Auto HTML Dashboard
```

### Key SDET Patterns Applied

| Pattern | Implementation |
|---------|---------------|
| No hardcoded values | `${__P(property, default)}` throughout |
| CSV parameterisation | `CSVDataSet` with `shareMode.all`, recycle enabled |
| Auth token sharing | `props.put("ACCESS_TOKEN", token)` via Groovy in setUp TG |
| Realistic behaviour | `GaussianRandomTimer` with configurable min/max |
| Clean test lifecycle | `SetupThreadGroup` → main TGs → `PostThreadGroup` |
| Response validation | `ResponseAssertion` + `DurationAssertion` + `JSONPathAssertion` |
| Business logic checks | `JSR223PostProcessor` (Groovy) for score validation |
| Structured reporting | Transaction Controllers → clean dashboard grouping |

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
        sh 'export JMETER_HOME=/opt/jmeter && ./scripts/run-test.sh staging LearnOn_SDET_LoadTest'
        publishHTML(target: [reportDir: 'reports', reportFiles: 'index.html'])
    }
}
```

---

## Skills Demonstrated

`Apache JMeter` `Performance Testing` `Load Testing` `SDET` `Test Automation`
`Groovy / JSR223` `CSV Data-Driven Testing` `API Testing` `CI/CD Integration`
`Shell Scripting` `GitHub Actions` `Jenkins` `HTML Reporting` `REST APIs`

---

## About

Built by an **SDET (Software Development Engineer in Test)** with hands-on experience in:
- Enterprise performance testing for LMS and SaaS platforms
- End-to-end test automation (functional + non-functional)
- Designing scalable test frameworks from scratch
- CI/CD pipeline integration for continuous performance monitoring

📬 Available for freelance engagements on [Upwork](https://www.upwork.com)

---

*Framework Version: 2.0 | JMeter 5.6+ | Java 11+*
