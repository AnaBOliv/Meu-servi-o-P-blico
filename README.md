# Meu Serviço Público

Projeto acadêmico de consulta a serviços públicos municipais, com início no município do Rio de Janeiro (RJ).

## Objetivo

Permitir que a população pesquise serviços públicos por nome e categoria, filtre unidades por bairro e consulte endereço, contatos e links para fontes oficiais.

## Escopo funcional inicial

- Pesquisa por nome do serviço.
- Filtro por categoria.
- Filtro por bairro.
- Exibição de unidades que oferecem cada serviço.
- Endereço e contatos das unidades.
- Links para fontes oficiais.
- Estrutura preparada para incluir outros municípios no futuro.

## Modelo de dados

O modelo separa:
- **Serviço:** o que a população procura.
- **Unidade:** local físico que presta o serviço.
- **Categoria:** classificação do serviço.
- **Bairro e município:** localização da unidade.
- **Contato:** telefone, e-mail, WhatsApp ou site da unidade.
- **Fonte oficial:** página/documento oficial que comprova ou complementa os dados.

Um serviço pode ser oferecido por várias unidades e uma unidade pode oferecer vários serviços. Essa relação é representada pela tabela `servico_unidade`.

## Tecnologias

- PostgreSQL
- HTML, CSS e JavaScript (interface inicial)
- Futuramente: Python + FastAPI para disponibilizar os dados à interface.

## Como implementar o banco

### 1. Criar o banco

Abra o pgAdmin, conecte-se ao servidor PostgreSQL, abra o Query Tool e execute o conteúdo de `database/01_criar_banco.sql`.

> Se o banco já existir, pule este passo. O comando `CREATE DATABASE` deve ser executado fora de um bloco de transação.

### 2. Conectar ao banco

No pgAdmin, selecione o banco `meu_servico_publico` e abra um novo Query Tool.

### 3. Criar as tabelas e os dados iniciais

Execute o conteúdo de `database/02_estrutura_e_dados_iniciais.sql`.

O script cria tabelas, chaves, restrições, índices e alguns registros iniciais de categorias. Não inclui endereços ou contatos fictícios de unidades públicas.

### 4. Conferir a instalação

Execute as consultas de `database/03_testes.sql`. Elas devem listar as tabelas, categorias e município inicial.

## Estrutura do repositório

```text
meu-servico-publico/
├── database/
│   ├── 01_criar_banco.sql
│   ├── 02_estrutura_e_dados_iniciais.sql
│   └── 03_testes.sql
├── docs/
│   ├── modelo-conceitual.md
│   └── modelo-logico.md
└── README.md
```

## Importante sobre os dados

O banco começa com o município do Rio de Janeiro e categorias gerais. Os serviços, unidades, endereços, telefones e fontes devem ser cadastrados somente após conferência em canais oficiais. Não use dados demonstrativos como orientação real à população.

## Próximas etapas

1. Validar o modelo com os requisitos da atividade extensionista.
2. Instalar e executar o PostgreSQL.
3. Pesquisar e cadastrar dados reais com fonte e data de verificação.
4. Criar a API com FastAPI.
5. Conectar a interface web à API.
6. Publicar a aplicação e documentar limitações e atualização dos dados.
