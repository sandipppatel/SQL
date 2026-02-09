CREATE TABLE [dbo].[SurveyMaster] (
    [SurveyMasterId]     INT              IDENTITY (1, 1) NOT NULL,
    [CompanyId]          INT              CONSTRAINT [DF_SurveyMaster_CompanyId] DEFAULT ((0)) NOT NULL,
    [SurveyTypeMasterId] INT              NOT NULL,
    [Name]               NVARCHAR (512)   NOT NULL,
    [Description]        NVARCHAR (2048)  NOT NULL,
    [IsActive]           BIT              CONSTRAINT [DF_SurveyMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_SurveyMaster_CreatedDate_1] DEFAULT (getdate()) NOT NULL,
    [ModifydBy]          INT              NULL,
    [ModifyDate]         DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyMaster] PRIMARY KEY CLUSTERED ([SurveyMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

