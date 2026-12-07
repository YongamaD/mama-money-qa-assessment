# Part 2 — API Automation

## Prerequisites

- Docker with the Compose plugin
- Node.js and Bruno CLI (`npm install -g @usebruno/cli`)
- SQLite CLI (`sqlite3`) for the data-layer check

## What is covered

- MockServer returns an IDV success for `country=KE` and a business rejection for `country=NG`.
- MockServer returns an FX rate for `USD → KES` and a `503` provider error for `USD → NGN`.
- The Bruno E2E collection checks customer creation, verification, current customer state, transfer creation, settlement, rejection handling, and the FX-provider error path.
- The SQL query checks that the locked rate persisted for the successful transfer equals the API rate rounded to two decimal places.

The cases use request-specific matching: IDV expectations match a country field in the JSON body, and FX expectations match the `to` query parameter. They do not rely on registration order to select a response.

## Start the services

From the supplied `mm-sandbox` directory:

```sh
docker compose up -d
```

The supplied Compose file starts the API at `http://localhost:4000` and MockServer at `http://localhost:1080`. The sandbox container calls MockServer through the Compose service name `mockserver`, so no host-container `localhost` adjustment is needed.

Check the API is ready:

```sh
curl http://localhost:4000/health
```

Expected response: `{"ok":true}`.

## Run the Bruno collections

From the assessment repository root, run the collections from their own roots:

```sh
cd part2-automation/mocks
bru run --env local

cd ../bruno-collection
bru run --env local
```

Run the mock setup first. `00-reset-mockserver` clears old state; the following four requests register the provider expectations. Then run the E2E collection. Its settlement request polls for up to 15 seconds; the supplied sandbox settles after 8 seconds by default.

The IDV business-rejection response was selected to test that the service persists a rejected KYC decision and blocks transfer creation. The FX `503` was selected to test how the service maps an upstream outage to an API error and avoids creating a transfer.

Do not run the E2E collection before registering the expectations. A missing MockServer expectation returns 404 to the sandbox's provider call, which the API reports as a 502.

## Verify the SQLite data

The successful transfer uses `USD → KES` and the FX mock returns `129.4567`. The API response immediately after creation exposes that full provider rate. The sandbox stores `locked_rate` rounded to two decimal places, so the settlement response and database contain `129.46`. The SQL independently checks that persisted value against the rate asserted by Bruno.

After the E2E run, open the SQLite CLI from the sandbox directory and bind the transfer ID and API rate captured in Bruno:

```text
sqlite3 ./data/sandbox.db
.parameter set :transfer_id 'TRANSFER_ID_FROM_BRUNO'
.parameter set :api_rate 129.4567
.read /absolute/path/to/repository/part2-automation/sql/verify_locked_rate.sql
```

`rate_matches_api_rounding` should be `1`. A returned row also confirms the transfer ID was persisted. The SQL file uses named parameters so the transfer ID is not hard-coded into the repository.

## Implementation details from source review

- The endpoint list in the assignment omits `GET /health`; the sandbox source implements it as a liveness check.
- Customer JSON uses `kycStatus` and `kycReason` (camel case), while the assignment describes the status more generally.
- A verified customer is required to create a transfer. A rejected customer receives HTTP 409 with `kycStatus: "rejected"`; the sandbox does not call FX for that request.
- An FX provider `503` is surfaced by the sandbox as HTTP 502 with `error: "fx rate provider returned an error"` and `status: 503`.
- The source resolves settlement lazily in `GET /transfers/:id` once `resolve_after` has passed. Amounts below `SETTLEMENT_FAILURE_THRESHOLD` complete; amounts at or above it fail. The E2E happy path uses amount `100`, below the supplied threshold of `1000`.
- The assignment asks for one SQL check. This suite checks the persisted locked rate and documents the deliberate precision difference between the create response and stored value.
