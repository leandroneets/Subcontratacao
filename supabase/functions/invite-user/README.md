# invite-user

Edge Function para criar usuario da tabela `tb_usuarioContratado`.

Regras:
- Somente usuario autenticado existente em `tb_usuarioContratante` e `ativo=true` pode chamar.
- Usuario criado sempre entra em `tb_usuarioContratado`.
- `empresa_contratada_id` eh obrigatorio e precisa existir/estar ativa em `tb_empresaContratada`.

## Deploy

```bash
supabase functions deploy invite-user
```

## Secrets obrigatorias

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`

## Payload esperado

```json
{
  "nome": "Nome Usuario",
  "login": "email@dominio.com",
  "empresa_contratada_id": "uuid",
  "ativo": true
}
```
