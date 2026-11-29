"""Exemplo isolado: revisão filha de uma revisão hipotética já existente."""
from alembic import op
import sqlalchemy as sa
revision = '002_status'
down_revision = '001_initial'
branch_labels = None
depends_on = None

def upgrade():
    op.add_column('prescricao', sa.Column('status', sa.Text(), nullable=True), schema='app')
    op.execute("UPDATE app.prescricao SET status='ativa' WHERE status IS NULL")
    op.alter_column('prescricao','status',nullable=False,server_default=sa.text("'ativa'"),schema='app')

def downgrade():
    # Destrutivo: valores de status deixam de existir.
    op.drop_column('prescricao','status',schema='app')
