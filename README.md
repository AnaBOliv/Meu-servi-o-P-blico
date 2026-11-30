# Meu Serviço Público

Plataforma web experimental para facilitar a consulta de informações sobre serviços públicos municipais do Rio de Janeiro.

## Objetivo

Organizar informações sobre serviços e unidades públicas em uma interface simples, acessível e adaptável a computadores, tablets e celulares.

## Escopo inicial

- Pesquisa por nome do serviço
- Filtro por categoria
- Filtro por bairro
- Exibição de endereço e contato
- Link para fonte oficial
- Alternância entre tema claro e escuro

## Tecnologias

- HTML5
- CSS3
- JavaScript

A primeira versão utiliza dados fictícios para demonstrar a interface. A integração com Python, FastAPI e PostgreSQL será implementada em uma etapa posterior. Não utilize os endereços ou contatos demonstrativos como informações reais.

## Como executar

1. Baixe ou clone este repositório.
2. Abra a pasta no Visual Studio Code.
3. Abra o arquivo `index.html` no navegador. Também é possível utilizar a extensão Live Server do VS Code.
4. Pesquise serviços e teste os filtros.

## Estrutura

```text
meu-servico-publico/
├── index.html
├── css/
│   └── style.css
├── js/
│   └── script.js
├── README.md
└── .gitignore
```

## Próximas etapas

1. Modelagem conceitual e lógica do banco de dados.
2. Criação do banco PostgreSQL.
3. Cadastro de informações verificadas em fontes oficiais.
4. Desenvolvimento da API com FastAPI.
5. Integração da interface com a API.
6. Testes, documentação e publicação.

## Aviso

Projeto acadêmico e de extensão. As informações reais deverão ser verificadas nos canais oficiais dos órgãos responsáveis antes de qualquer utilização.

## Licença

A definir.
