ALTER TABLE app.prescricao VALIDATE CONSTRAINT ck_status;
ALTER TABLE app.prescricao ALTER COLUMN status SET NOT NULL;
