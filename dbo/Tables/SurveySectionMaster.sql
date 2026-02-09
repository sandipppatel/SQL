CREATE TABLE [dbo].[SurveySectionMaster] (
    [SurveySectionMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [SurveyMasterID]        INT              NOT NULL,
    [CompanyId]             INT              NOT NULL,
    [SectionName]           NVARCHAR (128)   NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_SurveySectionMaster_IsActive_1] DEFAULT ((1)) NOT NULL,
    [SortOrder]             INT              NOT NULL,
    [IsPaid]                BIT              CONSTRAINT [DF_SurveySectionMaster_IsPaid] DEFAULT ((0)) NOT NULL,
    [ImagePath]             NVARCHAR (MAX)   NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_SurveySectionMaster_CreatedDate_1] DEFAULT (getdate()) NOT NULL,
    [ModifyBy]              INT              NULL,
    [ModifyDate]            DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveySectionMaster] PRIMARY KEY CLUSTERED ([SurveySectionMasterId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveySectionMaster_SurveyMaster] FOREIGN KEY ([SurveyMasterID]) REFERENCES [dbo].[SurveyMaster] ([SurveyMasterId])
);


GO

