FROM node:20-slim
RUN npx -y playwright install --with-deps chromium
CMD ["npx", "-y", "@playwright/mcp@latest", "--port", "8931", "--headless", "--browser", "chromium", "--host", "0.0.0.0", "--allowed-hosts", "localhost,127.0.0.1,172.23.0.1:8931"]
