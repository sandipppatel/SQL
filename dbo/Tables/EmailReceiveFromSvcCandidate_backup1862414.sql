CREATE TABLE [dbo].[EmailReceiveFromSvcCandidate_backup1862414] (
    [EmailReceiveFromSvcCandidateID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailReceiveFromSvcID]          INT              NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [IsTestResultEmail]              BIT              NULL,
    [CompanyID]                      TINYINT          NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL
);


GO

