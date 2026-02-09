CREATE TABLE [dbo].[TSCProfile] (
    [TSCProfileId]  INT              IDENTITY (1, 1) NOT NULL,
    [TSCProfileUrl] VARCHAR (250)    NOT NULL,
    [CandidateID]   INT              NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TSCProfile] PRIMARY KEY CLUSTERED ([TSCProfileId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_TSCProfile_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

