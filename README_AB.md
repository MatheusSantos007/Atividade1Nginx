# Tutorial 2: Teste de Carga com Apache Bench (ab) via Docker

Este tutorial mostra como usar o Apache Bench (ab) para realizar um teste de carga simples na nossa aplicação React/Nginx, tudo orquestrado com Docker Compose.

## 🎯 Objetivo

Vamos simular 1000 requisições à página Home da nossa aplicação de cafeteria, com uma concorrência de 10 usuários simultâneos, para ver como o servidor Nginx se comporta.

## 🛠️ Passo a Passo com Docker

Este guia assume que os serviços do `docker-compose.yml` já estão em execução (`docker-compose up -d`).

### Passo 1: O Serviço `ab_tester`

No nosso `docker-compose.yml`, definimos um serviço chamado `ab_tester`:

```yaml
services:
  # ... (serviço 'web') ...

  ab_tester:
    build:
      context: ./ab
    container_name: ab_tester
    depends_on:
      - web
    networks:
      - app-network
```

* `build: ./ab`: Aponta para a pasta com o `Dockerfile` que apenas instala o `apache2-utils` (que contém o `ab`).
* `depends_on: [web]`: Garante que o teste só possa rodar se o serviço `web` estiver pronto.
* `networks: [app-network]`: Coloca o testador na *mesma rede Docker* que a aplicação.

### Passo 2: Acessando o Alvo (Comunicação entre Containers)

O ponto mais importante é: como o container `ab_tester` acessa o container `web`?

Eles estão na mesma rede Docker. Graças a isso, o Docker fornece um DNS interno. O container `ab_tester` pode encontrar o container `web` simplesmente usando seu **nome de serviço**.

* ❌ **Não usamos:** `http://localhost:8080` (Isso aponta para a máquina *host*, não para o outro container)
* ✅ **Usamos:** `http://web/` (O Docker resolve `web` para o IP interno do container `web`, na porta 80, que é a porta que o Nginx expõe *dentro* da rede Docker).



### Passo 3: Executando o Teste de Carga

Para rodar o comando `ab` dentro do nosso container `ab_tester`, usamos o comando `docker-compose run`:

```bash
# docker-compose run [nome-do-serviço] [comando-a-ser-executado]
docker-compose run ab_tester -n 1000 -c 10 http://web/
```

Vamos quebrar o comando do `ab`:
* `docker-compose run ab_tester`: Inicia um novo container do serviço `ab_tester` e executa o comando que vem a seguir.
* `-n 1000`: Número total de **requisições** a serem feitas.
* `-c 10`: Nível de **concorrência** (quantos "usuários" simulados fazem requisições ao mesmo tempo).
* `http://web/`: O alvo. A página Home (raiz) do serviço `web`.

### Passo 4: Interpretando os Resultados (Exemplo)

Você verá um relatório parecido com este:

```
Connection Times (ms)
              min  mean[+/-sd] median   max
Connect:       0    1   0.4      1       2
Processing:    1    3   1.6      3      15
Waiting:       1    2   1.5      2      14
Total:         2    4   1.7      4      16

Percentage of the requests served within a certain time (ms)
  50%      4
  66%      5
  75%      5
  80%      6
  90%      7
  95%      8
  98%     10
  99%     13
 100%     16 (longest request)

...
Requests per second:    245.16 [#/sec] (mean)
Time per request:       40.790 [ms] (mean)
Time per request:       4.079 [ms] (mean, across all concurrent requests)
Transfer rate:          1267.34 [Kbytes/sec] received

Failed requests:        0
```

**Principais métricas:**
* **Requests per second (RPS):** `245.16`. Esta é a métrica mais importante. Significa que nosso setup lidou com ~245 requisições por segundo.
* **Failed requests:** `0`. Excelente! Nenhuma requisição falhou.
* **Time per request:** `40.790 [ms]` (média). O tempo médio que um usuário esperou pela resposta.