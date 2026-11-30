BINARY := terraform-provider-awsutils

.PHONY: build
build: ## Build the provider
	go build -o $(BINARY) .

.PHONY: test
test: ## Run the tests against the fake AWS API
	go test ./... -timeout 10m

.PHONY: testacc
testacc: ## Also check that state written by the last SDKv2 release plans without changes
	TF_ACC=1 go test ./... -timeout 15m

.PHONY: lint
lint: ## Run golangci-lint
	golangci-lint run

.PHONY: fmt
fmt: ## Format the Go code and the examples
	golangci-lint fmt
	terraform fmt -recursive examples

.PHONY: docs
docs: ## Generate docs/ from the schema, templates/ and examples/
	rm -rf docs
	go generate ./...

.PHONY: validate-examples
validate-examples: build ## Validate every example with the built provider
	@rc="$$(mktemp)"; \
	printf 'provider_installation {\n  dev_overrides {\n    "viliampucik/awsutils" = "%s"\n  }\n  direct {}\n}\n' "$(CURDIR)" > "$$rc"; \
	status=0; \
	for dir in examples/provider examples/data-sources/* examples/resources/*; do \
		echo "==> $$dir"; \
		(cd "$$dir" && TF_CLI_CONFIG_FILE="$$rc" terraform validate -no-color) || status=1; \
	done; \
	rm -f "$$rc"; \
	exit $$status

.PHONY: help
help:
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "%-20s %s\n", $$1, $$2}'
