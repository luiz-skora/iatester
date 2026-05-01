# IA Tester Lab

## Objetivos da Aplicação
O **IA Tester Lab** é uma plataforma educacional desenvolvida para o laboratório do curso "Rackeando pela Saúde". Seu objetivo principal é demonstrar aos alunos a diferença prática entre utilizar interfaces comerciais de chat e integrar APIs reais de Inteligência Artificial.

A aplicação permite:
*   **Testes Multiprovedor:** Disparar prompts simultâneos ou isolados para OpenAI, DeepSeek e Google Gemini.
*   **Controle de Parâmetros:** Ajuste fino de requisições através de *System Instructions*, *Temperature*, *Top P*, *Max Tokens* e formato de saída (Texto/JSON).
*   **Telemetria e Auditoria:** Captura e exibição de consumo de tokens (Estimados via Tiktoken vs. Reais da API), incluindo tokens de raciocínio (*reasoning tokens*).
*   **Processamento Assíncrono:** Uso de background jobs e WebSockets para streaming de respostas em tempo real, evitando bloqueio de I/O no servidor web.

## Tecnologias Utilizadas

**Backend & Infraestrutura:**
*   **Ruby 3.3.1** (Gerenciado via RVM 1.29.12)
*   **Ruby on Rails 8.1**
*   **PostgreSQL:** Banco de dados principal e motor para o ecossistema Solid.
*   **Solid Suite:**
    *   `solid_queue`: Gerenciamento de background jobs (processamento das requisições de IA).
    *   `solid_cable`: Adaptador de WebSockets para Action Cable (streaming de respostas).
    *   `solid_cache`: Armazenamento de cache em banco de dados.
*   **Ambiente de Execução:** Bare-metal na pasta de usuário (`iatester`), sem dependência estrita de Docker para o ambiente de desenvolvimento/homologação local.

**Frontend:**
*   **Hotwire:** Turbo (Frames e Streams) e Stimulus JS para reatividade SPA sem overhead de JavaScript.
*   **CSS:** Dart Sass (`dartsass-rails`).

**Autenticação & APIs:**
*   **Devise + OmniAuth:** Autenticação de usuários com integração Google OAuth2.
*   **Integrações de IA:**
    *   OpenAI (`ruby-openai`)
    *   DeepSeek (via client customizado herdando de OpenAI)
    *   Google Gemini (Integração nativa via `Net::HTTP` e SSE - Server-Sent Events)
    *   `tiktoken_ruby` (Estimativa de tokens locais).

## Guia de Instalação

### Pré-requisitos
*   RVM 1.29.12 com Ruby 3.3.1 instalado.
*   PostgreSQL em execução na porta 5432.
*   Usuário no PostgreSQL chamado `iatester` com permissões de criação de banco de dados.
    ```sql
    CREATE ROLE iatester WITH CREATEDB LOGIN PASSWORD 'sua_senha_do_postgres';
    ```
*   Git.

### 1. Clonar o Repositório
```bash
git clone https://github.com/luiz-skora/iatester.git
cd iatester
```
### 2. Instalar Dependencias
```bash
bundle install
```
### 3. Configurar Credenciais
A aplicação utiliza o sistema de credenciais criptografadas do Rails. Execute bin/rails credentials:edit e configure a estrutura.

```yaml
database:
  password: "sua_senha_do_postgres"

# Credenciais obtidas no Google Cloud Console (API & Services > Credentials)
google:
  client_id: "seu_client_id"
  client_secret: "seu_client_secret"

openai:
  api_key: "sua_api_key"

deepseek:
  api_key: "sua_api_key"

gemini:
  api_key: "sua_api_key"

smtp:
  user_name: "email_usuario_smtp"
  password: "senha_do_email"
```

### 4. Preparar o Banco de Dados
O Rails 8 com Solid Suite criará múltiplos bancos de dados (primary, queue, cable, cache) baseados no config/database.yml.

```bash
bin/rails db:prepare
```

### 5. Sincronizar Modelo de IA
Antes de iniciar a aplicação, é necessário popular a tabela AiModel com os modelos baseados em texto disponíveis nos provedores.

```bash
bin/rails ai:sync_configs
```

### Executar a Aplicação
Para rodar o servidor web (Puma), o processador de filas (Solid Queue) e o compilador CSS simultaneamente, utilize o script de desenvolvimento Procfile.dev.

```yaml
web: bin/rails server
css: bin/rails dartsass:watch
jobs: bundle exec rake solid_queue:start
```

Em seguida:
```bash
bin/dev
```

Acesse http://localhost:3000 (ou o host configurado).
