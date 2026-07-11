FROM sickcodes/docker-osx:latest

# Run in headless mode
ENV HEADLESS=true
ENV NOPICKER=true

# Copy the start script to the container
COPY scripts/start.sh /home/arch/start.sh

# Make sure it's executable
RUN sudo chmod +x /home/arch/start.sh

# Note: The start.sh script might need adjustments to run seamlessly inside the Docker-OSX environment,
# such as ensuring dependencies like curl or tar are available, though they usually are on macOS.
