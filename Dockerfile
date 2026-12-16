FROM node:24


# We don't need the standalone Chromium
ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD true

# Install Google Chrome Stable and fonts
# Note: this installs the necessary libs to make the browser work with Puppeteer.
# The upgrade step applies Debian security updates the base image predates. A
# cached copy of this layer keeps old packages until this command changes.
# Change CHROME_REFRESH to rebuild it when a Chrome or Debian security fix is out.
ARG CHROME_REFRESH=2026-12-16
RUN : "chrome refresh ${CHROME_REFRESH}" && \
  apt-get update && apt-get upgrade -y && apt-get install gnupg wget -y && \
  wget --quiet --output-document=- https://dl-ssl.google.com/linux/linux_signing_key.pub | gpg --dearmor > /etc/apt/trusted.gpg.d/google-archive.gpg && \
  sh -c 'echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" >> /etc/apt/sources.list.d/google.list' && \
  apt-get update && \
  apt-get install google-chrome-stable -y --no-install-recommends && \
  rm -rf /var/lib/apt/lists/*

# Set the working directory in the container
WORKDIR /app

# Copy package.json and package-lock.json to the container
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy the rest of the application code to the container
COPY . .

# Expose the port that your application will run on
EXPOSE 3000

# Set environment variables
ENV CHROME_EXECUTABLE_PATH=/usr/bin/google-chrome
# Run as the image's unprivileged "node" user so Chrome can keep its sandbox.
# Chrome will not start as root unless the sandbox is disabled (--no-sandbox).
USER node

# Command to start your application
CMD ["node", "cluster.js"]
