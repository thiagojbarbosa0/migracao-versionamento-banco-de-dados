UPDATE app.prescricao SET status='ativa' WHERE status IS NULL;
-- Em produção, tratar a escrita explícita de NULL e usar lotes se necessário.
ALTER TABLE app.prescricao ADD CONSTRAINT ck_status
 CHECK (status IS NOT NULL AND status IN ('ativa','encerrada')) NOT VALID;
