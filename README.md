# LearnOn Platform — JMeter SDET Load Testing Framework

A structured, SDET-level JMeter performance testing framework for the **LearnOn (Etihad iTrain)** platform. Built for repeatability, environment portability, and CI/CD integration.

---

## Project Structure

```
Jmeter-Testing/
├── config/                         # Environment-specific properties
│   ├── dev.properties
│   ├── staging.properties
│   └── prod.properties
├── test-data/                      # CSV data files for parameterization
│   ├── users.csv                   # Test user credentials + roles
│   ├── courses.csv                 # Course IDs and metadata
│   └── exams.csv                   # Exam IDs and passing scores
├── test-plans/                     # JMeter test plans (.jmx)
│   └── LearnOn_SDET_LoadTest.jmx   # Main SDET-level test plan
├── scripts/                        # Automation shell scripts
│   ├── run-test.sh                 # Execute test in non-GUI mode
│   └── generate-report.sh          # Generate HTML report from JTL
├── reports/                        # HTML report output (auto-generated)
└── results/                        # JTL results output (auto-generated)
```

---

## Prerequisites

| Tool         | Version  | Notes                          |
|--------------|----------|--------------------------------|
| Apache JMeter | 5.6+    | [jmeter.apache.org](https://jmeter.apache.org) |
| Java JDK     | 11 or 17 | Required by JMeter             |
| Groovy       | bundled  | Via JMeter JSR223 processor    |

Set the `JMETER_HOME` environment variable:

```bash
export JMETER_HOME=/usr/local/apache-jmeter
```

---

## Quick Start

### 1. Run a test against DEV

```bash
./scripts/run-test.sh dev LearnOn_SDET_LoadTest
```

### 2. Run against STAGING

```bash
./scripts/run-test.sh staging LearnOn_SDET_LoadTest
```

### 3. Generate report from an existing JTL

```bash
./scripts/generate-report.sh results/dev_20240115_143000.jtl
```

### 4. Open HTML report

```bash
open reports/<timestamp>/index.html
```

---

## Test Plan Architecture

### `LearnOn_SDET_LoadTest.jmx`

```
Test Plan
 ├── [Global] CSV: Users                    ← Parameterised user data
 ├── [Global] CSV: Courses                  ← Parameterised course data
 ├── [Global] HTTP Request Defaults         ← Host/port/protocol from properties
 ├── [Global] HTTP Header Manager           ← Content-Type, Accept, X-Tenant-ID
 ├── [Global] HTTP Cookie Manager
 ├── [Global] HTTP Cache Manager
 │
 ├── [setUp]  Authentication Thread Group   ← Login once, store token globally
 │
 ├── [TG-01]  Learner Workflow              ← Main load (threads/ramp/duration)
 │    ├── Groovy: Inject Auth Token
 │    ├── Auth Header Manager
 │    ├── Think Time (Gaussian Random Timer)
 │    ├── TXN: Get User Profile
 │    ├── TXN: Browse Course Catalogue
 │    ├── TXN: Enroll in Course
 │    ├── TXN: View Lesson
 │    ├── TXN: Exam Attempt
 │    └── TXN: Progress Dashboard
 │
 ├── [tearDown] Logout Thread Group
 │
 └── [Listeners]
      ├── Summary Report → results/*.jtl
      └── Aggregate Report (GUI only)
```

---

## Configuration

All settings are externalised in `config/<env>.properties`. No hardcoded values in the JMX.

| Property           | Description                           | Default (dev) |
|--------------------|---------------------------------------|---------------|
| `host`             | Target server hostname                | dev.learnonplatform.com |
| `port`             | Port number                           | 443           |
| `protocol`         | http or https                         | https         |
| `threads`          | Number of virtual users               | 5             |
| `ramp_up`          | Ramp-up time in seconds               | 10            |
| `duration`         | Test duration in seconds              | 60            |
| `think_time_min`   | Minimum think time (ms)               | 500           |
| `think_time_max`   | Maximum think time (ms)               | 2000          |
| `connect_timeout`  | Connection timeout (ms)               | 5000          |
| `response_timeout` | Response timeout (ms)                 | 10000         |

---

## Test Data

### `test-data/users.csv`
```
username, password, role, tenant
```
- Users are distributed across all threads via `shareMode.all`
- Credentials rotate with each iteration (recycle=true)

### `test-data/courses.csv`
```
course_id, course_name, category, duration_minutes
```

### `test-data/exams.csv`
```
exam_id, course_id, passing_score, max_attempts
```

---

## Assertions Used

| Type                 | Applied To              | Threshold         |
|----------------------|-------------------------|-------------------|
| HTTP Response Code   | All requests            | 200 / 201         |
| Duration Assertion   | Course list, Dashboard  | < 2000–3000 ms    |
| JSON Path Assertion  | Login response          | `$.data.accessToken` exists |
| Groovy Validation    | Exam submission         | Score vs passingScore |

---

## CI/CD Integration (GitHub Actions Example)

```yaml
- name: Run JMeter Load Test
  run: |
    export JMETER_HOME=${{ secrets.JMETER_HOME }}
    ./scripts/run-test.sh staging LearnOn_SDET_LoadTest

- name: Upload Report
  uses: actions/upload-artifact@v3
  with:
    name: jmeter-report
    path: reports/
```

---

## SDET Best Practices Applied

- **No hardcoded values** — all config via `.properties` files
- **CSV-driven test data** — users, courses, exams are parameterised
- **Token management** — Groovy extracts and shares auth token across threads
- **Gaussian think time** — simulates realistic user behaviour
- **Transaction Controllers** — groups related requests for clean reporting
- **Layered assertions** — HTTP code + duration + JSON path + business logic
- **setUp/tearDown** — clean auth lifecycle around every test run
- **Non-GUI execution** — all runs via `run-test.sh` for CI/CD compatibility
- **Automatic HTML reports** — JTL → dashboard via `-e -o` flags

---

## Environments

| Environment | Purpose                    | Threads | Duration |
|-------------|----------------------------|---------|----------|
| `dev`       | Developer smoke tests      | 5       | 60s      |
| `staging`   | Pre-release load testing   | 20      | 300s     |
| `prod`      | Smoke only — read-only     | 3       | 120s     |

> **Warning:** Never run full load tests against production. `prod.properties` is intentionally conservative.

---

## Author

SDET Team — LearnOn Performance Testing
Framework Version: 2.0
