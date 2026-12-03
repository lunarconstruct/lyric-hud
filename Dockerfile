# start with the base python image
FROM python:3.12-slim

# set the working directory within the container
WORKDIR /app

# install system dependencies (bash and php)
RUN apt-get update \ 
    && apt-get install -y --no-install-recommends bash php-cli \
    && rm -rf /var/lib/apt/lists/*

# bring in the python requirements file and install the dependencies
COPY server/requirements.txt .
RUN pip install -r requirements.txt

# bring in the rest of the application code
COPY server/ .

# expose the port the app runs on
EXPOSE 42069

# run the startup script
CMD ["bash", "start.sh"]