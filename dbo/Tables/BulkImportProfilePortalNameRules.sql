CREATE TABLE [dbo].[BulkImportProfilePortalNameRules] (
    [ID]           INT              NOT NULL,
    [EmailFrom]    VARCHAR (250)    NULL,
    [Subject]      VARCHAR (250)    NULL,
    [EmailBody]    VARCHAR (250)    NULL,
    [PortalNameID] INT              NULL,
    [CreatedBy]    INT              NOT NULL,
    [CreatedDate]  DATETIME         CONSTRAINT [DF_BulkImportProfilePortalNameRules_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]   INT              NULL,
    [ModifiedDate] DATETIME         NULL,
    [ISActive]     INT              NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_BulkImportProfilePortalNameRules] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 85)
);


GO

