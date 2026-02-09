CREATE TABLE [dbo].[CandidateReviewInformation] (
    [ReviewInformationID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]         INT              NOT NULL,
    [IsReview]            BIT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateReviewInformation] PRIMARY KEY CLUSTERED ([ReviewInformationID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_CandidateReviewInformation_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

