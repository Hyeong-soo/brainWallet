SCHEME = BrainWallet
DESTINATION = platform=iOS Simulator,name=iPhone 16

.PHONY: generate build test-core test-app test clean

generate:
	xcodegen generate

build: generate
	xcodebuild build \
		-project BrainWallet.xcodeproj \
		-scheme $(SCHEME) \
		-destination '$(DESTINATION)' \
		-quiet

test-core:
	cd Packages/BrainWalletCore && swift test

test-app: generate
	xcodebuild test \
		-project BrainWallet.xcodeproj \
		-scheme $(SCHEME) \
		-destination '$(DESTINATION)' \
		-quiet

test: test-core test-app

clean:
	rm -rf DerivedData/ .build/
	cd Packages/BrainWalletCore && rm -rf .build/
