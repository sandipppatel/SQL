CREATE TABLE [dbo].[SurveyQuestionMaster] (
    [SurveyQuestionMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [SurveySectionMasterId]  INT              NOT NULL,
    [CompanyId]              INT              CONSTRAINT [DF_SurveyQuestionMaster_CompanyId] DEFAULT ((1)) NOT NULL,
    [SortOrder]              INT              NOT NULL,
    [QuestionText]           NVARCHAR (2048)  NOT NULL,
    [SurveyInputTypeId]      INT              NOT NULL,
    [IsRequired]             BIT              NOT NULL,
    [IsActive]               BIT              NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [CreatedDate]            DATETIME         CONSTRAINT [DF_SurveyQuestionMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifyBy]               INT              NULL,
    [ModifyDate]             DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyQuestionMaster] PRIMARY KEY CLUSTERED ([SurveyQuestionMasterId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveyQuestionMaster_SurveyInputTypes] FOREIGN KEY ([SurveyInputTypeId]) REFERENCES [dbo].[SurveyInputTypes] ([SurveyInputTypeID]),
    CONSTRAINT [FK_SurveyQuestionMaster_SurveySectionMaster] FOREIGN KEY ([SurveySectionMasterId]) REFERENCES [dbo].[SurveySectionMaster] ([SurveySectionMasterId])
);


GO

