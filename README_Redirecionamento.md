# Tutorial 1: Configurando Rotas ReactJS no Nginx com Docker

Este tutorial detalha como configurar o Nginx para servir uma aplicação React (criada com React Router) corretamente, evitando os comuns erros 404 ao atualizar a página ou acessar uma rota interna diretamente.

## 🎯 O Problema

Aplicações de página única (SPA) como o React usam roteamento do lado do cliente. Quando você acessa `http://meusite.com/login`, o Nginx (por padrão) procura por um arquivo chamado `login` ou um diretório `/login` no servidor. Como esse arquivo não existe (é uma rota virtual do React), o Nginx retorna um erro **404 Not Found**.

## 💡 A Solução

A solução é instruir o Nginx para que, se ele não encontrar o arquivo ou diretório solicitado, ele deve, em vez de falhar, servir o arquivo `index.html` principal. A aplicação React irá então carregar, ler a URL (`/login`) e o React Router exibirá o componente correto.

Isso é feito com a diretiva `try_files` no Nginx.



## 🛠️ Passo a Passo com Docker

Este guia assume que você está usando a estrutura de projeto e os arquivos `docker-compose.yml`, `web.Dockerfile` e `nginx.conf` definidos no repositório `Atividade1Nginx`.

### Passo 1: O `web.Dockerfile` (Multi-stage)

Nosso `web.Dockerfile` faz duas coisas:
1.  **Estágio 1 (builder):** Usa uma imagem `node` para instalar as dependências (`npm install`) e buildar a aplicação React (`npm run build`).
2.  **Estágio 2 (final):** Usa uma imagem `nginx` leve, copia os arquivos estáticos do *build* (do estágio 1) e, o mais importante, copia nosso `nginx.conf` personalizado.

### Passo 2: O `nginx.conf` (A Configuração Chave)

O coração da solução está neste arquivo:

```nginx
server {
    listen 80;
    root /usr/share/nginx/html;
    index index.html;

    location / {
        # 1. Tenta $uri (o arquivo exato)
        # 2. Tenta $uri/ (o diretório)
        # 3. Se falhar, serve /index.html
        try_files $uri $uri/ /index.html;
    }
}
```

A linha `try_files $uri $uri/ /index.html;` garante que qualquer requisição que não seja um arquivo estático existente (como `styles.css` ou `logo.png`) seja redirecionada para o `index.html`, permitindo que o React Router assuma o controle.

### Passo 3: Subindo os Serviços com Docker Compose

Com todos os arquivos no lugar, execute o seguinte comando no terminal, na raiz do projeto:

```bash
# Constrói as imagens e sobe os containers em background (-d)
docker-compose up -d --build
```

### Passo 4: Verificando

1.  Acesse `http://localhost:8080` no seu navegador. Você deve ver a página inicial da sua aplicação de cafeteria.
2.  Navegue para uma rota interna (ex: `/cardapio`).
3.  **Teste Final:** Atualize a página (F5) enquanto estiver em `http://localhost:8080/cardapio`. A página deve recarregar corretamente, sem um erro 404.