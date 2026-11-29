BEGIN;
CREATE SCHEMA legado;
CREATE TABLE legado.prescricao (
 id integer PRIMARY KEY, paciente_id integer NOT NULL,
 paciente_nome text NOT NULL, medicamento_id integer NOT NULL,
 medicamento_nome text NOT NULL, dose_texto text NOT NULL
);
INSERT INTO legado.prescricao VALUES
 (101,1,'Ana',10,'Med A','10.50'),
 (102,2,'Bruno',20,'Med B','5'),
 (103,1,'Ana',20,'Med B','inválida'),
 (104,2,'Bruno',10,'Med A','0'),
 (105,1,'Ana',10,'Med A','2.25'),
 (106,3,'Clara',20,'Med B','100000000');
COMMIT;
