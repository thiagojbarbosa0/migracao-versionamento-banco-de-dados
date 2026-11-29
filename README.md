# Migração e Versionamento de Banco de Dados

Seminário de Banco de Dados — Grupo 3  
Universidade Federal de Pernambuco (UFPE)  
Ciência da Computação

## Objetivo

Demonstrar mecanismos de migração de dados, evolução
de esquema e versionamento em bancos relacionais,
utilizando PostgreSQL 16.

## Tecnologias

- PostgreSQL 16
- Docker Compose
- SQL
- Bash
- SHA-256
- Alembic (exemplo complementar)

## Funcionalidades

- Migração e transformação de dados legados
- Normalização de entidades relacionais
- Validação de integridade referencial
- Quarentena de registros inválidos
- Histórico de migrações
- Verificação de checksums
- Controle de concorrência
- Rollback transacional
- Detecção de versões ausentes
- Reconciliação de dados

## Estrutura

- materiais/: materiais acadêmicos do seminário
- laboratorio/: código-fonte e scripts SQL
- testar.sh: execução automatizada dos testes

## Requisitos

- Linux
- Docker
- Docker Compose v2
- Bash

## Execução completa

Em um ambiente novo:

    bash testar.sh

## Execução individual

    cd laboratorio
    bash demo.sh init
    bash demo.sh migrate
    bash demo.sh verify

## Testes adicionais

    bash demo.sh parallel
    bash demo.sh fail
    bash demo.sh tamper
    bash demo.sh missing

## Resultados observados

O laboratório foi validado no Fedora com PostgreSQL 16.

| Verificação | Resultado |
|---|---:|
| Etapas de teste aprovadas | 11/11 |
| Prescrições originais | 6 |
| Prescrições migradas | 3 |
| Prescrições rejeitadas | 3 |
| Migrações aplicadas | 8 |
| Falhas inesperadas | 0 |

## Consultar o banco

    cd laboratorio
    docker compose exec db psql -U demo -d seminario

## Encerrar o ambiente

    cd laboratorio
    docker compose down

## Limitações

Projeto acadêmico com dados fictícios.
O aplicador de migrações possui finalidade didática.
O exemplo complementar de Alembic não foi validado
na execução original e exige configuração própria.
