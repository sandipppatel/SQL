CREATE TABLE [dbo].[CommunityReportPostMaster] (
    [CommunityReportPostID] INT              IDENTITY (1, 1) NOT NULL,
    [ReportPostName]        VARCHAR (50)     NOT NULL,
    [CreatedDate]           DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityReportPostMaster] PRIMARY KEY CLUSTERED ([CommunityReportPostID] ASC) WITH (FILLFACTOR = 90)
);


GO

