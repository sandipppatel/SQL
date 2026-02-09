CREATE TABLE [dbo].[RequirementExperience] (
    [ReqExperienceID]   INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]     INT              NOT NULL,
    [MinimumExperience] VARCHAR (255)    NULL,
    [MaximumExperience] VARCHAR (255)    NULL,
    [Text]              VARCHAR (MAX)    NULL,
    [UserID]            INT              NOT NULL,
    [FlagID]            INT              NULL,
    [Result]            VARCHAR (MAX)    NULL,
    [CreatedDate]       DATETIME         NULL,
    [ModifiedDate]      DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ReqExperienceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[RequirementExperience]([RequirementID] ASC) WITH (FILLFACTOR = 85);


GO

