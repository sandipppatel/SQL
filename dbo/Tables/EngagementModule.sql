CREATE TABLE [dbo].[EngagementModule] (
    [EngagementModuleID]       INT              IDENTITY (1, 1) NOT NULL,
    [OrderInEngagementProgram] INT              NULL,
    [EngagementTypeID]         INT              NOT NULL,
    [ModuleName]               VARCHAR (200)    NOT NULL,
    [DependsOnPropertyType]    VARCHAR (50)     NULL,
    [DependsOnPropertyName]    VARCHAR (50)     NULL,
    [DependsOnPropertyValue]   INT              NULL,
    [IsActive]                 BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementModule] PRIMARY KEY CLUSTERED ([EngagementModuleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EngagementModule_EngagementTypeMaster] FOREIGN KEY ([EngagementTypeID]) REFERENCES [dbo].[EngagementTypeMaster] ([EngagementTypeID])
);


GO

