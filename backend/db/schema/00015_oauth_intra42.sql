-- Ajoute intra42 a oauth_provider.
--
-- ALTER TYPE ... ADD VALUE ne tourne pas dans une transaction, d'ou
-- l'annotation ci-dessous. C'est la seule migration du projet qui en a besoin
-- (00003_enums en parle en prose, sans la citer, parce que goose lit aussi
-- les commentaires).
--
-- Pas de Down : PostgreSQL ne sait pas retirer une valeur d'un enum. Il
-- faudrait recreer le type et reecrire toutes les colonnes qui l'utilisent.

-- +goose NO TRANSACTION

-- +goose Up
ALTER TYPE oauth_provider ADD VALUE IF NOT EXISTS 'intra42';

-- +goose Down
SELECT 1;
