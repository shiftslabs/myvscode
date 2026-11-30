FROM codercom/code-server:latest

# Pre-install Kilo Code permanently into the container image
RUN code-server --install-extension kilocode.kilo-code

# Copy startup script and make it executable
COPY start.sh /usr/local/bin/start.sh
USER root
RUN chmod +x /usr/local/bin/start.sh
USER coder

EXPOSE 8080
CMD ["/usr/local/bin/start.sh"]
