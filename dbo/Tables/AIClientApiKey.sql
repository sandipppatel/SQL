CREATE TABLE [dbo].[AIClientApiKey] (
    [ClientKeyID]  INT              IDENTITY (1, 1) NOT NULL,
    [ClientName]   VARCHAR (100)    NOT NULL,
    [ClientKey]    VARCHAR (100)    NOT NULL,
    [ClientSecret] VARCHAR (100)    NOT NULL,
    [CompanyID]    INT              NOT NULL,
    [IsActive]     BIT              NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AIClientApiKey] PRIMARY KEY CLUSTERED ([ClientKeyID] ASC) WITH (FILLFACTOR = 90)
);


GO

