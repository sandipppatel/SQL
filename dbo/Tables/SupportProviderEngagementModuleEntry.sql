CREATE TABLE [dbo].[SupportProviderEngagementModuleEntry] (
    [SupportProviderEngagementModuleEntryID]   INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderEngagementProgramModuleID] INT              NOT NULL,
    [EngagementModuleEntryID]                  INT              NOT NULL,
    [IsRequired]                               BIT              DEFAULT ((0)) NOT NULL,
    [FillRow]                                  BIT              DEFAULT ((0)) NOT NULL,
    [RowNumber]                                INT              NOT NULL,
    [OrderInRow]                               INT              NOT NULL,
    [IsActive]                                 BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                                INT              NOT NULL,
    [CreatedDate]                              DATETIME         NOT NULL,
    [ModifiedBy]                               INT              NULL,
    [ModifiedDate]                             DATETIME         NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderEngagementModuleEntry] PRIMARY KEY CLUSTERED ([SupportProviderEngagementModuleEntryID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON)
);


GO

