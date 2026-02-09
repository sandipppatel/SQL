CREATE TABLE [dbo].[SkillSubTypeMaster] (
    [SkillSubTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [SkillSubTypeText] VARCHAR (100)    NOT NULL,
    [CompanyID]        INT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]      DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]        INT              NOT NULL,
    [ModifiedDate]     DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    [IsActive]         BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SkillSubTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

