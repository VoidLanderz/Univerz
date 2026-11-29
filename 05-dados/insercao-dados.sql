-- UNIVERZ | 05 - DADOS
-- Populamento de categorias, contas, autores, e-mails, elementos e documentacoes.
-- Preserva Gabriel, Emanuel e o elemento Shadow ja existentes.
-- Espera-se que aspecto e status ja tenham seus registros de referencia.
-- Execute uma vez no banco ja criado. O script evita duplicar os registros gerados.

BEGIN;

-- Categorias: completa o conjunto de nove categorias.
INSERT INTO categoria (sigla, nome) VALUES
('PROTA', 'Protagonistas'),
('CHAR', 'Personagens'),
('ZONE', 'Locais, regioes, dimensoes e areas'),
('GEN', 'Especies, racas e linhagens'),
('ORG', 'Grupos, faccoes e organizacoes'),
('LORE', 'Conceitos e regras gerais'),
('OST', 'Musicas e trilhas sonoras'),
('TMP', 'Modelos e templates')
ON CONFLICT (sigla) DO NOTHING;

-- Contas: adiciona as contas 003 a 030.
INSERT INTO conta (nome_usuario)
SELECT 'univerz' || LPAD(n::text, 3, '0')
FROM generate_series(3, 30) AS n
WHERE NOT EXISTS (
    SELECT 1 FROM conta c
    WHERE c.nome_usuario = 'univerz' || LPAD(n::text, 3, '0')
);

-- Autores: adiciona 18 autores ficticios, totalizando 20 com os dois existentes.
INSERT INTO autor (id_conta, nome, sobrenome)
SELECT c.id_conta, nomes.nome, nomes.sobrenome
FROM (
    SELECT
        'univerz' || LPAD(n::text, 3, '0') AS usuario,
        (ARRAY[
            'Helena','Theo','Luna','Caio','Aurora','Dante',
            'Maya','Nicolas','Íris','Ravi','Cecília','Gael',
            'Olívia','Noah','Amora','Levi','Estela','Bento'
        ])[n - 2] AS nome,
        (ARRAY[
            'Moreira','Alves','Mendes','Costa','Freitas','Rocha',
            'Lima','Azevedo','Nogueira','Barros','Martins','Ribeiro',
            'Moura','Cardoso','Pereira','Teixeira','Campos','Duarte'
        ])[n - 2] AS sobrenome
    FROM generate_series(3, 20) AS n
) AS nomes
JOIN conta c ON c.nome_usuario = nomes.usuario
WHERE NOT EXISTS (
    SELECT 1 FROM autor a WHERE a.id_conta = c.id_conta
);

-- Um e-mail ficticio para cada conta. example.com e um dominio reservado para exemplos.
INSERT INTO email_conta (id_conta, email)
SELECT c.id_conta, c.nome_usuario || '@example.com'
FROM conta c
WHERE NOT EXISTS (
    SELECT 1 FROM email_conta ec
    WHERE ec.id_conta = c.id_conta
);

-- Adiciona elementos ate chegar a 500 no total.
-- A trigger cria automaticamente a autoria principal.
WITH numerados AS (
    SELECT
        a.id_conta,
        ROW_NUMBER() OVER (ORDER BY a.id_autor) AS posicao
    FROM autor a
),
categorias AS (
    SELECT
        id_cat,
        ROW_NUMBER() OVER (ORDER BY id_cat) AS posicao
    FROM categoria
),
faltantes AS (
    SELECT GREATEST(500 - COUNT(*), 0) AS quantidade
    FROM elemento
)
INSERT INTO elemento (id_cat, nome, id_conta, data_pub)
SELECT
    cat.id_cat,
    'Criatura ' || LPAD(g.n::text, 3, '0'),
    au.id_conta,
    CURRENT_DATE
FROM faltantes f
CROSS JOIN LATERAL generate_series(1, f.quantidade) AS g(n)
JOIN numerados au ON au.posicao = ((g.n - 1) % (SELECT COUNT(*) FROM numerados)) + 1
JOIN categorias cat ON cat.posicao = ((g.n - 1) % (SELECT COUNT(*) FROM categorias)) + 1
WHERE NOT EXISTS (
    SELECT 1 FROM elemento e
    WHERE e.nome = 'Criatura ' || LPAD(g.n::text, 3, '0')
);

-- Gera documentacao para elementos que ainda nao possuem nenhuma.
WITH elementos_sem_doc AS (
    SELECT
        e.id_ele,
        ROW_NUMBER() OVER (ORDER BY e.id_ele) AS posicao
    FROM elemento e
    WHERE NOT EXISTS (
        SELECT 1 FROM documentacao d WHERE d.id_ele = e.id_ele
    )
),
aspectos AS (
    SELECT
        id_asp,
        ROW_NUMBER() OVER (ORDER BY id_asp) AS posicao,
        COUNT(*) OVER () AS total
    FROM aspecto
),
status_lista AS (
    SELECT
        id_status,
        ROW_NUMBER() OVER (ORDER BY id_status) AS posicao,
        COUNT(*) OVER () AS total
    FROM status
)
INSERT INTO documentacao (id_ele, id_asp, id_status, conteudo)
SELECT
    e.id_ele,
    a.id_asp,
    s.id_status,
    'Documentacao inicial do elemento ' || e.id_ele ||
    ', organizada para demonstracao e povoamento do banco Univerz.'
FROM elementos_sem_doc e
JOIN aspectos a ON a.posicao = ((e.posicao - 1) % a.total) + 1
JOIN status_lista s ON s.posicao = ((e.posicao - 1) % s.total) + 1;

COMMIT;

-- A tabela autoria e preenchida automaticamente pela trigger
-- criar_autor_principal() ao inserir cada elemento.
