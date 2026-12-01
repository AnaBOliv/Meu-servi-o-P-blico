-- 1. Conferir tabelas criadas.
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- 2. Conferir município inicial.
SELECT id, nome, uf, codigo_ibge
FROM municipio
ORDER BY nome;

-- 3. Conferir categorias.
SELECT id, nome, descricao
FROM categoria
ORDER BY nome;

-- 4. Exemplo de consulta para a futura tela de pesquisa.
-- Ainda não retorna serviços porque nenhum serviço real foi cadastrado.
SELECT
    s.id AS servico_id,
    s.nome AS servico,
    c.nome AS categoria,
    u.nome AS unidade,
    b.nome AS bairro,
    m.nome AS municipio
FROM servico s
JOIN categoria c ON c.id = s.categoria_id
JOIN servico_unidade su ON su.servico_id = s.id AND su.ativo = TRUE
JOIN unidade u ON u.id = su.unidade_id AND u.ativo = TRUE
JOIN municipio m ON m.id = u.municipio_id
LEFT JOIN bairro b ON b.id = u.bairro_id
WHERE s.ativo = TRUE
ORDER BY s.nome, u.nome;
