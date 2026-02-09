CREATE TABLE [dbo].[RequirementSecondaryUserTxn] (
    [ReqSecondaryUserTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]         INT              NOT NULL,
    [TeamLeadID]            INT              NULL,
    [AccountManagerID]      INT              NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_RequirementSecondaryUserTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [SDMID]                 INT              NULL,
    [CreatedBy]             INT              NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF__RequirementSecondaryUserTxn__Creat__2B5F6B28] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSecondaryUserTxn] PRIMARY KEY CLUSTERED ([ReqSecondaryUserTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementSecondaryUserTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementSecondaryUserTxn_UserMaster] FOREIGN KEY ([TeamLeadID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_RequirementSecondaryUserTxn_UserMaster1] FOREIGN KEY ([AccountManagerID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementSecondaryUserTxn_RequirementID]
    ON [dbo].[RequirementSecondaryUserTxn]([RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

