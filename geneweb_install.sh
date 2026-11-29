#!/usr/bin/env bash
set -e

# Get latest geneweb source code from github
git clone https://github.com/geneweb/geneweb /home/geneweb/source
cd /home/geneweb/source
git checkout v7.1-beta

# Init opam and switch to OCaml 4.12.1
opam init --bare --yes --disable-sandboxing  # --bare : pas d’environnement par défaut (dernière version d’OCaml), inutile
opam switch create 4.14.1 ocaml-base-compiler.4.14.1 --yes
eval $(opam env)

# Install geneweb dependencies
opam install --yes camlp5.8.00.04
opam install --yes --deps-only .
    

# Build geneweb from source
ocaml ./configure.ml --sosa-zarith
make distrib