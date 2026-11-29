-- UNIVERZ | 06 - CRUD
-- Exemplos das quatro operacoes CRUD.
-- Ajuste os IDs e valores conforme os registros existentes no seu banco.

-- CREATE: inserir uma documentacao.
INSERT INTO documentacao (id_ele, id_asp, id_status, conteudo)
VALUES (
    1,
    2,
    2,
    'Documentacao inicial sobre personalidade, caracteristicas e comportamento.'
);

-- READ: consultar documentacoes com elemento, aspecto e status.
SELECT
    d.id_doc,
    e.nome AS elemento,
    a.nome AS aspecto,
    s.nome AS status,
    d.conteudo
FROM documentacao d
JOIN elemento e ON e.id_ele = d.id_ele
JOIN aspecto a ON a.id_asp = d.id_asp
JOIN status s ON s.id_status = d.id_status
ORDER BY d.id_doc;

-- UPDATE: atualizar o conteudo de uma documentacao.
UPDATE documentacao
SET conteudo = 'Conteudo atualizado da documentacao do elemento.'
WHERE id_doc = 1;

-- DELETE: exemplo de exclusao de um registro temporario.
-- Execute o INSERT abaixo e depois o DELETE para demonstrar a operacao.
INSERT INTO documentacao (id_ele, id_asp, id_status, conteudo)
VALUES (1, 6, 1, 'Registro temporario para demonstracao de exclusao.')
RETURNING id_doc;

-- Substitua o valor abaixo pelo id_doc retornado pelo INSERT anterior.
-- DELETE FROM documentacao WHERE id_doc = <ID_RETORNADO>;
