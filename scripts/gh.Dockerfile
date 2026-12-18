FROM debian:trixie-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      git git-lfs git-filter-repo gitleaks openssh-client ca-certificates ncurses-bin \
 && rm -rf /var/lib/apt/lists/*

RUN echo 'github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl' > /etc/ssh/ssh_known_hosts

RUN useradd -m -u 10001 mirror
USER mirror
