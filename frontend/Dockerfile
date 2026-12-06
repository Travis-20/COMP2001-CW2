FROM nginx:stable-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY *.html /usr/share/nginx/html/
COPY css/ /usr/share/nginx/html/css/
COPY js/ /usr/share/nginx/html/js/

RUN sed -i 's|http://127.0.0.1:8000|/api|g' /usr/share/nginx/html/js/*.js

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
