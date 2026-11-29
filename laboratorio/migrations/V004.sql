ALTER TABLE app.prescricao
 ADD CONSTRAINT fk_paciente FOREIGN KEY (paciente_id) REFERENCES app.paciente(id),
 ADD CONSTRAINT fk_medicamento FOREIGN KEY (medicamento_id) REFERENCES app.medicamento(id),
 ADD CONSTRAINT ck_dose CHECK (dose > 0);
