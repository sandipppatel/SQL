CREATE TABLE [dbo].[RequirementVisibilityTxn] (
    [RequirementVisibilityID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]           INT              NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [IsNotVisibleOnPortal]    BIT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementVisibilityTxn] PRIMARY KEY CLUSTERED ([RequirementVisibilityID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementVisibilityTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

