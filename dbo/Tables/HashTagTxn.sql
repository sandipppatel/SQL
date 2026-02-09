CREATE TABLE [dbo].[HashTagTxn] (
    [HashTagTxnId]        INT      IDENTITY (1, 1) NOT NULL,
    [HashTagMasterId]     INT      NOT NULL,
    [TenantTemplateTxnId] INT      NOT NULL,
    [CreatedBy]           INT      NOT NULL,
    [CreatedDate]         DATETIME NOT NULL,
    [UpdatedBy]           INT      NULL,
    [UpdatedDate]         DATETIME NULL,
    CONSTRAINT [PK_HashTagTxn] PRIMARY KEY CLUSTERED ([HashTagTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_HashTagTxn_HashTagMaster] FOREIGN KEY ([HashTagMasterId]) REFERENCES [dbo].[HashTagMaster] ([HashTagMasterId]),
    CONSTRAINT [FK_HashTagTxn_TenantTemplateTxn] FOREIGN KEY ([TenantTemplateTxnId]) REFERENCES [dbo].[TenantTemplateTxn] ([TenantTemplateTxnId])
);


GO

