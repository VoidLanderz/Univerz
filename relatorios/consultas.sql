-- UNIVERZ | 07 - RELATORIOS
-- Dez consultas para explorar os dados do banco.

-- 1. Elementos, categorias e contas publicadoras.
SELECT e.nome AS elemento, c.nome AS categoria,
       co.nome_usuario AS publicado_por, e.data_pub
FROM elemento e
JOIN categoria c ON e.id_cat = c.id_cat
JOIN conta co ON e.id_conta = co.id_conta
WHERE e.id_ele > 0
ORDER BY e.nome;

-- 2. Documentacoes por elemento e aspecto.
SELECT e.nome AS elemento, a.nome AS aspecto, d.conteudo
FROM documentacao d
JOIN elemento e ON d.id_ele = e.id_ele
JOIN aspecto a ON d.id_asp = a.id_asp
WHERE d.id_doc > 0
ORDER BY e.nome;

-- 3. Autores e suas contas.
SELECT a.id_autor, a.nome, a.sobrenome, c.nome_usuario
FROM autor a
JOIN conta c ON a.id_conta = c.id_conta
WHERE a.id_autor > 0
ORDER BY a.nome;

-- 4. Autores participantes de cada elemento.
SELECT e.nome AS elemento, a.nome AS autor, a.sobrenome, au.tipo_autoria
FROM autoria au
JOIN autor a ON au.id_autor = a.id_autor
JOIN elemento e ON au.id_ele = e.id_ele
WHERE au.id_autoria > 0
ORDER BY e.nome, au.tipo_autoria;

-- 5. Elementos classificados na categoria FOE.
SELECT e.nome AS elemento, c.sigla, c.nome AS categoria
FROM elemento e
JOIN categoria c ON e.id_cat = c.id_cat
WHERE c.sigla = 'FOE'
ORDER BY e.nome;

-- 6. Documentacoes em desenvolvimento.
SELECT e.nome AS elemento, a.nome AS aspecto,
       s.nome AS status, d.conteudo
FROM documentacao d
JOIN elemento e ON d.id_ele = e.id_ele
JOIN aspecto a ON d.id_asp = a.id_asp
JOIN status s ON d.id_status = s.id_status
WHERE s.nome = 'Em desenvolvimento'
ORDER BY e.nome;

-- 7. Contas e seus e-mails, incluindo contas sem e-mail.
SELECT c.nome_usuario, ec.email
FROM conta c
LEFT JOIN email_conta ec ON c.id_conta = ec.id_conta
WHERE c.id_conta > 0
ORDER BY c.nome_usuario;

-- 8. Autores principais dos elementos.
SELECT e.nome AS elemento, a.nome AS autor,
       a.sobrenome, au.tipo_autoria
FROM autoria au
JOIN autor a ON au.id_autor = a.id_autor
JOIN elemento e ON au.id_ele = e.id_ele
WHERE au.tipo_autoria = 'Principal'
ORDER BY e.nome;

-- 9. Colaboradores dos elementos.
SELECT e.nome AS elemento, a.nome AS colaborador, a.sobrenome
FROM autoria au
JOIN autor a ON au.id_autor = a.id_autor
JOIN elemento e ON au.id_ele = e.id_ele
WHERE au.tipo_autoria = 'Colaborador'
ORDER BY e.nome, a.nome;

-- 10. Quantidade de documentacoes por elemento e status.
SELECT e.nome AS elemento, s.nome AS status,
       COUNT(d.id_doc) AS total_documentacoes
FROM documentacao d
JOIN elemento e ON d.id_ele = e.id_ele
JOIN status s ON d.id_status = s.id_status
WHERE d.id_doc > 0
GROUP BY e.nome, s.nome
ORDER BY e.nome, s.nome;
