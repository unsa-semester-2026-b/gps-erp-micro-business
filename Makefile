SHELL := /bin/bash
PATH := /home/alvaro9rqc/develop/flutter/bin:$(PATH)

.PHONY: backend-test backend-build backend-run flutter-test flutter-apk docs e2e-maestro phone-demo verify

backend-test:
	cd backend && go vet ./... && go test -v -race ./...

backend-build:
	cd backend && go build -o bin/microerp-server ./cmd/server

backend-run:
	cd backend && go run ./cmd/server -addr :8080 -db ./microerp_dev.db -seed

flutter-test:
	cd mobile_app && flutter analyze && flutter test

flutter-apk:
	cd mobile_app && flutter build apk --debug

docs:
	typst compile --root . informe/content/informe.typ docs/articulo_final.pdf
	typst compile --root . docs/presentacion_final.typ docs/presentacion_final.pdf

e2e-maestro:
	maestro test e2e/maestro/

phone-demo:
	./scripts/run_phone_demo.sh

verify: backend-test flutter-test
