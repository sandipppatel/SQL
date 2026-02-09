CREATE TABLE [dbo].[EmailNotificationToCandidate] (
    [ENCID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID] INT              NOT NULL,
    [ActualSendDatetime] DATETIME         NOT NULL,
    [IsEmailSent]        BIT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_EmailNotificationToCandidate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailNotificationToCandidate] PRIMARY KEY CLUSTERED ([ENCID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailNotificationToCandidate_EmailToCandidate] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID])
);


GO

