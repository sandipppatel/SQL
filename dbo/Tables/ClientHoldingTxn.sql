CREATE TABLE [dbo].[ClientHoldingTxn] (
    [ClientHoldingTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]           INT              NOT NULL,
    [UserID]             INT              NOT NULL,
    [RoleID]             INT              NOT NULL,
    [IsPrimary]          BIT              NULL,
    [IsActive]           BIT              CONSTRAINT [DF_ClientHoldingTxn_IsActive] DEFAULT ((1)) NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF__ClientHoldingTxn__Creat__2B5F6B28] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_ClientHoldingTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientHoldingTxn] PRIMARY KEY CLUSTERED ([ClientHoldingTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientHoldingTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientHoldingTxn_RoleMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster] ([RoleID]),
    CONSTRAINT [FK_ClientHoldingTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientID_RoleID_IsActive_CompanyID]
    ON [dbo].[ClientHoldingTxn]([ClientID] ASC, [RoleID] ASC, [IsActive] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90);


GO

