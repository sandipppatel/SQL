CREATE TABLE [dbo].[SupportProviderPortalTxn] (
    [SupportProviderPortalID] INT              IDENTITY (1, 1) NOT NULL,
    [PortalNameID]            INT              NOT NULL,
    [SupportProviderID]       INT              NOT NULL,
    [WorkspaceID]             INT              NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         CONSTRAINT [DF_SupportProviderPortalTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderPortalTxn] PRIMARY KEY CLUSTERED ([SupportProviderPortalID] ASC) WITH (FILLFACTOR = 90)
);


GO

