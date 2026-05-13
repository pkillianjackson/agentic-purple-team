FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
        bash \
        curl \
        wget \
        git \
        jq \
        python3 \
        python3-pip \
        python3-venv \
        ldap-utils \
        nmap \
        ncat \
        netcat-openbsd \
        sshpass \
        openssh-client \
        hydra \
        smbclient \
        less \
        vim-tiny \
        ca-certificates \
        dnsutils \
        iputils-ping \
        net-tools \
    && rm -rf /var/lib/apt/lists/*

# Python tooling commonly used in purple-team work.
# Note: netexec/nxc requires Python >= 3.11 and is not available on the
# ubuntu:22.04 base. The demo flow does not require it; if you want it,
# switch the FROM line to ubuntu:24.04 and add `nxc` to this list.
RUN pip3 install --no-cache-dir \
        impacket \
        ldap3 \
        pyyaml

# Atomic Red Team — for the T1059.x style demonstrations
RUN git clone --depth=1 https://github.com/redcanaryco/atomic-red-team.git /opt/atomic-red-team

# Helpful aliases for the operator
RUN echo 'alias ll="ls -la"' >> /root/.bashrc \
    && echo 'export PS1="\[\e[31m\]operator@attacker\[\e[0m\]:\w# "' >> /root/.bashrc \
    && echo 'cat /engagement/scripts/banner.txt 2>/dev/null || true' >> /root/.bashrc

WORKDIR /engagement

CMD ["/bin/bash"]
