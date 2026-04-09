FROM n8nio/runners:stable
USER root

COPY config/n8n-task-runners.json /etc/n8n-task-runners.json

RUN chown runner:runner /etc/n8n-task-runners.json && \
    chmod 644 /etc/n8n-task-runners.json

USER runner
