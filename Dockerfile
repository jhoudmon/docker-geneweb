# Image GeneWeb, construite sur le NAS. Debian plutôt qu'Alpine : le moteur Docker de Container Station rejette des
# appels système récents employés par musl (ninapsy-app, deploy/README.md, « Principes »). Images de base en version
# datée exacte, suivies par Dependabot ; reconstruire chaque mois pour les correctifs du système.
FROM debian:trixie-20261218 AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential ca-certificates curl git m4 patch rsync unzip opam pkg-config \
        libgmp-dev libpcre2-dev perl libipc-system-simple-perl libstring-shellquote-perl \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m geneweb
USER geneweb
COPY --chown=geneweb:geneweb geneweb_install.sh /home/geneweb/
RUN chmod a+x /home/geneweb/geneweb_install.sh && /home/geneweb/geneweb_install.sh

FROM debian:trixie-20261218-slim

RUN apt-get update && apt-get install -y --no-install-recommends libgmp10 libpcre2-8-0 \
    && rm -rf /var/lib/apt/lists/*

COPY bin/*.sh /usr/local/bin/
RUN chmod a+x /usr/local/bin/*.sh

RUN useradd -u 1001 -m geneweb

RUN mkdir -p /opt/geneweb/distribution /opt/geneweb/logs && chown -R geneweb:geneweb /opt/geneweb
COPY --from=builder --chown=geneweb:geneweb /home/geneweb/source/distribution /opt/geneweb/distribution
COPY --chown=geneweb:geneweb bin/gwd /opt/geneweb/distribution/
RUN chmod a+x /opt/geneweb/distribution/gwd

# gwd (le site) ; gwsetup (l'administration des bases), lancé seulement à la demande
EXPOSE 2317
EXPOSE 2316

USER geneweb

ENTRYPOINT ["main.sh"]
CMD ["start-portal"]
