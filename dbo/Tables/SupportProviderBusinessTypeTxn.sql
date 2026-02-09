CREATE TABLE [dbo].[SupportProviderBusinessTypeTxn] (
    [SupportProviderBusinessTypeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [BusinessTypeID]                   INT              NOT NULL,
    [SupportProviderID]                INT              NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    [CreatedBy]                        INT              NULL,
    [CreatedDate]                      DATETIME         NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    CONSTRAINT [PK_SupportProviderBusinessTypeTxn] PRIMARY KEY CLUSTERED ([SupportProviderBusinessTypeTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderBusinessTypeTxn_BusinessTypeMaster] FOREIGN KEY ([BusinessTypeID]) REFERENCES [dbo].[BusinessTypeMaster] ([BusinessTypeID]) NOT FOR REPLICATION,
    CONSTRAINT [FK_SupportProviderBusinessTypeTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

