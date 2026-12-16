create extension if not exists vector;
create table if not exists public.documents (id bigserial primary key, content text, metadata jsonb, embedding vector(1536));
alter table public.documents enable row level security;
create or replace function public.match_documents(query_embedding vector(1536), match_count int default 5, filter jsonb default '{}') returns table(id bigint, content text, metadata jsonb, similarity float) language sql stable as $$ select d.id,d.content,d.metadata,1-(d.embedding <=> query_embedding) as similarity from public.documents d where coalesce(d.metadata,'{}'::jsonb) @> filter order by d.embedding <=> query_embedding limit match_count; $$;
revoke all on function public.match_documents(vector, integer, jsonb) from public, anon, authenticated;
grant execute on function public.match_documents(vector, integer, jsonb) to service_role;

-- Permisos explícitos para instalaciones con exposición automática desactivada.
revoke all on table public.documents from public, anon, authenticated;
grant select, insert, update, delete on table public.documents to service_role;
grant usage, select on sequence public.documents_id_seq to service_role;
