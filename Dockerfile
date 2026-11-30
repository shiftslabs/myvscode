FROM codercom/code-server:latest
RUN code-server --install-extension kilocode.kilo-code
EXPOSE 8080
CMD ["code-server", "--bind-addr", "0.0.0.0:8080", "--auth", "password"]
