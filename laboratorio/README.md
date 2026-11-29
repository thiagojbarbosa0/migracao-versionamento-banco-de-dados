# Laboratório — Grupo 3
PostgreSQL 16; Docker Compose v2, Bash, sha256sum. Execute em ambiente descartável, não em produção. Dados fictícios, sem dados pessoais. Não há porta publicada.

```bash
bash demo.sh init      # apenas uma vez por banco novo
bash demo.sh migrate
bash demo.sh verify
bash demo.sh migrate  # todas as versões já aplicadas
bash demo.sh fail      # V009 cria tabela, insere, viola FK; tudo revertido
bash demo.sh tamper    # arquivo V002 adulterado em cópia temporária
bash demo.sh missing   # arquivo V008 ausente em cópia temporária
bash demo.sh parallel  # dois aplicadores cooperativos
```
Resultados esperados, não medidos: 6 prescrições legadas, 3 aceitas (101,102,105), 3 rejeitadas (103,104,106), 3 pacientes e 2 medicamentos. V001–V008 persistem; V009 e app.teste_rollback não persistem. `verify` compara conjuntos completos e motivos com o fixture, valida referências por restrições e confere histórico. É um teste específico da amostra, não um reconciliador universal. `migrate` confere hashes e continuidade antes de executar qualquer revisão. `parallel` pode ser usado logo após `init` para testar corrida com versões pendentes. O lock de sessão só protege aplicadores que usam a mesma chave; DDL externo pode interferir. A origem fica estática na demonstração. Não simula CDC nem disponibilidade real. V004 e V005 são comandos comuns, não estratégia de implantação sem downtime.

## Falhas e contingência
Se o Compose não subir, rode `docker compose ps` e `docker compose logs db`. Se init já executou, não repita. Para recomeçar, `bash demo.sh reset` remove o volume deste Compose; use exclusivamente na pasta do laboratório, jamais em dados reais. Salve a saída de `verify` e `fail` após ensaiar. Para inspecionar: `docker compose exec db psql -U demo -d seminario`. Não desative restrições para corrigir erro. Scripts de migração são confiáveis e não devem conter COMMIT, comandos psql ou operações não transacionais. A aplicação didática não oferece autenticação, assinatura de artefatos, rollback universal ou detecção de todo schema drift.

## Alembic (exemplo complementar, independente)
O trecho em `alembic_example/revision.py` ilustra uma revisão dentro de um projeto Alembic já configurado, não é uma segunda cadeia executável sobre este banco. Não aplique junto ao Bash. Consulte https://alembic.sqlalchemy.org/en/latest/tutorial.html.
