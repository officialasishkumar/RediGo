.PHONY: build test run-local run bash clean

# Build the server binary into ./bin/redigo
build:
	go build -o bin/redigo .

# Run the full test suite
test:
	go test ./...

# Run the server directly on the host
run-local:
	go run .

# Run the server inside a golang:1.25 container (no host Go required)
run:
	docker run --rm -it \
		-v $(PWD):/app \
		-w /app \
		-p 7379:7379 \
		golang:1.25 \
		go run .

# Drop into a bash shell inside the same container
bash:
	docker run --rm -it \
		-v $(PWD):/app \
		-w /app \
		golang:1.25 \
		bash

# Remove build artifacts and AOF dumps
clean:
	rm -f bin/redigo *.aof
