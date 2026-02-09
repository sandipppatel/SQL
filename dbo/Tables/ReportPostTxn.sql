CREATE TABLE [dbo].[ReportPostTxn] (
    [ReportPostTxnID]       INT              IDENTITY (1, 1) NOT NULL,
    [ReasonText]            VARCHAR (500)    NOT NULL,
    [PostID]                INT              NULL,
    [CommunityReportPostID] INT              NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         DEFAULT (getdate()) NOT NULL,
    [PostActionID]          INT              NULL,
    [ActionTakenBy]         INT              NULL,
    [ActionTakenDate]       DATETIME         DEFAULT (getdate()) NULL,
    [ReportMemberTxnID]     INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReportPostTxn] PRIMARY KEY CLUSTERED ([ReportPostTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ReportPostTxn_CommunityMemberMAster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_ReportPostTxn_CommunityReportPostMaster] FOREIGN KEY ([CommunityReportPostID]) REFERENCES [dbo].[CommunityReportPostMaster] ([CommunityReportPostID]),
    CONSTRAINT [FK_ReportPostTxn_Post] FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID])
);


GO

