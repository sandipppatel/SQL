CREATE TABLE [dbo].[ReportMemberTxn] (
    [ReportMemberTxnID]     INT              IDENTITY (1, 1) NOT NULL,
    [ReasonText]            VARCHAR (500)    NOT NULL,
    [ReportActionsID]       INT              NULL,
    [CommunityMemberID]     INT              NOT NULL,
    [CommunityReportPostID] INT              NULL,
    [NumberOfDay]           INT              NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         DEFAULT (getdate()) NOT NULL,
    [MemberActionID]        INT              NULL,
    [ActionTakenBy]         INT              NULL,
    [ActionTakenDate]       DATETIME         DEFAULT (getdate()) NULL,
    [CommunityGroupID]      INT              NULL,
    [ChatReportActionsID]   INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReportMemberTxn] PRIMARY KEY CLUSTERED ([ReportMemberTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ReportMemberTxn_ChatReportActionsMaster] FOREIGN KEY ([ChatReportActionsID]) REFERENCES [dbo].[ChatReportActionsMaster] ([ChatReportActionsID]),
    CONSTRAINT [FK_ReportMemberTxn_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_ReportMemberTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_ReportMemberTxn_CommunityMemberMaster_createdBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_ReportMemberTxn_CommunityReportPostMaster] FOREIGN KEY ([CommunityReportPostID]) REFERENCES [dbo].[CommunityReportPostMaster] ([CommunityReportPostID]),
    CONSTRAINT [FK_ReportMemberTxn_ReportActionsMaster] FOREIGN KEY ([ReportActionsID]) REFERENCES [dbo].[ReportActionsMaster] ([ReportActionsID])
);


GO

