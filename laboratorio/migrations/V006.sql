ALTER TABLE app.prescricao ADD COLUMN status text;
ALTER TABLE app.prescricao ALTER COLUMN status SET DEFAULT 'ativa';
