-- UNIVERZ | 04 - MODELAGEM FISICA
-- PostgreSQL / Supabase
-- Script consolidado da estrutura final do banco.
-- Execute em um banco vazio. Nao execute sobre as tabelas ja existentes.

CREATE TABLE categoria (
    id_cat SERIAL PRIMARY KEY,
    sigla VARCHAR(10) NOT NULL UNIQUE,
    nome VARCHAR(50) NOT NULL
);

CREATE TABLE status (
    id_status SERIAL PRIMARY KEY,
    nome VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE aspecto (
    id_asp SERIAL PRIMARY KEY,
    sigla VARCHAR(10) NOT NULL UNIQUE,
    nome VARCHAR(50) NOT NULL
);

CREATE TABLE conta (
    id_conta SERIAL PRIMARY KEY,
    nome_usuario VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE autor (
    id_autor SERIAL PRIMARY KEY,
    id_conta INT NOT NULL,
    nome VARCHAR(50) NOT NULL,
    sobrenome VARCHAR(20) NOT NULL,
    CONSTRAINT fk_autor_conta
        FOREIGN KEY (id_conta) REFERENCES conta(id_conta) ON DELETE CASCADE,
    CONSTRAINT unico_autor_conta UNIQUE (id_conta)
);

CREATE TABLE elemento (
    id_ele SERIAL PRIMARY KEY,
    id_cat INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    id_conta INT NOT NULL,
    data_pub DATE NOT NULL,
    CONSTRAINT elemento_id_cat_fkey
        FOREIGN KEY (id_cat) REFERENCES categoria(id_cat) ON DELETE CASCADE,
    CONSTRAINT elemento_id_conta_fkey
        FOREIGN KEY (id_conta) REFERENCES conta(id_conta)
);

CREATE TABLE documentacao (
    id_doc SERIAL PRIMARY KEY,
    id_ele INT NOT NULL,
    id_asp INT NOT NULL,
    id_status INT NOT NULL,
    conteudo TEXT NOT NULL,
    CONSTRAINT documentacao_id_ele_fkey
        FOREIGN KEY (id_ele) REFERENCES elemento(id_ele) ON DELETE CASCADE,
    CONSTRAINT documentacao_id_asp_fkey
        FOREIGN KEY (id_asp) REFERENCES aspecto(id_asp) ON DELETE CASCADE,
    CONSTRAINT documentacao_id_status_fkey
        FOREIGN KEY (id_status) REFERENCES status(id_status)
);

CREATE TABLE email_conta (
    id_email SERIAL PRIMARY KEY,
    id_conta INT NOT NULL,
    email VARCHAR(254) NOT NULL,
    CONSTRAINT fk_email_conta
        FOREIGN KEY (id_conta) REFERENCES conta(id_conta) ON DELETE CASCADE,
    CONSTRAINT uq_email_conta UNIQUE (id_conta, email)
);

CREATE TABLE autoria (
    id_autoria SERIAL PRIMARY KEY,
    id_autor INT NOT NULL,
    id_ele INT NOT NULL,
    tipo_autoria VARCHAR(20) NOT NULL DEFAULT 'Colaborador',
    CONSTRAINT fk_autoria_autor
        FOREIGN KEY (id_autor) REFERENCES autor(id_autor) ON DELETE CASCADE,
    CONSTRAINT fk_autoria_elemento
        FOREIGN KEY (id_ele) REFERENCES elemento(id_ele) ON DELETE CASCADE,
    CONSTRAINT verifica_tipo_autoria
        CHECK (tipo_autoria IN ('Principal', 'Colaborador')),
    CONSTRAINT unico_autoria UNIQUE (id_autor, id_ele)
);

-- Garante no maximo um autor principal por elemento.
CREATE UNIQUE INDEX uq_autoria_principal
    ON autoria (id_ele)
    WHERE tipo_autoria = 'Principal';

-- Confere se o autor principal pertence a mesma conta que publicou o elemento.
CREATE OR REPLACE FUNCTION verificar_autor_principal()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    conta_autor INT;
    conta_publicadora INT;
BEGIN
    IF NEW.tipo_autoria = 'Principal' THEN
        SELECT id_conta INTO conta_autor
        FROM autor
        WHERE id_autor = NEW.id_autor;

        SELECT id_conta INTO conta_publicadora
        FROM elemento
        WHERE id_ele = NEW.id_ele;

        IF conta_autor IS DISTINCT FROM conta_publicadora THEN
            RAISE EXCEPTION
                'O autor principal deve pertencer a conta que publicou o elemento.';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_verificar_autor_principal
BEFORE INSERT OR UPDATE ON autoria
FOR EACH ROW
EXECUTE FUNCTION verificar_autor_principal();

-- Ao cadastrar um elemento, cria automaticamente sua autoria principal.
CREATE OR REPLACE FUNCTION criar_autor_principal()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    autor_publicador INT;
BEGIN
    SELECT id_autor INTO autor_publicador
    FROM autor
    WHERE id_conta = NEW.id_conta;

    IF autor_publicador IS NULL THEN
        RAISE EXCEPTION
            'A conta publicadora precisa estar vinculada a um autor antes de cadastrar um elemento.';
    END IF;

    INSERT INTO autoria (id_autor, id_ele, tipo_autoria)
    VALUES (autor_publicador, NEW.id_ele, 'Principal');

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_criar_autor_principal
AFTER INSERT ON elemento
FOR EACH ROW
EXECUTE FUNCTION criar_autor_principal();
