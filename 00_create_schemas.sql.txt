-- BankCard: medallion schemas
USE [BankCard];
GO

IF SCHEMA_ID('Bronze') IS NULL EXEC('CREATE SCHEMA Bronze');
GO
IF SCHEMA_ID('Silver') IS NULL EXEC('CREATE SCHEMA Silver');
GO
IF SCHEMA_ID('Gold') IS NULL EXEC('CREATE SCHEMA Gold');
GO
