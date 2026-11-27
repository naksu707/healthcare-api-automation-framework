<div align="center">

# 🐾 Pet Store API Automation Framework

**API test automation for an online pet store, with Karate, Java and a Dockerized API**

![Karate](https://img.shields.io/badge/Karate-000000?style=flat-square)
![Java](https://img.shields.io/badge/Java-21-ED8B00?style=flat-square&logo=openjdk&logoColor=white)
![Maven](https://img.shields.io/badge/Maven-C71A36?style=flat-square&logo=apachemaven&logoColor=white)
![JUnit5](https://img.shields.io/badge/JUnit5-25A162?style=flat-square&logo=junit5&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat-square&logo=docker&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white)

</div>

> [!NOTE]
> **Status: in progress 🚧** · The scope and architecture are defined. Implementation starts with the framework core and the Pet endpoints.

---

## 💡 About

A test automation framework for the **[Swagger Petstore API (OpenAPI 3)](https://petstore3.swagger.io/)**, the reference REST API of an online pet store. It covers the three parts of the business: the **pet catalog**, **store orders and inventory**, and **customer accounts**.

The API under test runs in a **Docker container** started by the CI pipeline, so every run starts from a clean, known state and does not depend on a shared public server. The same tests can also point to the public instance.

The project uses Karate the way it works best:

| Technique                               | What it is used for                                                                    |
| --------------------------------------- | -------------------------------------------------------------------------------------- |
| **Gherkin feature files**               | Tests that read like the API contract: `Given`, `When`, `Then`                         |
| **Fuzzy matching and JSON schemas**     | Checking the shape of every response (`#number`, `#string`, `##object`, `#[] #object`) |
| **`Scenario Outline` and CSV data**     | Data-driven tests: one scenario, many data sets                                        |
| **Reusable features with `call`**       | Setup and clean-up shared by many tests (create a pet, place an order)                 |
| **Request chaining**                    | The output of one call feeds the next: create → read → update → delete                 |
| **`karate-config.js` and `karate.env`** | The same tests against the Docker API or the public instance                           |
| **Tags and the parallel runner**        | `@smoke`, `@regression`, `@negative`, run in parallel threads                          |

**Design goals**

- **Independent tests:** each scenario creates its own data with unique ids and deletes it at the end.
- **The contract first:** every response is checked against a schema, not only its status code.
- **Positive and negative cases:** invalid ids, missing fields, wrong types and unknown resources.
- **A clean environment:** the API runs in Docker in CI, so results do not depend on other users.

---

## 🧪 Test scope

| Area             | What is tested                                                                                          | Status  |
| ---------------- | ------------------------------------------------------------------------------------------------------- | ------- |
| Pet catalog      | Create, read, update and delete pets; find by status and by tags; form updates; invalid and unknown ids | Planned |
| Store            | Place, read and delete orders; inventory by status; order quantities and dates                          | Planned |
| Users            | Create users (one and in bulk), log in and out, read, update and delete                                 | Planned |
| Contract         | JSON schema of every response, headers and content types                                                | Planned |
| Negative cases   | Missing fields, wrong types, unknown resources, invalid ids, and what the API answers                   | Planned |
| End-to-end flows | A customer signs up, buys a pet and the pet is marked as sold                                           | Planned |

### Risk-based priorities

| Priority     | Features                                         |
| ------------ | ------------------------------------------------ |
| **Critical** | Pet catalog CRUD, placing orders                 |
| **High**     | Users and login, inventory, find by status       |
| **Medium**   | Find by tags, bulk user creation, error messages |

Detailed test cases will be documented in `docs/test-cases.md`, and defects found in `docs/defects.md`.

---

## 🛠️ Tech stack

| Purpose        | Tool                                                   |
| -------------- | ------------------------------------------------------ |
| Language       | Java 21 and Gherkin                                    |
| API testing    | Karate                                                 |
| Test runner    | JUnit 5 with the Karate parallel runner                |
| Build          | Maven                                                  |
| API under test | Swagger Petstore 3, in Docker (`swaggerapi/petstore3`) |
| Test data      | CSV and JSON files, plus data generated in JavaScript  |
| Reporting      | Karate HTML report                                     |
| CI/CD          | GitHub Actions, with the API as a service container    |
| IDE            | IntelliJ IDEA                                          |

---

## 🏗️ Architecture

```text
petstore-api-automation-framework
├── src/test/java/
│   ├── karate-config.js         Base URL and settings per environment (docker, public)
│   ├── logback-test.xml         Logging
│   └── petstore/
│       ├── PetStoreTest.java    Parallel runner, filtered by tags
│       ├── pet/                 pet.feature, find-pets.feature
│       ├── store/               orders.feature, inventory.feature
│       ├── user/                users.feature, login.feature
│       ├── flows/               customer-buys-a-pet.feature
│       └── common/
│           ├── helpers/         Reusable features: create-pet, create-order, create-user, clean-up
│           ├── schemas/         JSON schemas: pet, order, user, api-response
│           ├── data/            CSV and JSON test data
│           └── utils/           JavaScript helpers: unique ids, dates, random names
├── docs/                        Test strategy, test plan, test cases and defects
├── docker-compose.yml           The Petstore API for local runs
└── pom.xml
```

**How a test flows:**

```text
   karate-config.js     ──►  base URL for the environment (Docker or public)
          │
   call create-pet      ──►  POST /pet with a unique id   (setup)
          │
   the request under test, for example PUT /pet
          │
   match response == schema  ──►  status, body shape and values
          │
   call clean-up        ──►  DELETE /pet/{id}
```

---

## ✍️ Examples

**CRUD with a schema check and request chaining**

```gherkin
Feature: Pet catalog

  Background:
    * url baseUrl
    * def petSchema = read('classpath:petstore/common/schemas/pet.json')

  @smoke
  Scenario: A new pet can be found, renamed and removed
    * def pet = { id: '#(uniqueId())', name: 'Luna', status: 'available', photoUrls: [] }

    Given path 'pet'
    And request pet
    When method post
    Then status 200
    And match response == petSchema

    Given path 'pet', pet.id
    When method get
    Then status 200
    And match response.name == 'Luna'

    * set pet.name = 'Luna II'
    Given path 'pet'
    And request pet
    When method put
    Then status 200
    And match response.name == 'Luna II'

    Given path 'pet', pet.id
    When method delete
    Then status 200
```

**Data-driven negative cases**

```gherkin
  @negative
  Scenario Outline: An invalid pet id is rejected: <id>
    Given path 'pet', '<id>'
    When method get
    Then status <expected>

    Examples:
      | id          | expected |
      | -1          | 404      |
      | abc         | 400      |
      | 99999999999 | 404      |
```

---

## ▶️ Run the tests

**Requirements:** Java 21, Maven and Docker.

```bash
# Start the Petstore API on http://localhost:8080
docker compose up -d

# Run every test against the Docker API
mvn test

# Run one group of tests
mvn test -Dkarate.options="--tags @smoke"

# Run against the public instance
mvn test -Dkarate.env=public

# Stop the API
docker compose down
```

The HTML report is saved in `target/karate-reports/karate-summary.html`.

---

## ⚙️ CI/CD

GitHub Actions will run the suite on every push to `main` and on every pull request:

- **API as a service container:** the Petstore API starts in Docker inside the pipeline, so every run starts from the same state.
- **Parallel run:** the features run in parallel threads.
- **Artifacts and published report:** the Karate HTML report, published on GitHub Pages.

---

## 🗺️ Roadmap

- [ ] Framework core: Maven, Karate, the parallel runner, `karate-config.js`, Docker Compose
- [ ] Pet catalog: CRUD, find by status and tags, schemas
- [ ] Store: orders and inventory
- [ ] Users: accounts, login and logout
- [ ] Negative and data-driven tests
- [ ] End-to-end flow: a customer buys a pet
- [ ] CI with GitHub Actions and the API as a service container
- [ ] Report published on GitHub Pages
- [ ] Test strategy, test plan, test cases and defect reports

---

## ⚠️ Known limitations

- Swagger Petstore is a sample API: it keeps data in memory and some validations are loose. When it answers differently from its own OpenAPI contract, that is reported as a defect in `docs/defects.md`.
- The public instance is shared with other users, so its data can change at any time. The Docker API is the default for local runs and CI.

---

<div align="center">

Made by 💜 **[Maria Jose Ospina](https://github.com/naksu707)** 💜

</div>
