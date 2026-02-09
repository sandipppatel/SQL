CREATE TABLE [dbo].[SupportProviderEngagementModuleEntryEntity] (
    [SupportProviderEngagementModuleEntryEntityID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderEngagementProgramModuleID]     INT              NOT NULL,
    [EngagementEntryEntityID]                      INT              NOT NULL,
    [EntityLabel]                                  VARCHAR (200)    NOT NULL,
    [ToolTipText]                                  VARCHAR (1000)   NULL,
    [PlaceholderText]                              VARCHAR (100)    NULL,
    [IsRequired]                                   BIT              DEFAULT ((0)) NOT NULL,
    [FillRow]                                      BIT              DEFAULT ((0)) NOT NULL,
    [RowNumber]                                    INT              NOT NULL,
    [OrderInRow]                                   INT              NOT NULL,
    [IsActive]                                     BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                                    INT              NOT NULL,
    [CreatedDate]                                  DATETIME         NOT NULL,
    [ModifiedBy]                                   INT              NULL,
    [ModifiedDate]                                 DATETIME         NULL,
    [LinkID]                                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderEngagementModuleEntryEntity] PRIMARY KEY CLUSTERED ([SupportProviderEngagementModuleEntryEntityID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderEngagementModuleEntryEntity_EngagementEntryEntity] FOREIGN KEY ([EngagementEntryEntityID]) REFERENCES [dbo].[EngagementEntryEntity] ([EngagementEntryEntityID]),
    CONSTRAINT [FK_SupportProviderEngagementModuleEntryEntity_SUpportProviderEngagementProgramModule] FOREIGN KEY ([SupportProviderEngagementProgramModuleID]) REFERENCES [dbo].[SupportProviderEngagementProgramModule] ([SupportProviderEngagementProgramModuleID])
);


GO

