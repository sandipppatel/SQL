CREATE TABLE [dbo].[HiredCandidateReview] (
    [CandidateReviewID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientContactTxnID] INT              NOT NULL,
    [EmployeeID]         INT              NOT NULL,
    [Performance]        NVARCHAR (500)   NULL,
    [Punctuality]        NVARCHAR (1000)  NULL,
    [Skills]             NVARCHAR (500)   NULL,
    [Strengths]          NVARCHAR (500)   NULL,
    [Attention]          NVARCHAR (500)   NULL,
    [Comments]           NVARCHAR (500)   NULL,
    [CreatedDate]        DATETIME         NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_HiredCandidateReview_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKHiredCandidateReview] PRIMARY KEY CLUSTERED ([CandidateReviewID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_HiredCandidateReview_ClientContactTxn] FOREIGN KEY ([ClientContactTxnID]) REFERENCES [dbo].[ClientContactTxn] ([ClientContactTxnID]),
    CONSTRAINT [FK_HiredCandidateReview_Employment] FOREIGN KEY ([EmployeeID]) REFERENCES [dbo].[Employment] ([EmploymentID])
);


GO

