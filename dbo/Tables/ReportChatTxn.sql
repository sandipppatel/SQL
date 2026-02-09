CREATE TABLE [dbo].[ReportChatTxn] (
    [ReportChatTxnID]         INT              IDENTITY (1, 1) NOT NULL,
    [ReasonText]              VARCHAR (500)    NOT NULL,
    [CommunityChatID]         INT              NULL,
    [CommunityReportPostID]   INT              NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [ChatActionID]            INT              NULL,
    [ActionTakenBy]           INT              NULL,
    [ActionTakenDate]         DATETIME         DEFAULT (getdate()) NULL,
    [ReportMemberTxnID]       INT              NULL,
    [ReportCommunityMemberID] INT              NULL,
    [ReasonActionID]          INT              NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReportChatTxn] PRIMARY KEY CLUSTERED ([ReportChatTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ReportChatTxn_CommunityChat] FOREIGN KEY ([CommunityChatID]) REFERENCES [dbo].[CommunityChat] ([CommunityChatID]),
    CONSTRAINT [FK_ReportChatTxn_CommunityMemberMAster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_ReportChatTxn_CommunityReportPostMaster] FOREIGN KEY ([CommunityReportPostID]) REFERENCES [dbo].[CommunityReportPostMaster] ([CommunityReportPostID])
);


GO

