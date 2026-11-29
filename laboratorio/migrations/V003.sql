-- Política do exemplo: até 8 dígitos inteiros e 2 decimais, ponto decimal.
-- CASE impede que entradas não conformes sejam convertidas.
CREATE TEMP TABLE classificacao ON COMMIT DROP AS
WITH parsed AS (
 SELECT *, CASE WHEN dose_texto ~ '^[0-9]{1,8}([.][0-9]{1,2})?$'
 THEN dose_texto::numeric(10,2) END AS dose_num
 FROM legado.prescricao
)
SELECT *, CASE WHEN dose_num IS NULL THEN 'formato_ou_faixa'
 WHEN dose_num <= 0 THEN 'dose_nao_positiva' END AS motivo FROM parsed;
INSERT INTO app.prescricao SELECT id,paciente_id,medicamento_id,dose_num
 FROM classificacao WHERE motivo IS NULL;
INSERT INTO app.rejeicao SELECT id,dose_texto,motivo
 FROM classificacao WHERE motivo IS NOT NULL;
