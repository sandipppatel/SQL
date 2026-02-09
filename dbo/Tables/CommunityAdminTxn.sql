CREATE TABLE [dbo].[CommunityAdminTxn] (
    [CommunityAdminTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SenderMemberID]      INT              NOT NULL,
    [AdminInvitationID]   INT              NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_CommunityAdminTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [RecieverMemberID]    INT              CONSTRAINT [DF_CommunityAdminTxn_CreatedBy] DEFAULT ((0)) NOT NULL,
    [IsApproved]          BIT              CONSTRAINT [DF_CommunityAdminTxn_IsApproved] DEFAULT (NULL) NULL,
    [RejectReason]        VARCHAR (1000)   NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityAdminTxn] PRIMARY KEY CLUSTERED ([CommunityAdminTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityAdminTxn_AdminInvitation] FOREIGN KEY ([AdminInvitationID]) REFERENCES [dbo].[AdminInvitation] ([AdminInvitationID]),
    CONSTRAINT [FK_CommunityAdminTxn_CommunityMemberMaster] FOREIGN KEY ([SenderMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

