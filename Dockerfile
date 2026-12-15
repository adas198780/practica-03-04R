FROM ubuntu:latest
ARG DEBIAN_FRONTEND=noninteractive
RUN apt update && apt install -y nginx git && rm -rf /var/lib/apt/lists/*
RUN rm -rf /var/www/html/* && git clone https://github.com/josejuansanchez/2048.git /var/www/html/
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
