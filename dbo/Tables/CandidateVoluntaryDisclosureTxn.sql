CREATE TABLE [dbo].[CandidateVoluntaryDisclosureTxn] (
    [CandidateVoluntaryDisclosureTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                       INT              NOT NULL,
    [DisabilityID]                      INT              NOT NULL,
    [SupportContactName]                VARCHAR (50)     NULL,
    [SupportContactPhone]               VARCHAR (20)     NULL,
    [Relationship]                      VARCHAR (50)     NULL,
    [SupportContactEmail]               VARCHAR (255)    NULL,
    [IsAuthorizeToDiscuss]              BIT              NOT NULL,
    [CompanyID]                         INT              NOT NULL,
    [VeteranDisclosureID]               INT              NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateVoluntaryDisclosureTxn] PRIMARY KEY CLUSTERED ([CandidateVoluntaryDisclosureTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateVoluntaryDisclosureTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateVoluntaryDisclosureTxn_DisabilityMaster] FOREIGN KEY ([DisabilityID]) REFERENCES [dbo].[DisabilityMaster] ([DisabilityID])
);


GO

