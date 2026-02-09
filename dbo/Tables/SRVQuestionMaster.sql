CREATE TABLE [dbo].[SRVQuestionMaster] (
    [SurveyQuestionMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [SurveySectionMasterId]  INT              NOT NULL,
    [CompanyId]              INT              NOT NULL,
    [SortOrder]              INT              NOT NULL,
    [QuestionText]           NVARCHAR (2048)  NOT NULL,
    [SurveyInputTypeId]      INT              NOT NULL,
    [IsRequired]             BIT              NOT NULL,
    [IsActive]               BIT              NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [ModifyBy]               INT              NULL,
    [ModifyDate]             DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL
);


GO

