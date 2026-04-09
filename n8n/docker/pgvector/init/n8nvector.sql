CREATE ROLE n8nvector WITH SUPERUSER LOGIN PASSWORD 'n8nvector';
CREATE DATABASE n8nvector;
GRANT ALL PRIVILEGES ON DATABASE n8nvector TO n8nvector;

CREATE EXTENSION vector;

-- Configure vector size for your LLM embeddings (default set to: 1024)
CREATE TABLE items (id bigserial PRIMARY KEY, embedding vector(1024));
