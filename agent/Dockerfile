FROM rockylinux:9

RUN dnf install -y \
      https://yum.puppet.com/puppet-release-el-9.noarch.rpm \
      ca-certificates \
    && dnf install -y puppet-agent procps-ng \
    && dnf clean all

COPY run-agent.sh /usr/local/bin/run-agent
RUN chmod 0755 /usr/local/bin/run-agent

ENTRYPOINT ["/usr/local/bin/run-agent"]
