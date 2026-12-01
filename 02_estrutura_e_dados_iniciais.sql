-- Execute este arquivo conectado ao banco meu_servico_publico.

CREATE TABLE municipio (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    uf CHAR(2) NOT NULL,
    codigo_ibge VARCHAR(7) UNIQUE,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_municipio_uf CHECK (uf ~ '^[A-Z]{2}$')
);

CREATE TABLE bairro (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    municipio_id BIGINT NOT NULL REFERENCES municipio(id) ON DELETE RESTRICT,
    nome VARCHAR(120) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_bairro_municipio_nome UNIQUE (municipio_id, nome),
    CONSTRAINT uq_bairro_id_municipio UNIQUE (id, municipio_id)
);

CREATE TABLE categoria (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_categoria_nome CHECK (BTRIM(nome) <> '')
);

CREATE TABLE servico (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    categoria_id BIGINT NOT NULL REFERENCES categoria(id) ON DELETE RESTRICT,
    nome VARCHAR(180) NOT NULL,
    descricao TEXT,
    orientacoes TEXT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_servico_nome CHECK (BTRIM(nome) <> '')
);

CREATE TABLE unidade (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    municipio_id BIGINT NOT NULL REFERENCES municipio(id) ON DELETE RESTRICT,
    bairro_id BIGINT,
    nome VARCHAR(180) NOT NULL,
    tipo_unidade VARCHAR(100),
    logradouro VARCHAR(180),
    numero VARCHAR(30),
    complemento VARCHAR(120),
    cep VARCHAR(9),
    referencia TEXT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_unidade_nome CHECK (BTRIM(nome) <> ''),
    CONSTRAINT ck_unidade_cep CHECK (cep IS NULL OR cep ~ '^[0-9]{5}-?[0-9]{3}$'),
    CONSTRAINT fk_unidade_bairro_municipio
        FOREIGN KEY (bairro_id, municipio_id)
        REFERENCES bairro (id, municipio_id)
        ON DELETE RESTRICT
);

CREATE TABLE contato_unidade (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    unidade_id BIGINT NOT NULL REFERENCES unidade(id) ON DELETE CASCADE,
    tipo VARCHAR(20) NOT NULL,
    valor VARCHAR(250) NOT NULL,
    observacao VARCHAR(180),
    principal BOOLEAN NOT NULL DEFAULT FALSE,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_contato_tipo CHECK (tipo IN ('telefone', 'whatsapp', 'email', 'site', 'outro')),
    CONSTRAINT ck_contato_valor CHECK (BTRIM(valor) <> '')
);

CREATE TABLE servico_unidade (
    servico_id BIGINT NOT NULL REFERENCES servico(id) ON DELETE RESTRICT,
    unidade_id BIGINT NOT NULL REFERENCES unidade(id) ON DELETE RESTRICT,
    observacao TEXT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (servico_id, unidade_id)
);

CREATE TABLE fonte_oficial (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    url TEXT NOT NULL UNIQUE,
    orgao_responsavel VARCHAR(180),
    tipo_fonte VARCHAR(30) NOT NULL DEFAULT 'pagina',
    consultada_em DATE,
    observacao TEXT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_fonte_titulo CHECK (BTRIM(titulo) <> ''),
    CONSTRAINT ck_fonte_url CHECK (url ~* '^https?://'),
    CONSTRAINT ck_fonte_tipo CHECK (tipo_fonte IN ('pagina', 'documento', 'portal', 'outro'))
);

CREATE TABLE servico_fonte (
    servico_id BIGINT NOT NULL REFERENCES servico(id) ON DELETE CASCADE,
    fonte_id BIGINT NOT NULL REFERENCES fonte_oficial(id) ON DELETE RESTRICT,
    PRIMARY KEY (servico_id, fonte_id)
);

CREATE TABLE unidade_fonte (
    unidade_id BIGINT NOT NULL REFERENCES unidade(id) ON DELETE CASCADE,
    fonte_id BIGINT NOT NULL REFERENCES fonte_oficial(id) ON DELETE RESTRICT,
    PRIMARY KEY (unidade_id, fonte_id)
);

-- Índices para filtros, relacionamentos e consultas frequentes.
CREATE INDEX idx_bairro_municipio ON bairro(municipio_id);
CREATE INDEX idx_servico_categoria ON servico(categoria_id);
CREATE INDEX idx_servico_nome ON servico(nome);
CREATE INDEX idx_unidade_municipio_bairro ON unidade(municipio_id, bairro_id);
CREATE INDEX idx_contato_unidade ON contato_unidade(unidade_id);
CREATE INDEX idx_servico_unidade_unidade ON servico_unidade(unidade_id);
CREATE INDEX idx_servico_fonte_fonte ON servico_fonte(fonte_id);
CREATE INDEX idx_unidade_fonte_fonte ON unidade_fonte(fonte_id);

-- Dados iniciais de referência: município do Rio de Janeiro e categorias.
INSERT INTO municipio (nome, uf, codigo_ibge)
VALUES ('Rio de Janeiro', 'RJ', '3304557')
ON CONFLICT (codigo_ibge) DO NOTHING;

INSERT INTO categoria (nome, descricao) VALUES
    ('Saúde', 'Serviços municipais relacionados à saúde.'),
    ('Educação', 'Serviços municipais relacionados à educação.'),
    ('Assistência social', 'Serviços de orientação e assistência social.'),
    ('Meio ambiente', 'Serviços municipais relacionados ao meio ambiente e limpeza urbana.'),
    ('Cultura e lazer', 'Serviços, equipamentos e atividades culturais e de lazer.'),
    ('Transporte e mobilidade', 'Informações e serviços municipais de mobilidade urbana.')
ON CONFLICT (nome) DO NOTHING;

-- Atualiza automaticamente o campo atualizado_em.
CREATE OR REPLACE FUNCTION atualizar_data_modificacao()
RETURNS TRIGGER AS $$
BEGIN
    NEW.atualizado_em = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
DECLARE
    tabela TEXT;
BEGIN
    FOREACH tabela IN ARRAY ARRAY[
        'municipio', 'bairro', 'categoria', 'servico', 'unidade',
        'contato_unidade', 'servico_unidade', 'fonte_oficial'
    ]
    LOOP
        EXECUTE FORMAT(
            'CREATE TRIGGER trg_%I_atualizado_em
             BEFORE UPDATE ON %I
             FOR EACH ROW EXECUTE FUNCTION atualizar_data_modificacao()',
            tabela, tabela
        );
    END LOOP;
END;
$$;
