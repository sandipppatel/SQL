CREATE TABLE [dbo].[CandidatePreferredCommunicationTxn] (
    [CandidatePreferredCommunicationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                          INT              NOT NULL,
    [PreferredCommunicationID]             INT              NOT NULL,
    [IsEmail]                              BIT              NOT NULL,
    [IsSMS]                                BIT              NOT NULL,
    [IsBrowser]                            BIT              NOT NULL,
    [CompanyID]                            INT              NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidatePreferredCommunicationTxn] PRIMARY KEY CLUSTERED ([CandidatePreferredCommunicationTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidatePreferredCommunicationTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidatePreferredCommunicationTxn_PreferredCommunicationMaster] FOREIGN KEY ([PreferredCommunicationID]) REFERENCES [dbo].[PreferredCommunicationMaster] ([PreferredCommunicationID])
);


GO

