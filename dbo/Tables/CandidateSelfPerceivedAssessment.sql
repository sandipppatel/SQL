CREATE TABLE [dbo].[CandidateSelfPerceivedAssessment] (
    [CandidateSelfPerceivedAssessmentID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                        INT              NOT NULL,
    [StrengthsInWorkplace]               VARCHAR (500)    NULL,
    [ChallengesInWorkplace]              VARCHAR (500)    NULL,
    [IsRequireAccommodation]             BIT              NOT NULL,
    [AccommodationReason]                VARCHAR (255)    NULL,
    [DescribeWorkHistory]                VARCHAR (500)    NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSelfPerceivedAssessment] PRIMARY KEY CLUSTERED ([CandidateSelfPerceivedAssessmentID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateSelfPerceivedAssessment_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

