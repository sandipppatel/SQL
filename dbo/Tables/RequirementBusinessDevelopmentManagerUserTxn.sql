CREATE TABLE [dbo].[RequirementBusinessDevelopmentManagerUserTxn] (
    [RequirementBDMTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]       INT              NOT NULL,
    [BDMUserID]           INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_RequirementBusinessDevelopmentManagerUserTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementBusinessDevelopmentManagerUserTxn] PRIMARY KEY CLUSTERED ([RequirementBDMTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementBusinessDevelopmentManagerUserTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementBusinessDevelopmentManagerUserTxn_UserMaster] FOREIGN KEY ([BDMUserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementBusinessDevelopmentManagerUserTxn_RequirementID]
    ON [dbo].[RequirementBusinessDevelopmentManagerUserTxn]([RequirementID] ASC)
    INCLUDE([BDMUserID]) WITH (FILLFACTOR = 90);


GO

