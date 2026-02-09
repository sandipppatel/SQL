CREATE TABLE [dbo].[RequirementSourceMaster] (
    [RequirementSourceID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementSource]   VARCHAR (50)     NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSourceMaster] PRIMARY KEY CLUSTERED ([RequirementSourceID] ASC) WITH (FILLFACTOR = 90)
);


GO

