CREATE TABLE app.teste_rollback(id integer PRIMARY KEY);
INSERT INTO app.teste_rollback VALUES (1);
INSERT INTO app.prescricao(id,paciente_id,medicamento_id,dose)
 VALUES (999,999,10,1);
