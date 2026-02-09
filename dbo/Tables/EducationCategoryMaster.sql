CREATE TABLE [dbo].[EducationCategoryMaster] (
    [EducationCategoryID]   INT              IDENTITY (1, 1) NOT NULL,
    [EducationCategoryText] VARCHAR (100)    NOT NULL,
    [CompanyID]             INT              NULL,
    [IsActive]              BIT              CONSTRAINT [DF_EducationCategoryMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedDate]           DATETIME         NULL,
    [CreatedBy]             INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EducationCategoryMaster] PRIMARY KEY CLUSTERED ([EducationCategoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

