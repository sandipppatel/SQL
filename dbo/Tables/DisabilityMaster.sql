CREATE TABLE [dbo].[DisabilityMaster] (
    [DisabilityID]   INT              IDENTITY (1, 1) NOT NULL,
    [DisabilityText] VARCHAR (100)    NOT NULL,
    [CompanyID]      INT              NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DisabilityMaster] PRIMARY KEY CLUSTERED ([DisabilityID] ASC) WITH (FILLFACTOR = 90)
);


GO

