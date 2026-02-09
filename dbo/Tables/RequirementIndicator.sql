CREATE TABLE [dbo].[RequirementIndicator] (
    [RequirementIndicatorID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]          INT              NOT NULL,
    [AAI]                    DECIMAL (18, 2)  NULL,
    [DAI]                    DECIMAL (18, 2)  NULL,
    [NAI]                    DECIMAL (18, 2)  NULL,
    [TAI]                    DECIMAL (18, 2)  NULL,
    [ScoreDate]              DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    [EAI]                    INT              NULL,
    CONSTRAINT [PK_RequirementIndicator] PRIMARY KEY CLUSTERED ([RequirementIndicatorID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_AAI_TAI]
    ON [dbo].[RequirementIndicator]([AAI] ASC, [TAI] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementIndicator_RequirementID]
    ON [dbo].[RequirementIndicator]([RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

