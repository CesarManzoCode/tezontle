.PHONY: check

# Single check entry point: formatting and tests. Before the Cargo workspace exists there is nothing to check.
check:
	@if [ -f Cargo.toml ]; then \
		cargo fmt --all --check && cargo test --workspace; \
	else \
		echo "check: no Cargo workspace yet"; \
	fi
