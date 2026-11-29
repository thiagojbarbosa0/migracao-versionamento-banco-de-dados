DO $$ BEGIN
 IF (SELECT array_agg(version ORDER BY version) FROM public.schema_history)
 IS DISTINCT FROM ARRAY['V001','V002','V003','V004','V005','V006','V007','V008']::text[] THEN
  RAISE EXCEPTION 'Histórico incorreto'; END IF;
 IF EXISTS ((SELECT id,paciente_id,medicamento_id,dose,status FROM app.prescricao
 EXCEPT SELECT * FROM (VALUES (101,1,10,10.50::numeric,'ativa'),
 (102,2,20,5.00::numeric,'ativa'),(105,1,10,2.25::numeric,'ativa')) AS e(id,p,m,d,s))
 UNION ALL (SELECT * FROM (VALUES (101,1,10,10.50::numeric,'ativa'),
 (102,2,20,5.00::numeric,'ativa'),(105,1,10,2.25::numeric,'ativa')) AS e(id,p,m,d,s)
 EXCEPT SELECT id,paciente_id,medicamento_id,dose,status FROM app.prescricao)) THEN
  RAISE EXCEPTION 'Prescrições divergentes'; END IF;
 IF EXISTS ((SELECT id,dose_original,motivo FROM app.rejeicao
 EXCEPT VALUES (103,'inválida','formato_ou_faixa'),(104,'0','dose_nao_positiva'),(106,'100000000','formato_ou_faixa'))
 UNION ALL (SELECT * FROM (VALUES (103,'inválida','formato_ou_faixa'),(104,'0','dose_nao_positiva'),(106,'100000000','formato_ou_faixa')) e(id,d,m)
 EXCEPT SELECT id,dose_original,motivo FROM app.rejeicao)) THEN
  RAISE EXCEPTION 'Rejeições divergentes'; END IF;
 IF EXISTS ((SELECT DISTINCT paciente_id,paciente_nome FROM legado.prescricao EXCEPT SELECT id,nome FROM app.paciente)
 UNION ALL (SELECT id,nome FROM app.paciente EXCEPT SELECT DISTINCT paciente_id,paciente_nome FROM legado.prescricao)) OR EXISTS
 ((SELECT DISTINCT medicamento_id,medicamento_nome FROM legado.prescricao EXCEPT SELECT id,nome FROM app.medicamento)
 UNION ALL (SELECT id,nome FROM app.medicamento EXCEPT SELECT DISTINCT medicamento_id,medicamento_nome FROM legado.prescricao)) THEN
  RAISE EXCEPTION 'Dimensões divergentes'; END IF;
 IF EXISTS (SELECT id FROM app.prescricao INTERSECT SELECT id FROM app.rejeicao) OR EXISTS
 ((SELECT id FROM legado.prescricao EXCEPT (SELECT id FROM app.prescricao UNION SELECT id FROM app.rejeicao))
 UNION ALL ((SELECT id FROM app.prescricao UNION SELECT id FROM app.rejeicao) EXCEPT SELECT id FROM legado.prescricao)) THEN
  RAISE EXCEPTION 'Partição dos IDs incorreta'; END IF;
 IF (SELECT count(*) FROM pg_constraint WHERE conrelid='app.prescricao'::regclass AND convalidated AND conname IN ('fk_paciente','fk_medicamento','ck_dose','ck_status')) <> 4 THEN
  RAISE EXCEPTION 'Restrições ausentes'; END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid='app.prescricao'::regclass AND attname='status' AND attnotnull AND NOT attisdropped) THEN RAISE EXCEPTION 'status nullable'; END IF;
 IF to_regclass('app.teste_rollback') IS NOT NULL THEN RAISE EXCEPTION 'DDL de teste persistiu'; END IF;
END $$;
SELECT (SELECT count(*) FROM legado.prescricao) origem,
 (SELECT count(*) FROM app.prescricao) migradas,
 (SELECT count(*) FROM app.rejeicao) rejeitadas;
TABLE app.prescricao;
TABLE app.rejeicao;
SELECT version,left(checksum,12) AS hash_prefix FROM public.schema_history ORDER BY version;
