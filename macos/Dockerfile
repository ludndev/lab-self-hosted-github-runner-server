# SHA 256 of latest image at 2026-07-11
FROM sickcodes/docker-osx@sha256:3a3c82c79bc4e73531f819ccdfa4053b3084efd7c1f645678dbf8b4b3a24369c

# Run in headless mode
ENV HEADLESS=true
ENV NOPICKER=true

# Copy the start script to the container
COPY scripts/start.sh /home/arch/start.sh

# Make sure it's executable
RUN sudo chmod +x /home/arch/start.sh

# Note: The start.sh script might need adjustments to run seamlessly inside the Docker-OSX environment,
# such as ensuring dependencies like curl or tar are available, though they usually are on macOS.
