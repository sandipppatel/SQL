CREATE TABLE [dbo].[RequirementSkills] (
    [RequirementID]       INT              NOT NULL,
    [SkillParsedID]       VARCHAR (MAX)    NULL,
    [SkillsAddedID]       VARCHAR (MAX)    NULL,
    [UserID]              INT              NOT NULL,
    [FlagID]              BIT              NULL,
    [RequirementSkillsID] INT              IDENTITY (1, 1) NOT NULL,
    [CreatedDate]         DATETIME         NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [ISActive]            BIT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([RequirementSkillsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementSkills_RequirementID]
    ON [dbo].[RequirementSkills]([RequirementID] ASC) WITH (FILLFACTOR = 90);


GO

