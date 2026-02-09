CREATE TABLE [dbo].[ClientApiKey] (
    [ClientKeyID]  INT              IDENTITY (1, 1) NOT NULL,
    [ClientKey]    VARCHAR (100)    NOT NULL,
    [ClientSecret] VARCHAR (100)    NOT NULL,
    [CompanyID]    INT              NOT NULL,
    [IsActive]     BIT              NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientApiKey] PRIMARY KEY CLUSTERED ([ClientKeyID] ASC) WITH (FILLFACTOR = 90)
);


GO

