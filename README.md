# Práctica: dockerizar una aplicación web (Nginx + 2048) y publicarla en Docker Hub

Se crea una imagen de Docker con Nginx que sirve el juego estático 2048 (https://github.com/josejuansanchez/2048), se publica en Docker Hub y se despliega en una instancia EC2 de AWS con Docker Compose.

Repositorio: https://github.com/adas198780/practica-03-04R

Imagen en Docker Hub: https://hub.docker.com/r/ad4mmk/nginx-2048

## Estructura del repositorio

```
.
├── README.md
├── Dockerfile       # imagen con Nginx y el juego 2048
├── compose.yaml     # despliegue con la imagen publicada
└── images/          # capturas
```

## 1. Dockerfile

```dockerfile
FROM ubuntu:latest
ARG DEBIAN_FRONTEND=noninteractive
RUN apt update && apt install -y nginx git && rm -rf /var/lib/apt/lists/*
RUN rm -rf /var/www/html/* && git clone https://github.com/josejuansanchez/2048.git /var/www/html/
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

| Instrucción | Qué hace |
|---|---|
| `FROM ubuntu:latest` | Parte de la última imagen de Ubuntu. |
| `ARG DEBIAN_FRONTEND=noninteractive` | Evita preguntas interactivas durante la instalación. |
| `RUN apt update && apt install -y nginx git ...` | Instala Nginx y git. |
| `RUN rm -rf /var/www/html/* && git clone ...` | Vacía el directorio web de Nginx y clona el juego 2048 en `/var/www/html/`. |
| `EXPOSE 80` | Indica que Nginx usa el puerto 80. |
| `CMD ["nginx", "-g", "daemon off;"]` | Arranca Nginx en primer plano para que el contenedor siga en ejecución. |

## 2. Instalar Docker en la instancia EC2

Se usa la misma instancia de las prácticas anteriores. Se para Apache para liberar el puerto 80 y se instalan Docker y Docker Compose:

```bash
sudo systemctl stop apache2
sudo systemctl disable apache2
sudo apt update
sudo apt install -y docker.io docker-compose-v2
sudo docker --version
sudo docker compose version
```

![Docker instalado](images/01-docker-instalado.png)

## 3. Construir la imagen

```bash
cd ~
git clone https://github.com/adas198780/practica-03-04R.git
cd ~/practica-03-04R
cat Dockerfile
sudo docker build -t nginx-2048 .
sudo docker images
```

![Inicio de la construcción](images/02-build-inicio.png)

![Imagen construida](images/03-build-fin.png)

## 4. Etiquetar la imagen para Docker Hub

Se crean dos etiquetas, `1.0` y `latest`, con el nombre de usuario de Docker Hub (`ad4mmk`):

```bash
sudo docker tag nginx-2048 ad4mmk/nginx-2048:1.0
sudo docker tag nginx-2048 ad4mmk/nginx-2048:latest
sudo docker images
```

![Etiquetas de la imagen](images/04-tags.png)

## 5. Publicar la imagen en Docker Hub

Se crea un token de acceso en Docker Hub (Account settings > Personal access tokens, con permisos Read & Write) y se usa como contraseña:

```bash
sudo docker login -u ad4mmk
sudo docker push ad4mmk/nginx-2048:1.0
sudo docker push ad4mmk/nginx-2048:latest
```

![Login y push](images/05-login-push.png)

La imagen aparece en Docker Hub:

![Imagen en Docker Hub](images/06-docker-hub.png)

## 6. Desplegar con Docker Compose

El archivo `compose.yaml` usa la imagen publicada (sin `build`), mapea el puerto 80 y reinicia el contenedor si se para:

```yaml
services:
  web:
    image: ad4mmk/nginx-2048:1.0
    ports:
      - "80:80"
    restart: always
```

```bash
cat compose.yaml
sudo docker compose up -d
sudo docker compose ps
```

El puerto 80 estaba ocupado por Apache, así que hubo que pararlo (`sudo systemctl stop apache2`) antes de arrancar el contenedor.

![Docker Compose en marcha](images/07-compose.png)

## 7. Comprobación en el navegador

Al abrir `http://3.83.18.213` (la IP pública de la instancia) carga el juego 2048 servido por el contenedor.

![Juego 2048](images/08-juego.png)
