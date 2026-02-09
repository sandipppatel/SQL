CREATE TABLE [dbo].[SupportLevelTxn] (
    [SupportLevelTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportLevelID]    INT              NOT NULL,
    [CompanyID]         INT              NOT NULL,
    [CreatedBy]         INT              NULL,
    [CreatedDate]       DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [ServiceProviderID] INT              NULL,
    CONSTRAINT [PK_SupportLevelTxn] PRIMARY KEY CLUSTERED ([SupportLevelTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportLevelTxn_SupportLevelMaster] FOREIGN KEY ([SupportLevelID]) REFERENCES [dbo].[SupportLevelMaster] ([SupportLevelID])
);


GO

