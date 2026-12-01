# Modelo lógico — Meu Serviço Público

## 1. Convenções

- Chaves primárias: `id`.
- Chaves estrangeiras: identificadas pelo sufixo `_id`.
- Datas e horários: `TIMESTAMPTZ`.
- Campos textuais: `VARCHAR` para valores limitados e `TEXT` para descrições.
- Exclusão lógica: campos `ativo` nas entidades principais para evitar apagar registros históricos por engano.

## 2. Relações (tabelas)

### MUNICIPIO
`municipio(id PK, nome, uf, codigo_ibge, ativo, criado_em, atualizado_em)`

### BAIRRO
`bairro(id PK, municipio_id FK, nome, ativo, criado_em, atualizado_em)`

### CATEGORIA
`categoria(id PK, nome, descricao, ativo, criado_em, atualizado_em)`

### SERVICO
`servico(id PK, categoria_id FK, nome, descricao, orientacoes, ativo, criado_em, atualizado_em)`

### UNIDADE
`unidade(id PK, municipio_id FK, bairro_id FK opcional, nome, tipo_unidade, logradouro, numero, complemento, cep, referencia, ativo, criado_em, atualizado_em)`

A aplicação deve garantir que o bairro escolhido pertença ao mesmo município da unidade. Essa regra é reforçada pelo banco por meio de uma chave estrangeira composta.

### CONTATO_UNIDADE
`contato_unidade(id PK, unidade_id FK, tipo, valor, observacao, principal, ativo, criado_em, atualizado_em)`

### SERVICO_UNIDADE
`servico_unidade(servico_id PK/FK, unidade_id PK/FK, observacao, ativo, criado_em, atualizado_em)`

Tabela associativa que resolve o relacionamento N:N entre serviço e unidade.

### FONTE_OFICIAL
`fonte_oficial(id PK, titulo, url, orgao_responsavel, tipo_fonte, consultada_em, observacao, ativo, criado_em, atualizado_em)`

### SERVICO_FONTE
`servico_fonte(servico_id PK/FK, fonte_id PK/FK)`

### UNIDADE_FONTE
`unidade_fonte(unidade_id PK/FK, fonte_id PK/FK)`

## 3. Diagrama lógico

```mermaid
erDiagram
    MUNICIPIO {
        bigint id PK
        varchar nome
        char uf
        varchar codigo_ibge UK
        boolean ativo
    }
    BAIRRO {
        bigint id PK
        bigint municipio_id FK
        varchar nome
        boolean ativo
    }
    CATEGORIA {
        bigint id PK
        varchar nome UK
        text descricao
        boolean ativo
    }
    SERVICO {
        bigint id PK
        bigint categoria_id FK
        varchar nome
        text descricao
        text orientacoes
        boolean ativo
    }
    UNIDADE {
        bigint id PK
        bigint municipio_id FK
        bigint bairro_id FK
        varchar nome
        varchar tipo_unidade
        varchar logradouro
        varchar numero
        varchar complemento
        varchar cep
        text referencia
        boolean ativo
    }
    CONTATO_UNIDADE {
        bigint id PK
        bigint unidade_id FK
        varchar tipo
        varchar valor
        varchar observacao
        boolean principal
        boolean ativo
    }
    SERVICO_UNIDADE {
        bigint servico_id PK, FK
        bigint unidade_id PK, FK
        text observacao
        boolean ativo
    }
    FONTE_OFICIAL {
        bigint id PK
        varchar titulo
        text url
        varchar orgao_responsavel
        varchar tipo_fonte
        date consultada_em
        text observacao
        boolean ativo
    }
    SERVICO_FONTE {
        bigint servico_id PK, FK
        bigint fonte_id PK, FK
    }
    UNIDADE_FONTE {
        bigint unidade_id PK, FK
        bigint fonte_id PK, FK
    }
    MUNICIPIO ||--o{ BAIRRO : possui
    MUNICIPIO ||--o{ UNIDADE : localiza
    BAIRRO o|--o{ UNIDADE : contem
    CATEGORIA ||--o{ SERVICO : classifica
    SERVICO ||--o{ SERVICO_UNIDADE : vincula
    UNIDADE ||--o{ SERVICO_UNIDADE : vincula
    UNIDADE ||--o{ CONTATO_UNIDADE : possui
    SERVICO ||--o{ SERVICO_FONTE : referencia
    FONTE_OFICIAL ||--o{ SERVICO_FONTE : referencia
    UNIDADE ||--o{ UNIDADE_FONTE : referencia
    FONTE_OFICIAL ||--o{ UNIDADE_FONTE : referencia
```

## 4. Normalização

O modelo foi organizado para reduzir redundância e manter os dados consistentes:

- **1FN:** cada campo armazena um valor; vários telefones não ficam agrupados em uma única coluna.
- **2FN:** a tabela associativa `servico_unidade` possui chave composta, e os atributos adicionais dependem da combinação serviço/unidade.
- **3FN:** categoria, município, bairro, contato e fonte oficial são entidades próprias; seus nomes e descrições não são repetidos em cada serviço ou unidade.

## 5. Índices planejados

- Nome de serviço para pesquisa.
- Categoria do serviço para filtro.
- Município e bairro para localização.
- Chaves estrangeiras das tabelas associativas.
- URL da fonte oficial para evitar duplicidade.

A busca textual inicial pode usar `ILIKE`; se o volume crescer, pode ser avaliado índice trigram (`pg_trgm`) ou busca textual do PostgreSQL.
