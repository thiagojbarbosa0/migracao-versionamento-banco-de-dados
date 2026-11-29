CREATE SCHEMA app;
CREATE TABLE app.paciente (id integer PRIMARY KEY, nome text NOT NULL);
CREATE TABLE app.medicamento (id integer PRIMARY KEY, nome text NOT NULL);
CREATE TABLE app.prescricao (
 id integer PRIMARY KEY, paciente_id integer NOT NULL,
 medicamento_id integer NOT NULL, dose numeric(10,2) NOT NULL
);
CREATE TABLE app.rejeicao (
 id integer PRIMARY KEY, dose_original text NOT NULL, motivo text NOT NULL
);
