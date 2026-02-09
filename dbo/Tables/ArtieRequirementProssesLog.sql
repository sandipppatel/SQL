CREATE TABLE [dbo].[ArtieRequirementProssesLog] (
    [RequirementProssesID] INT      IDENTITY (1, 1) NOT NULL,
    [RequirementID]        INT      NULL,
    [ProssesDate]          DATETIME NULL,
    CONSTRAINT [PK__ArtieReq__581294B46465C338] PRIMARY KEY CLUSTERED ([RequirementProssesID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [IX_ArtieRequirementProssesLog_RequirementID]
    ON [dbo].[ArtieRequirementProssesLog]([RequirementID] ASC) WITH (FILLFACTOR = 90);


GO

