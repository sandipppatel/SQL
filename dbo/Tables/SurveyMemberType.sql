CREATE TABLE [dbo].[SurveyMemberType] (
    [SurveyMemberTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [SurveyMemberTypeName] NVARCHAR (128)   NOT NULL,
    [CreatedBy]            INT              NULL,
    [CreatedDate]          DATETIME         CONSTRAINT [DF_SurveyMemberType_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifyBy]             INT              NULL,
    [ModifyDate]           DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyMemberType] PRIMARY KEY CLUSTERED ([SurveyMemberTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

