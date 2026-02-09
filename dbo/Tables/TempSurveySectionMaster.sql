CREATE TABLE [dbo].[TempSurveySectionMaster] (
    [SurveySectionMasterId] INT              NOT NULL,
    [SurveyMasterID]        INT              NOT NULL,
    [CompanyId]             INT              NOT NULL,
    [SectionName]           NVARCHAR (128)   NOT NULL,
    [IsActive]              BIT              NOT NULL,
    [SortOrder]             INT              NOT NULL,
    [IsPaid]                BIT              NOT NULL,
    [ImagePath]             NTEXT            NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [ModifyBy]              INT              NULL,
    [ModifyDate]            DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL
);


GO

