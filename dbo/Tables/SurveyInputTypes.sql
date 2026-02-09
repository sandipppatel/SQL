CREATE TABLE [dbo].[SurveyInputTypes] (
    [SurveyInputTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SurveyInputTypeName] VARCHAR (50)     NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_SurveyInputTypes_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyInputTypes] PRIMARY KEY CLUSTERED ([SurveyInputTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

