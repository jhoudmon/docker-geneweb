#!/usr/bin/env bash
set -e

# Get latest geneweb source code from github
git clone https://github.com/geneweb/geneweb /home/geneweb/source
cd /home/geneweb/source
git checkout bad0f3b3df72297595b92ce7ba8bc8c6937f9c2c

# Init opam and switch to OCaml 4.12.1
opam init --yes --disable-sandboxing
opam switch create 4.12.1 --yes
eval $(opam env)

# Install geneweb dependencies
opam install --yes camlp5.8.00.04
opam install --yes --deps-only .
    

# Build geneweb from source
ocaml ./configure.ml --sosa-zarith
make distrib