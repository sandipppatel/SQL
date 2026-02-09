CREATE TABLE [dbo].[RchilliSkillDetails] (
    [RchilliSkillDetailsID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]              INT              NOT NULL,
    [JobTitleID]            INT              NOT NULL,
    [CategoryID]            INT              NOT NULL,
    [SkillRequired]         VARCHAR (MAX)    NULL,
    [SkillPrefered]         VARCHAR (MAX)    NULL,
    [Domains]               VARCHAR (MAX)    NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RchilliSkillDetails] PRIMARY KEY CLUSTERED ([RchilliSkillDetailsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

