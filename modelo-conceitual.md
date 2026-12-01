# Modelo conceitual — Meu Serviço Público

## 1. Objetivo

Representar as informações necessárias para localizar serviços públicos municipais, suas unidades de atendimento e as fontes oficiais utilizadas para validar os dados.

## 2. Entidades e significados

| Entidade | Significado |
|---|---|
| Município | Município ao qual pertencem os bairros e as unidades. |
| Bairro | Divisão territorial usada para filtrar unidades. |
| Categoria | Grupo temático ao qual um serviço pertence. |
| Serviço | Serviço público que a pessoa deseja localizar. |
| Unidade | Local físico ou unidade administrativa que presta um ou mais serviços. |
| Contato da unidade | Canal de contato disponibilizado pela unidade. |
| Fonte oficial | Página ou documento publicado por órgão oficial que sustenta informações do serviço ou da unidade. |

## 3. Relacionamentos e cardinalidades

- Um **município** possui muitos **bairros**; cada bairro pertence a um município (1:N).
- Um **município** possui muitas **unidades**; cada unidade pertence a um município (1:N).
- Um **bairro** pode conter muitas **unidades**; cada unidade está associada a um bairro (1:N). O bairro pode ficar sem preenchimento enquanto a localização ainda não estiver confirmada.
- Uma **categoria** classifica muitos **serviços**; cada serviço pertence a uma categoria (1:N).
- Um **serviço** pode ser oferecido por muitas **unidades**, e uma **unidade** pode oferecer muitos **serviços** (N:N).
- Uma **unidade** pode possuir vários **contatos**; cada contato pertence a uma unidade (1:N).
- Uma **fonte oficial** pode documentar muitos **serviços** e/ou muitas **unidades**. Serviços e fontes possuem relação N:N; unidades e fontes também possuem relação N:N.

## 4. Diagrama conceitual

```mermaid
erDiagram
    MUNICIPIO ||--o{ BAIRRO : possui
    MUNICIPIO ||--o{ UNIDADE : localiza
    BAIRRO o|--o{ UNIDADE : contem
    CATEGORIA ||--o{ SERVICO : classifica
    SERVICO ||--o{ SERVICO_UNIDADE : disponibilizado_em
    UNIDADE ||--o{ SERVICO_UNIDADE : oferece
    UNIDADE ||--o{ CONTATO_UNIDADE : possui
    SERVICO ||--o{ SERVICO_FONTE : documentado_por
    FONTE_OFICIAL ||--o{ SERVICO_FONTE : referencia
    UNIDADE ||--o{ UNIDADE_FONTE : documentada_por
    FONTE_OFICIAL ||--o{ UNIDADE_FONTE : referencia
```

## 5. Regras de negócio

1. O escopo inicial é municipal, começando pelo município do Rio de Janeiro/RJ.
2. O banco deve permitir a inclusão de outros municípios sem alterar sua estrutura.
3. Cada serviço deve ter nome e categoria.
4. Uma unidade deve estar vinculada a um município. O bairro pode ser desconhecido durante o cadastro, mas deve ser preenchido após confirmação.
5. Endereço e contato pertencem à unidade, pois uma mesma unidade pode prestar vários serviços.
6. Um serviço pode estar disponível em várias unidades.
7. Links oficiais devem ser armazenados como fontes identificadas, não apenas como texto solto.
8. Dados não confirmados não devem ser apresentados como informação oficial.
9. Deve ser possível registrar quando uma fonte foi consultada pela última vez.
10. A ausência de telefone, e-mail ou endereço confirmado não deve ser preenchida com valores inventados.

## 6. Decisões de escopo

- Não haverá cadastro de usuários nesta primeira versão: a aplicação será um catálogo de consulta.
- Não haverá agendamento, protocolo, login ou solicitação de serviço.
- Não será armazenado dado pessoal de cidadão.
- Horários de funcionamento e acessibilidade poderão ser adicionados em evolução posterior, após definição de fonte e regra de atualização.
