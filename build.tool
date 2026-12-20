#!/bin/bash
cd "$(dirname "$0")"
echo "Building Extract-Background..."
if swiftc -O Extract-Background.swift -o Extract-Background; then
    echo "OK: $(pwd)/Extract-Background"
else
    echo "Build failed"
fi

