# debian:trixie-20251103
FROM docker.io/debian@sha256:01a723bf5bfb21b9dda0c9a33e0538106e4d02cce8f557e118dd61259553d598

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]
USER root
ENV HOME=/root

RUN apt-get update \
    && apt-get install --no-install-recommends -y curl=8.14.* ca-certificates=2025* gnupg=2.4.* \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN curl https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash -s -- -i /opt/yc -n \
    && ln -s /opt/yc/bin/yc /usr/bin/yc

RUN curl -L -s https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=VERSION_CODENAME=).*' /etc/os-release || lsb_release -cs) main" \
        | tee /etc/apt/sources.list.d/hashicorp.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends terraform \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --chmod=700 ./terragrunt-installer.sh /tmp/terragrunt-installer.sh
COPY --chmod=444 ./terraformrc "$HOME/.terraformrc"

RUN /tmp/terragrunt-installer.sh \
    && rm /tmp/terragrunt-installer.sh

SHELL ["/bin/bash", "-c"]
