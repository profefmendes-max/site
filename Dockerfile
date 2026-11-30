# Imagem usada pelo Easypanel para publicar o site (nginx servindo o index.html na porta 80)
FROM nginx:1.27-alpine
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 80
