CREATE TABLE [dbo].[TestimonialsSurveyTxn] (
    [TestimonialSurveyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [MediaMasterID]          INT              NULL,
    [CandidateRepliedWithID] INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TestimonialsSurveyTxn] PRIMARY KEY CLUSTERED ([TestimonialSurveyTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TestimonialsSurveyTxn_CandidateRepliedWith] FOREIGN KEY ([TestimonialSurveyTxnID]) REFERENCES [dbo].[TestimonialsSurveyTxn] ([TestimonialSurveyTxnID]),
    CONSTRAINT [FK_TestimonialsSurveyTxn_MediaMaster] FOREIGN KEY ([MediaMasterID]) REFERENCES [dbo].[MediaMaster] ([MediaMasterID])
);


GO

