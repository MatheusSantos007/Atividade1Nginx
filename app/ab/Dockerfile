FROM alpine:latest

# Instala o apache2-utils, que contém a ferramenta 'ab' (Apache Bench)
RUN apk add --no-cache apache2-utils

# Define o 'ab' como ponto de entrada padrão para facilitar
ENTRYPOINT ["ab"]