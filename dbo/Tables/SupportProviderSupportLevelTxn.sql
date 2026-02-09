CREATE TABLE [dbo].[SupportProviderSupportLevelTxn] (
    [SupportLevelTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportLevelID]    INT              NOT NULL,
    [SupportProviderID] INT              NOT NULL,
    [CreatedBy]         INT              NULL,
    [CreatedDate]       DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderSupportLevelTxn] PRIMARY KEY CLUSTERED ([SupportLevelTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderSupportLevelTxn_SupportLevelMaster] FOREIGN KEY ([SupportLevelID]) REFERENCES [dbo].[SupportLevelMaster] ([SupportLevelID]),
    CONSTRAINT [FK_SupportProviderSupportLevelTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

