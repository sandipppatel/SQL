CREATE TABLE [dbo].[UserMarketingSignature] (
    [UserMarketingSignatureID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ParentUserID]             INT              NOT NULL,
    [UserID]                   INT              NOT NULL,
    [IsActive]                 BIT              NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_UserMarketingSignature_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserMarketingSignature] PRIMARY KEY CLUSTERED ([UserMarketingSignatureID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserMarketingSignature_UserMaster] FOREIGN KEY ([ParentUserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_UserMarketingSignature_UserMaster1] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

