CREATE TABLE [dbo].[ExitInterviewInfo] (
    [ExitInterviewID]  INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]      INT              NOT NULL,
    [SurveyQuestionID] INT              NULL,
    [CandidateAnswer]  NVARCHAR (500)   NULL,
    [CreatedDate]      DATETIME         NULL,
    [CreatedBy]        INT              NULL,
    [UpdatedDate]      DATETIME         NULL,
    [UpdatedBy]        INT              NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExitInterviewInfo_1] PRIMARY KEY CLUSTERED ([ExitInterviewID] ASC) WITH (FILLFACTOR = 90)
);


GO

