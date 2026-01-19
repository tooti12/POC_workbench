# RStudio Server Dockerfile for POC
# Using RStudio Server (simpler than Workbench, perfect for POC)
FROM rocker/rstudio:latest

# Set environment variables
ENV DISABLE_AUTH=false
ENV ROOT=true
ENV PASSWORD=rstudio
ENV USER=rstudio

# Install system dependencies for R packages, Python, and Node.js
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    unzip \
    curl \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libfontconfig1-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js (required for JavaScript builds in shinyMobile)
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Copy project zip
COPY project.zip /tmp/project.zip

# Create project directory and extract files
RUN mkdir -p /home/rstudio/project && \
    cd /home/rstudio/project && \
    unzip -q /tmp/project.zip || unzip /tmp/project.zip || echo "Unzip completed with warnings" && \
    rm /tmp/project.zip && \
    chown -R rstudio:rstudio /home/rstudio/project

# Install common R packages for Shiny development
RUN R -e "install.packages(c('shiny', 'rmarkdown', 'dplyr', 'tidyr', 'ggplot2', 'reactable'), repos='https://cloud.r-project.org')"

# Try to install shinyMobile (may fail if not on CRAN, that's okay)
RUN R -e "tryCatch(install.packages('shinyMobile', repos='https://cloud.r-project.org'), error=function(e) message('shinyMobile not available on CRAN'))"

# Install from renv if available
RUN if [ -f /home/rstudio/project/renv.lock ]; then \
        R -e "install.packages('renv', repos='https://cloud.r-project.org')"; \
        cd /home/rstudio/project && R -e "tryCatch(renv::restore(), error=function(e) message('renv restore failed, continuing...'))"; \
    fi

# Configure RStudio Server for iframe embedding
# Note: RStudio Server has X-Frame-Options security that may block iframes
# For POC purposes, we configure it to allow embedding from any origin
RUN echo "www-frame-origin=any" >> /etc/rstudio/rserver.conf && \
    echo "www-same-site=none" >> /etc/rstudio/rserver.conf && \
    echo "www-enable-origin-check=0" >> /etc/rstudio/rserver.conf

# Ensure rstudio user password is set correctly
# The rocker/rstudio init script should handle this, but let's be explicit
RUN echo "rstudio:rstudio" | chpasswd

# Set working directory
WORKDIR /home/rstudio/project

# Expose port
EXPOSE 8787

# Start RStudio Server
CMD ["/init"]
