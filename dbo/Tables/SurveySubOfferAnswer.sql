CREATE TABLE [dbo].[SurveySubOfferAnswer] (
    [SurveySubOfferAnswerID]   INT              IDENTITY (1, 1) NOT NULL,
    [SurveyOfferAnswerID]      INT              NOT NULL,
    [SurveyInputTypeID]        INT              NULL,
    [SurveySubOfferAnswerText] VARCHAR (1000)   NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [CompanyID]                TINYINT          NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubOfferAnswer] PRIMARY KEY CLUSTERED ([SurveySubOfferAnswerID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveySubOfferAnswer_SurveyInputTypes] FOREIGN KEY ([SurveyInputTypeID]) REFERENCES [dbo].[SurveyInputTypes] ([SurveyInputTypeID])
);


GO

