#!/usr/bin/env bash
# Mirrors .github/workflows/openapi-gen.yml: build the server and generate the
# OpenAPI spec with a matching Swashbuckle CLI. The project's workflow only
# generates the spec to a temp file (no upload/commit), so there is nothing to
# drop -- we keep the full work and write the spec to a build-local path.
set -euo pipefail

echo "--- dotnet restore"
dotnet restore

echo "--- build Kavita.Server"
dotnet build Kavita.Server/Kavita.Server.csproj --configuration Debug --no-restore --output "$PWD/openapi-build"

echo "--- read Swashbuckle.AspNetCore version"
version=$(grep -o '<PackageReference Include="Swashbuckle.AspNetCore"[^>]*Version="[^"]*"' Kavita.Services/Kavita.Services.csproj \
  | grep -o 'Version="[^"]*"' \
  | cut -d'"' -f2)
echo "Swashbuckle.AspNetCore version: $version"

echo "--- install matching Swashbuckle CLI"
mkdir -p openapi-tool
cd openapi-tool
dotnet new tool-manifest
dotnet tool install Swashbuckle.AspNetCore.Cli --version "$version"

echo "--- generate spec"
dotnet swagger tofile --output "$PWD/../openapi.generated.json" "$PWD/../openapi-build/Kavita.Server.dll" v1
echo "--- generated spec:"
ls -la "$PWD/../openapi.generated.json"
