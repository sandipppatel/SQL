CREATE TABLE [dbo].[CandidateAdditionalInformation] (
    [AdditionalInformationID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT            NULL,
    [VolunteerExperience]     VARCHAR (1000) NULL,
    [Hobbies]                 VARCHAR (1000) NULL,
    [CreatedDate]             DATETIME       NULL,
    CONSTRAINT [PK__Candidat__7DB6026E6A9C7690] PRIMARY KEY CLUSTERED ([AdditionalInformationID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK__Candidate__Candi__62554BEA] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

