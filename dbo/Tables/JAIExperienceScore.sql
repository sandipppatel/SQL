CREATE TABLE [dbo].[JAIExperienceScore] (
    [JAIExperienceScoreID]  INT              IDENTITY (1, 1) NOT NULL,
    [ExperienceGreaterThan] INT              NOT NULL,
    [ExperienceLessThan]    INT              NOT NULL,
    [Score]                 DECIMAL (5, 2)   NOT NULL,
    [Remarks]               VARCHAR (500)    NULL,
    [CreatedDate]           DATETIME         NULL,
    [CreatedBy]             INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [IsActive]              BIT              CONSTRAINT [DF_JAIExperienceScore_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JAIExperienceScore] PRIMARY KEY CLUSTERED ([JAIExperienceScoreID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

