CREATE TABLE [dbo].[ExperienceLevelMaster] (
    [ExperienceID]   INT            IDENTITY (1, 1) NOT NULL,
    [ExperienceName] NVARCHAR (100) NOT NULL,
    [Description]    NVARCHAR (255) NULL,
    [IsActive]       BIT            DEFAULT ((1)) NOT NULL,
    [CreatedDate]    DATETIME       DEFAULT (getdate()) NOT NULL,
    [CreatedBy]      NVARCHAR (100) NULL,
    [ModifiedDate]   DATETIME       NULL,
    [ModifiedBy]     NVARCHAR (100) NULL,
    [MinExperience]  DECIMAL (4, 1) NOT NULL,
    [MaxExperience]  DECIMAL (4, 1) NOT NULL,
    [ToolTipText]    VARCHAR (500)  NULL,
    PRIMARY KEY CLUSTERED ([ExperienceID] ASC),
    CONSTRAINT [UQ_ExperienceLevelMaster_ExperienceName] UNIQUE NONCLUSTERED ([ExperienceName] ASC)
);


GO

