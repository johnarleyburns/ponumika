.PHONY: project ci-guards test-swift prototype hooks

# Regenerate Ponumika.xcodeproj (gitignored; XcodeGen is the source of truth).
project:
	scripts/generate-project.sh

ci-guards:
	scripts/check-ci-guards.sh

test-swift:
	swift test

# Build and serve the web prototype on http://localhost:8766
prototype:
	python3 prototype/build.py && node prototype/serve.js

hooks:
	scripts/install-hooks.sh
