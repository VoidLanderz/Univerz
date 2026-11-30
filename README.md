# Univerz

**Sistema de organização e documentação de universos fictícios**

## Sobre o projeto

O Univerz é um projeto de banco de dados desenvolvido para centralizar, organizar e documentar informações sobre universos fictícios.

O sistema permite estruturar elementos como personagens, protagonistas, locais, espécies, organizações e conceitos, relacionando suas documentações, autores, categorias e estados de desenvolvimento.

Este repositório reúne a documentação e a implementação do projeto, desenvolvidas como parte do trabalho de modelagem de banco de dados.

## 1. Cenário

Apresentação do problema, contexto do sistema, entidades e regras de negócio.

- [Documento do cenário](Cenário/Cenário%20%E2%80%94%20Univerz.txt)

## 2. Modelagem Conceitual

Diagrama Entidade-Relacionamento (DER), com entidades, atributos, relacionamentos e cardinalidades.

- [Diagrama Entidade-Relacionamento (DER)](Modelagem/DER_Univerz.png)

## 3. Modelagem Lógica

Representação das tabelas, atributos, tipos de dados, chaves primárias e estrangeiras.

- [Modelo lógico](Modelagem/ModeloLogico_Univerz.png)

## 4. Modelagem Física

Implementação do banco de dados no PostgreSQL, utilizando o Supabase.

- [Script de criação das tabelas](Modelagem/modelagem-fisica/criacao-tabelas.sql)

## 5. Dados

Scripts de inserção e povoamento das tabelas, respeitando os relacionamentos e as regras de integridade.

- [Script de inserção de dados](Modelagem/dados/insercao-dados.sql)
- [Evidência da quantidade de registros](Evidências/Dados.png)

## 6. CRUD

Operações de criação, consulta, atualização e exclusão de registros:

- INSERT
- SELECT
- UPDATE
- DELETE

Arquivos e evidências:

- [Script de operações CRUD](Modelagem/crud/operacoes-crud.sql)
- [Evidência das operações CRUD](Evidências/CRUD.png)

## 7. Relatórios

Consultas SQL para extração e análise de informações do banco de dados, utilizando filtros, ordenações e relacionamentos entre tabelas.

- [Script das dez consultas SQL](relatorios/consultas.sql)
- [Pasta com as evidências dos dez relatórios](relatorios/)

---

**Tecnologias utilizadas:** PostgreSQL · Supabase · SQL · GitHub

**Projeto:** Univerz
