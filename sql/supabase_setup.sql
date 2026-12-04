-- Radar 7AM · Biblioteca de noticias para RAG
-- Pegar completo en Supabase → SQL Editor → Run

-- 1. Activar pgvector
create extension if not exists vector;

-- 2. Tabla donde n8n guarda cada noticia con su embedding
--    3072 = dimensiones del modelo de embeddings gemini-embedding-001.
--    Si usas otro modelo, cambia este número en los 3 lugares donde aparece.
create table if not exists documents (
  id bigserial primary key,
  content text,          -- texto de la noticia (título, resumen, por qué importa, fecha, fuente)
  metadata jsonb,        -- categoria, fecha, url, fuente, origen, titulo
  embedding vector(3072)
);

-- 3. Función de búsqueda por similitud que usa el nodo Supabase Vector Store de n8n
create or replace function match_documents (
  query_embedding vector(3072),
  match_count int default null,
  filter jsonb default '{}'
) returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select
    id,
    content,
    metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  from documents
  where metadata @> filter
  order by documents.embedding <=> query_embedding
  limit match_count;
end;
$$;
