CREATE TYPE [dbo].[CandidateAdditionalInformationType] AS TABLE (
    [ID]                  INT            IDENTITY (1, 1) NOT NULL,
    [VolunteerExperience] VARCHAR (1000) NULL,
    [Hobbies]             VARCHAR (1000) NULL);


GO

