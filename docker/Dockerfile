FROM python:3.12-slim
WORKDIR /app
RUN pip install flask
COPY app.py .
COPY index.html /app/templates/index.html
ENV FLASK_APP=app.py
ENV FLASK_ENV=production
EXPOSE 8080
CMD ["flask", "run", "--host=0.0.0.0", "--port=8080"]
