CREATE TABLE [dbo].[ReportCommentTxn] (
    [ReportCommentTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [ReasonText]            VARCHAR (500)    NOT NULL,
    [PostCommentByID]       INT              NULL,
    [CommunityReportPostID] INT              NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         DEFAULT (getdate()) NOT NULL,
    [CommentActionID]       INT              NULL,
    [ActionTakenBy]         INT              NULL,
    [ActionTakenDate]       DATETIME         DEFAULT (getdate()) NULL,
    [ReportMemberTxnID]     INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReportCommentTxn] PRIMARY KEY CLUSTERED ([ReportCommentTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ReportCommentTxn_CommunityMemberMAster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_ReportCommentTxn_CommunityReportPostMaster] FOREIGN KEY ([CommunityReportPostID]) REFERENCES [dbo].[CommunityReportPostMaster] ([CommunityReportPostID]),
    CONSTRAINT [FK_ReportCommentTxn_PostCommentBy] FOREIGN KEY ([PostCommentByID]) REFERENCES [dbo].[PostCommentBy] ([PostCommentByID])
);


GO

