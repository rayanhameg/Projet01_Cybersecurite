-- Autoriser le service SSAS a lire le Data Warehouse.
-- Executer dans SSMS (Moteur de base de donnees) avec les droits administrateur.
-- Adapter le compte de service si l'instance SSAS est differente.
USE master;
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'NT SERVICE\MSOLAP$MSSQLSERVER01')
    CREATE LOGIN [NT SERVICE\MSOLAP$MSSQLSERVER01] FROM WINDOWS;
GO
USE DW_Cybersecurite;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'NT SERVICE\MSOLAP$MSSQLSERVER01')
    CREATE USER [NT SERVICE\MSOLAP$MSSQLSERVER01] FOR LOGIN [NT SERVICE\MSOLAP$MSSQLSERVER01];
GO
IF IS_ROLEMEMBER(N'db_datareader', N'NT SERVICE\MSOLAP$MSSQLSERVER01') = 0
    ALTER ROLE db_datareader ADD MEMBER [NT SERVICE\MSOLAP$MSSQLSERVER01];
GO
