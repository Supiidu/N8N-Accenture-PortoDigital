# Persistência e Auditoria SQL — CityVision AI

## Arquitetura
- **Banco de aplicação:** PostgreSQL 16 (`postgres:16-alpine`) em contêiner dedicado (`postgres-cityvision`) na rede interna `n8n_default`, sem portas publicadas no host.
- **Isolamento:** o banco interno do n8n (`n8n-data`) permanece intacto; o PostgreSQL armazena exclusivamente o estado estruturado e a auditoria das reuniões no schema `cityvision`.
- **Segurança:** migrações são aplicadas via `cityvision_migrator` (`database/migrations/001_initial.sql`); o n8n conecta-se com a role restrita `cityvision_app` (apenas `SELECT`, `INSERT` e `UPDATE` em `cityvision.*`, sem acesso a DDL ou `DELETE`).

## Operação e Backup
- **Subir/reiniciar banco:** `cd ~/n8n && docker compose up -d postgres-cityvision`
- **Backup lógico:** `cd ~/n8n && docker compose exec -T postgres-cityvision sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -n cityvision' > ~/backup-cityvision-pg-$(date +%Y%m%d).sql`
