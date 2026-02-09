CREATE TABLE [dbo].[SurveyTypeMaster] (
    [SurveyTypeMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]     INT              NOT NULL,
    [CompanyId]          INT              NOT NULL,
    [SurveyTypeName]     NVARCHAR (200)   NULL,
    [IsActive]           BIT              NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [ModifyBy]           INT              NULL,
    [ModifyDate]         DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyTypeMaster1] PRIMARY KEY CLUSTERED ([SurveyTypeMasterId] ASC) WITH (FILLFACTOR = 85)
);


GO

