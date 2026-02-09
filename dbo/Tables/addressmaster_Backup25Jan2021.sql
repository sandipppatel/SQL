CREATE TABLE [dbo].[addressmaster_Backup25Jan2021] (
    [AddressID] INT              IDENTITY (1, 1) NOT NULL,
    [Address1]  VARCHAR (200)    NULL,
    [Address2]  VARCHAR (200)    NULL,
    [ZIPCodeID] INT              NOT NULL,
    [CompanyID] TINYINT          NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL
);


GO

