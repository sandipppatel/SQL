CREATE TABLE [dbo].[SupportProviderUserTxn] (
    [SupportProviderUserTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                   INT              NOT NULL,
    [SupportProviderID]        INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    CONSTRAINT [PK_SupportProviderUserTxn] PRIMARY KEY CLUSTERED ([SupportProviderUserTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderUserTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

