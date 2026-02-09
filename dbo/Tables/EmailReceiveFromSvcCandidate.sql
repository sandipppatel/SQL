CREATE TABLE [dbo].[EmailReceiveFromSvcCandidate] (
    [EmailReceiveFromSvcCandidateID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]          INT              NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [IsTestResultEmail]              BIT              NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcCandidate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcCandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Candi__50E5F592] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK__EmailRece__Email__4FF1D159] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailReceiveFromSvcCandidate_CandidateID]
    ON [dbo].[EmailReceiveFromSvcCandidate]([CandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_EmailReceiveFromSvcCandidate_EmailReceiveFromSvcID_CandidateID]
    ON [dbo].[EmailReceiveFromSvcCandidate]([EmailReceiveFromSvcID] DESC, [CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

