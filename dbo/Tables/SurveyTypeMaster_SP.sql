CREATE TABLE [dbo].[SurveyTypeMaster_SP] (
    [SurveyTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [SurveyTypeText] VARCHAR (50)     NOT NULL,
    [SurveyActionID] INT              NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_SurveyTypeMaster_CompanyID] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyTypeMaster] PRIMARY KEY CLUSTERED ([SurveyTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

