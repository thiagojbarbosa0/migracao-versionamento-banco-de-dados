-- Não escolher arbitrariamente um nome quando o mesmo ID diverge.
DO $$ BEGIN
 IF EXISTS (SELECT paciente_id FROM legado.prescricao GROUP BY paciente_id
 HAVING count(DISTINCT paciente_nome)>1) OR EXISTS
 (SELECT medicamento_id FROM legado.prescricao GROUP BY medicamento_id
 HAVING count(DISTINCT medicamento_nome)>1) THEN
  RAISE EXCEPTION 'Dimensões inconsistentes';
 END IF;
END $$;
INSERT INTO app.paciente SELECT DISTINCT paciente_id,paciente_nome FROM legado.prescricao;
INSERT INTO app.medicamento SELECT DISTINCT medicamento_id,medicamento_nome FROM legado.prescricao;
