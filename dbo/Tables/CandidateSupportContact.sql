CREATE TABLE [dbo].[CandidateSupportContact] (
    [CandiateSupportContactID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [SupportPersonName]        VARCHAR (150)    NULL,
    [SupportPersonEmail]       VARCHAR (255)    NULL,
    [SupportPersonPhone]       VARCHAR (15)     NULL,
    [IncludeInMeetings]        BIT              NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSupportContact_CandiateSupportContactID] PRIMARY KEY CLUSTERED ([CandiateSupportContactID] DESC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateSupportContact_CandidateID] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

