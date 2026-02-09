CREATE TABLE [dbo].[Replica_EmailToCandidate_EmailSendTest] (
    [ID]                 INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID] INT              NOT NULL,
    [EmailEntryDate]     DATETIME         NULL,
    [EmailSentDate]      DATETIME         CONSTRAINT [DF_Replica_EmailToCandidate_EmailSendTest_EmailSentDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_Replica_EmailToCandidate_EmailSendTest_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

