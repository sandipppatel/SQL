CREATE TABLE [dbo].[CandidateMiscellaneousLinksTxn] (
    [CandidateMiscellaneousLinksTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                      INT              NOT NULL,
    [WebLink]                          VARCHAR (500)    NULL,
    [CompanyID]                        INT              NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateMiscellaneousLinksTxn] PRIMARY KEY CLUSTERED ([CandidateMiscellaneousLinksTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateMiscellaneousLinksTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

