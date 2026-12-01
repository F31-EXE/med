ALTER TABLE "Event" ADD COLUMN "organizerList" JSONB NOT NULL DEFAULT '[]';

UPDATE "Event" e
SET "organizerList" = COALESCE((
      SELECT jsonb_agg(jsonb_build_object('name', t.name, 'url', NULL, 'logoUrl', NULL, 'logoThumbUrl', NULL) ORDER BY t.n)
      FROM (
        SELECT trim(replace(replace(replace(replace(replace(l, '&laquo;', '«'), '&raquo;', '»'), '&quot;', '"'), '&nbsp;', ' '), '&amp;', '&')) AS name, n
        FROM regexp_split_to_table(regexp_replace(e.organizers, '<[^>]+>', E'\n', 'g'), E'\n') WITH ORDINALITY AS s(l, n)
      ) t
      WHERE t.name <> ''
    ), '[]'::jsonb),
    "organizers" = NULL
WHERE e."organizers" IS NOT NULL AND trim(e."organizers") <> '';
