CREATE TABLE [dbo].[SupportProviderServicesTxn] (
    [SupportProviderSupportSvrID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportSvrID]                INT              NOT NULL,
    [SupportProviderID]           INT              NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderSupportSvrID] PRIMARY KEY CLUSTERED ([SupportProviderSupportSvrID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderServicesTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID]),
    CONSTRAINT [FK_SupportProviderServicesTxn_SupportServicesMaster] FOREIGN KEY ([SupportSvrID]) REFERENCES [dbo].[SupportServicesMaster] ([SupportSvrID])
);


GO

