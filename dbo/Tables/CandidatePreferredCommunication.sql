CREATE TABLE [dbo].[CandidatePreferredCommunication] (
    [CandidatePreferredCommunicationID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                       INT              NOT NULL,
    [IsEmail]                           BIT              NULL,
    [IsPhone]                           BIT              NULL,
    [IsOther]                           BIT              NULL,
    [OtherText]                         VARCHAR (50)     NULL,
    [AlternativeContactInfo]            VARCHAR (100)    NULL,
    [IsSMS]                             BIT              NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidatePreferredCommunication] PRIMARY KEY CLUSTERED ([CandidatePreferredCommunicationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidatePreferredCommunication_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

