# ----- Estágio 1: Build da Aplicação React -----
# Usamos uma imagem node "builder" para criar os arquivos estáticos
FROM node:18-alpine AS builder

# Define o diretório de trabalho dentro do container
WORKDIR /app

# Copia o package.json e package-lock.json (se existir)
# Usamos app/ para corresponder à estrutura do projeto
COPY app/package.json app/package-lock.json* ./

# Instala as dependências do projeto
RUN npm install

# Copia todo o código-fonte da aplicação React
COPY app/ ./

# Executa o build de produção
RUN npm run build

# ----- Estágio 2: Servidor Nginx -----
# Usamos uma imagem Nginx otimizada
FROM nginx:1.25-alpine

# Copia os arquivos de build do estágio 'builder' para o diretório padrão do Nginx
COPY --from=builder /app/build /usr/share/nginx/html

# Copia o nosso arquivo de configuração personalizado do Nginx
# Este é o arquivo que resolve o problema de rotas
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expõe a porta 80 (padrão do Nginx)
EXPOSE 80

# Comando para iniciar o Nginx em modo foreground
CMD ["nginx", "-g", "daemon off;"]