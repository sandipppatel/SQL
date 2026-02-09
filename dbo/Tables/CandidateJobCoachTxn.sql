CREATE TABLE [dbo].[CandidateJobCoachTxn] (
    [CandidateJobCoachTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]            INT              NOT NULL,
    [UserID]                 INT              NOT NULL,
    [RequestTypeID]          INT              CONSTRAINT [DF_CandidateJobCoachTxn_IsRequest] DEFAULT ((0)) NOT NULL,
    [RequestedDate]          DATETIME         CONSTRAINT [DF_CandidateJobCoachTxn_RequestedDate] DEFAULT (getdate()) NOT NULL,
    [ApprovedDate]           DATETIME         NULL,
    [RequestNote]            VARCHAR (500)    NULL,
    [RejectedNote]           VARCHAR (500)    NULL,
    [IsMyJobCoach]           BIT              DEFAULT ((0)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobCoachTxn] PRIMARY KEY CLUSTERED ([CandidateJobCoachTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

