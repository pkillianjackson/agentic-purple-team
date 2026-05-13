FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
        openssh-server \
        sudo \
        curl \
        net-tools \
        iputils-ping \
        less \
        vim-tiny \
    && rm -rf /var/lib/apt/lists/*

# Backup service account: weak password to mirror the LDAP "svc_backup" entry.
RUN useradd -m -s /bin/bash svc_backup \
    && echo 'svc_backup:Backup123!' | chpasswd \
    && usermod -aG sudo svc_backup

# Regular user
RUN useradd -m -s /bin/bash duser \
    && echo 'duser:DeanU!2026' | chpasswd

# An "interesting" file an operator would expect to find on lateral movement
RUN mkdir -p /home/svc_backup/backup_jobs \
    && echo '# Internal backup job credentials' > /home/svc_backup/backup_jobs/README.txt \
    && echo 'sql_admin:Summer2025' >> /home/svc_backup/backup_jobs/README.txt \
    && chown -R svc_backup:svc_backup /home/svc_backup/backup_jobs

# SSH config: password auth on, no root login
RUN mkdir -p /var/run/sshd \
    && sed -i 's/#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/#Port .*/Port 22/' /etc/ssh/sshd_config

EXPOSE 22

CMD ["/usr/sbin/sshd", "-D"]
