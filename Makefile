.PHONY: install dev build serve clean

install:
	cd docs && npm install --no-audit --no-fund

dev:
	cd docs && npm run dev

build:
	./build.sh

serve: build
	cd dist && python3 -m http.server 8080

clean:
	rm -rf dist docs/dist docs/node_modules
